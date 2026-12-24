#!/usr/bin/env python3
"""multiedit: block-addressed batch read and write across many files (c-multiedit).

Standalone, pure standard library (decision dc-multiedit-python). Runnable as
`python3 multiedit.py`, importable as `taskdagger.multiedit`.

Read emits every file cut into blocks of `granularity` lines, labelled
idx:subidx. Edit addresses a block and locates its span with string markers that
must match exactly once inside that block. Nothing is written until every edit
in the batch resolves, so a failed batch leaves the tree untouched.

CLI:
    multiedit.py read  [--granularity N] [--session ID] [--check] FILE...
    multiedit.py edit  [--granularity N] [--session ID] [--work-order F] [--dry-run] FILE... < edits.tdg
    multiedit.py mv SRC DST | cp SRC DST | rm PATH... | mkdir [-p] PATH...
    multiedit.py grep PATTERN [PATH...] [-C N] | hash PATH... | wc PATH...
    multiedit.py stale --session ID

Edit requests on stdin are one s-expression, read by the small reader in this file:
    (edits (edit :idx 0 :block 2 :start "def old(" :text "def new(") ...)
Keys: :paths (P ...) or :idx I (which files), :block B, :start, :text, :end,
:if-contains, :if-not-contains, :mode, :end-block. Session records are
.multiedit/sessions/ID.tdg s-expressions. No JSON anywhere.

Errors raise MultiEditError(code, message); the CLI prints 'ME0xx: message' and exits 1.
"""

from __future__ import annotations

import argparse
import difflib
import hashlib
import os
import random
import re
import shutil
import string
import sys
import tempfile
from typing import NamedTuple

DEFAULT_GRANULARITY = 10
SENTINEL_CHARSET = string.ascii_letters + string.digits + string.punctuation
SENTINEL_LENGTH_CEILING = 8
SESSION_DIR = os.path.join(".multiedit", "sessions")
NEAR_MISS_LIMIT = 3
TRUNCATED = ("multiedit: the reader closed the pipe before the output ended; "
             "multiedit output is meant to be read whole: narrow the request instead.")


# ------------------------------------------------------------------ errors and records

class MultiEditError(Exception):
    """A multiedit failure carrying an ME0xx code and, for ME001, near misses."""

    def __init__(self, code: str, message: str, near_misses: tuple = ()):
        super().__init__(f"{code}: {message}")
        self.code = code
        self.message = message
        self.near_misses = tuple(near_misses)


# ------------------------------------------------------------------ s-expressions (the one grammar)

class Keyword(str):
    """A :keyword atom; its value is the name without the colon."""


class Symbol(str):
    """A bare symbol atom."""


_TOKEN = re.compile(r'\s+|;[^\n]*|\(|\)|"(?:[^"\\]|\\.)*"|[^\s()";]+', re.S)
_ESCAPES = {"n": "\n", "t": "\t", "r": "\r", '"': '"', "\\": "\\"}
_ATOMS = {"nil": None, "true": True, "false": False}


def _unescape(body: str) -> str:
    return re.sub(r"\\(.)", lambda m: _ESCAPES.get(m.group(1), m.group(1)), body, flags=re.S)


def _atom(tok: str):
    if tok.startswith('"'):
        return _unescape(tok[1:-1])
    if tok.startswith(":") and len(tok) > 1:
        return Keyword(tok[1:])
    if re.fullmatch(r"-?\d+", tok):
        return int(tok)
    return _ATOMS[tok] if tok in _ATOMS else Symbol(tok)


def _tokens(text: str) -> list:
    out, pos = [], 0
    while pos < len(text):
        m = _TOKEN.match(text, pos)
        if m is None:
            raise MultiEditError("ME008", f"malformed edits: unreadable text at offset {pos}")
        tok = m.group(0)
        if not (tok[0].isspace() or tok[0] == ";"):
            out.append(tok)
        pos = m.end()
    return out


def read_sexps(text: str) -> list:
    """Every top-level form in `text`: lists become Python lists, atoms str/int/Keyword/Symbol/None/bool."""
    stack, top = [], []
    for tok in _tokens(text):
        if tok == "(":
            stack.append([])
        elif tok == ")":
            if not stack:
                raise MultiEditError("ME008", "malformed edits: unbalanced ')'")
            form = stack.pop()
            (stack[-1] if stack else top).append(form)
        else:
            (stack[-1] if stack else top).append(_atom(tok))
    if stack:
        raise MultiEditError("ME008", "malformed edits: unclosed '('")
    return top


def write_atom(value) -> str:
    """Canonical text of one atom written by multiedit (strings, ints, keywords, None, bools)."""
    if value is None:
        return "nil"
    if isinstance(value, bool):
        return "true" if value else "false"
    if isinstance(value, Keyword):
        return f":{value}"
    if isinstance(value, int):
        return str(value)
    body = str(value).replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n")
    return f'"{body}"'


def plist(items: list, where: str) -> dict:
    """A :key value ... list as a dict keyed by name; ME008 on an odd list or a non-keyword key."""
    if len(items) % 2:
        raise MultiEditError("ME008", f"malformed edits: {where} has a key without a value")
    out = {}
    for k, v in zip(items[::2], items[1::2]):
        if not isinstance(k, Keyword):
            raise MultiEditError("ME008", f"malformed edits: {where} has {k!r} where a :key belongs")
        out[str(k)] = v
    return out


class NearMiss(NamedTuple):
    path: str
    block: str
    marker: str
    best: str
    ratio: int


class Op(NamedTuple):
    """One transaction step. kind: edit | mv | cp | rm | mkdir."""
    kind: str
    path: str
    dest: str | None = None
    subidx: int = 0
    start: str | None = None
    end: str | None = None
    text: str = ""


class ApplyReport(NamedTuple):
    changed: dict
    diff: str

    def __eq__(self, other):  # legacy callers compared apply() with the changed dict
        if isinstance(other, dict):
            return self.changed == other
        return tuple.__eq__(self, other)

    def __ne__(self, other):
        return not self.__eq__(other)

    __hash__ = tuple.__hash__


class _Block(NamedTuple):
    idx: int
    subidx: int
    path: str
    start_line: int
    end_line: int
    char_start: int
    char_end: int


class _PendingEdit(NamedTuple):
    path: str
    char_start: int
    char_end: int
    text: str
    label: str


# ------------------------------------------------------------------ sentinels

def longest_run(text: str, char: str) -> int:
    """Length of the longest consecutive run of `char` in `text`."""
    best = run = 0
    for c in text:
        run = run + 1 if c == char else 0
        best = max(best, run)
    return best


def _random_token(is_acceptable, charset: str) -> str:
    rng = random.SystemRandom()
    while True:
        token = "".join(rng.choice(charset) for _ in range(SENTINEL_LENGTH_CEILING))
        if is_acceptable(token):
            return token


def shortest_absent_token(text: str, charset: str = SENTINEL_CHARSET) -> str:
    """Shortest string over `charset` that occurs nowhere in `text`."""
    present = set(text)
    for c in charset:
        if c not in present:
            return c
    best = min((c * (longest_run(text, c) + 1) for c in charset), key=len, default=None)
    if best is None or len(best) > SENTINEL_LENGTH_CEILING:
        return _random_token(lambda tok: tok not in text, charset)
    return best


def begins_no_line(text: str, token: str) -> bool:
    """True when no line of `text` starts with `token`."""
    return not any(line.startswith(token) for line in text.split("\n"))


def shortest_absent_line_prefix(text: str, charset: str = SENTINEL_CHARSET) -> str:
    """Shortest string over `charset` that begins no line of `text`."""
    lines = [l for l in text.split("\n") if l]
    starts = {l[0] for l in lines}
    for c in charset:
        if c not in starts:
            return c
    runs: dict = {}
    for l in lines:
        n = len(l) - len(l.lstrip(l[0]))
        runs[l[0]] = max(runs.get(l[0], 0), n)
    best = min((c * (runs.get(c, 0) + 1) for c in charset), key=len, default=None)
    if best is None or len(best) > SENTINEL_LENGTH_CEILING:
        return _random_token(lambda tok: begins_no_line(text, tok), charset)
    return best


# ------------------------------------------------------------------ file helpers

def sha256_file(path: str) -> str:
    with open(path, "rb") as fh:
        return hashlib.sha256(fh.read()).hexdigest()


def _read_text(path: str) -> str:
    if not os.path.isfile(path):
        raise MultiEditError("ME009", f"input file missing: {path}")
    with open(path, "r", encoding="utf-8", newline="") as fh:
        return fh.read()


def _atomic_write(path: str, body: str) -> None:
    directory = os.path.dirname(os.path.abspath(path))
    os.makedirs(directory, exist_ok=True)
    try:
        orig_mode = os.stat(path).st_mode
    except OSError:
        orig_mode = None
    fd, tmp = tempfile.mkstemp(dir=directory, suffix=".multiedit")
    try:
        with os.fdopen(fd, "w", encoding="utf-8", newline="") as fh:
            fh.write(body)
        if orig_mode is not None:
            os.chmod(tmp, orig_mode)
        os.replace(tmp, path)
    except BaseException:
        if os.path.exists(tmp):
            os.unlink(tmp)
        raise


def unified_diff(path: str, before: str, after: str) -> str:
    return "".join(difflib.unified_diff(before.splitlines(keepends=True), after.splitlines(keepends=True),
                                        fromfile=f"a/{path}", tofile=f"b/{path}"))


def _norm(path: str) -> str:
    return os.path.normpath(os.path.relpath(os.path.abspath(path)))


# ------------------------------------------------------------------ near misses

def near_misses(path: str, label: str, window: str, marker: str) -> tuple:
    """Closest lines of a block to an unmatched marker, best first (difflib ratio 0..100)."""
    scored = []
    for line in window.splitlines():
        if line.strip():
            ratio = int(round(100 * difflib.SequenceMatcher(None, marker, line.strip()).ratio()))
            scored.append(NearMiss(path, label, marker, line.strip(), ratio))
    scored.sort(key=lambda n: -n.ratio)
    return tuple(scored[:NEAR_MISS_LIMIT])


def locate_once(window: str, marker: str, label: str, what: str, path: str) -> int:
    """Offset of the single match of marker in window; ME001 on none, ME002 on several."""
    hits = window.count(marker)
    if hits == 0:
        raise MultiEditError("ME001", f"{label}: {what} marker {marker!r} not found in block",
                             near_misses(path, label, window, marker))
    if hits > 1:
        raise MultiEditError("ME002", f"{label}: {what} marker {marker!r} occurs {hits} times in block; "
                                      f"lengthen it until it is unique")
    return window.index(marker)


# ------------------------------------------------------------------ work orders

def parse_work_order_files(path: str) -> dict:
    """{normalized path: sha256} from a work order's Files table."""
    if not os.path.isfile(path):
        raise MultiEditError("ME009", f"input file missing: {path}")
    with open(path, encoding="utf-8") as fh:
        lines = fh.read().splitlines()
    table, header, in_files = {}, None, False
    for line in lines:
        if line.startswith("#"):
            in_files = line.lstrip("#").strip().lower() == "files"
            header = None
            continue
        if not (in_files and line.strip().startswith("|")):
            continue
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if header is None:
            header = [c.lower() for c in cells]
        elif not set("".join(cells)) <= set("-: "):
            row = dict(zip(header, cells))
            digest = row.get("sha256") or row.get("hash") or row.get("short")
            if row.get("path") and digest:
                table[os.path.normpath(row["path"])] = digest.lower()
    return table


def check_listed(order: dict, paths) -> None:
    """ME005 naming every path absent from the work order's Files table."""
    missing = [p for p in paths if _norm(p) not in order]
    if missing:
        raise MultiEditError("ME005", "file not in work order: " + ", ".join(missing))


def check_work_order(order: dict, paths) -> None:
    """ME005 for unlisted paths, ME004 (all drifted paths) for hash mismatches."""
    check_listed(order, paths)
    drifted = [p for p in paths if not sha256_file(p).startswith(order[_norm(p)])]
    if drifted:
        raise MultiEditError("ME004", "work-order hash drift: " + ", ".join(drifted))


# ------------------------------------------------------------------ sessions

def session_path(session: str) -> str:
    return os.path.join(SESSION_DIR, f"{session}.tdg")


def load_session(session: str) -> dict:
    """path -> sha256 recorded under (session :id ID (file :path P :sha256 H) ...)."""
    p = session_path(session)
    if not os.path.isfile(p):
        return {}
    with open(p, encoding="utf-8") as fh:
        forms = read_sexps(fh.read())
    if len(forms) != 1 or not forms[0] or forms[0][0] != "session":
        raise MultiEditError("ME008", f"malformed session record {p}")
    rows = [plist(f[1:], "file") for f in forms[0][1:] if isinstance(f, list) and f and f[0] == "file"]
    return {r["path"]: r["sha256"] for r in rows}


def session_text(session: str, data: dict) -> str:
    rows = "".join(f"\n  (file :path {write_atom(k)} :sha256 {write_atom(data[k])})" for k in sorted(data))
    return f"(session :id {write_atom(session)}{rows})\n"


def record_session(session: str, paths) -> None:
    data = load_session(session)
    data.update({_norm(p): sha256_file(p) for p in paths})
    _atomic_write(session_path(session), session_text(session, data))


def stale_paths(session: str, paths=None) -> list:
    """Recorded paths (or the given subset) whose current hash differs from the read."""
    data = load_session(session)
    keys = data.keys() if paths is None else [_norm(p) for p in paths if _norm(p) in data]
    return sorted(k for k in keys if not os.path.isfile(k) or sha256_file(k) != data[k])


# ------------------------------------------------------------------ core

class MultiEdit:
    """Block-addressed reader and validate-then-apply editor."""

    def __init__(self, granularity: int = DEFAULT_GRANULARITY, session: str | None = None):
        self.granularity = granularity
        self.session = session
        self.files: dict = {}
        self.order: list = []
        self.blocks: dict = {}
        self.pending: list = []
        self.sentinel = "--"
        self.work_order: dict | None = None

    def use_work_order(self, path: str) -> None:
        """Bind a work order: edits of files absent from it or drifted from it are refused."""
        self.work_order = parse_work_order_files(path)

    # ---- read

    def read(self, *paths: str) -> str:
        if self.granularity < 1:
            raise MultiEditError("ME003", "granularity must be >= 1")
        texts = {p: _read_text(p) for p in paths}
        self.files, self.order, self.blocks, self.pending = texts, list(paths), {}, []
        if self.session:
            record_session(self.session, paths)
        self.sentinel = shortest_absent_line_prefix("\n".join(texts.values()))
        s = self.sentinel
        out = [f"{s}|multiread|sentinel-is-the-token-on-this-line|files:{len(paths)}|{s}"]
        for idx, path in enumerate(self.order):
            out.extend(self._read_one(idx, path))
        out.extend(["", f"{s}|multiread|done|{s}"])
        return "\n".join(out)

    def _read_one(self, idx: int, path: str) -> list:
        s, lines = self.sentinel, self.files[path].splitlines(keepends=True)
        directory, filename = os.path.split(path)
        out = ["", f"{s}|multiread|idx:{idx} of {len(self.order)}|path:{directory or '.'}"
                   f"|file:{filename}|start:1|count:{len(lines)}|end:{len(lines)}|{s}"]
        if not lines:
            self.blocks[(idx, 0)] = _Block(idx, 0, path, 1, 0, 0, 0)
            return out + [f"{s}|idx:{idx}|subidx:0|lines:1-->0|{s}", ""]
        offset = 0
        for subidx, first in enumerate(range(0, len(lines), self.granularity)):
            chunk = lines[first:first + self.granularity]
            start, offset = offset, offset + sum(len(l) for l in chunk)
            self.blocks[(idx, subidx)] = _Block(idx, subidx, path, first + 1, first + len(chunk), start, offset)
            out.append(f"{s}|idx:{idx}|subidx:{subidx}|lines:{first + 1}-->{first + len(chunk)}|{s}")
            out.append("".join(chunk).rstrip("\n"))
        return out

    # ---- edit

    def block(self, idx: int, subidx: int) -> _Block:
        b = self.blocks.get((idx, subidx))
        if b is None:
            raise MultiEditError("ME003", f"no block idx:{idx} subidx:{subidx}; read() it first")
        return b

    def window(self, b: _Block) -> str:
        return self.files[b.path][b.char_start:b.char_end]

    def edit(self, idx: int, subidx: int, start: str, text: str = "", end: str | None = None,
             if_contains: str | None = None, mode: str = "consume", end_subidx: int | None = None,
             if_not_contains: str | None = None) -> None:
        """Stage one replacement; nothing touches disk until apply()."""
        if mode not in ("consume", "preserve"):
            raise MultiEditError("ME003", f"mode must be 'consume' or 'preserve', got {mode!r}")
        b = self.block(idx, subidx)
        if if_contains is not None and if_contains not in self.window(b):
            return
        if if_not_contains is not None and if_not_contains in self.window(b):
            return
        self._refuse_stale(b.path)
        label = f"idx:{idx} subidx:{subidx}"
        s_at = b.char_start + locate_once(self.window(b), start, label, "start", b.path)
        lo, hi = s_at, s_at + len(start)
        if end is not None:
            e_from, e_at = self._locate_end(b, idx, label, s_at + len(start), end, end_subidx)
            lo, hi = (s_at, e_at + len(end)) if mode == "consume" else (s_at + len(start), e_at)
        elif mode == "preserve":
            lo = hi
        self.pending.append(_PendingEdit(b.path, lo, hi, text, label))

    def _locate_end(self, b, idx, label, after, end, end_subidx):
        body = self.files[b.path]
        if end_subidx is None:
            lo, hi = after, len(body)
        else:
            eb = self.block(idx, end_subidx)
            lo, hi = max(eb.char_start, after), eb.char_end
        return lo, lo + locate_once(body[lo:hi], end, label, "end", b.path)

    def _refuse_stale(self, path: str) -> None:
        if self.session and stale_paths(self.session, [path]):
            raise MultiEditError("ME007", f"stale file in session {self.session}: {path}")

    # ---- apply

    def _planned(self) -> dict:
        """{path: new text}; refuses overlaps before anything is written."""
        by_path: dict = {}
        for e in self.pending:
            by_path.setdefault(e.path, []).append(e)
        out = {}
        for path, edits in by_path.items():
            edits.sort(key=lambda e: e.char_start)
            for a, b in zip(edits, edits[1:]):
                if a.char_end > b.char_start:
                    raise MultiEditError("ME003", f"{path}: {a.label} and {b.label} overlap; nothing written")
            body = self.files[path]
            for e in reversed(edits):
                body = body[:e.char_start] + e.text + body[e.char_end:]
            out[path] = (body, len(edits))
        return out

    def apply(self, dry_run: bool = False) -> ApplyReport:
        if self.work_order is not None:
            check_work_order(self.work_order, sorted({e.path for e in self.pending}))
        plan = self._planned()
        diff = "".join(unified_diff(p, self.files[p], body) for p, (body, _) in plan.items())
        changed = {p: n for p, (_, n) in plan.items()}
        if not dry_run:
            for path, (body, _) in plan.items():
                _atomic_write(path, body)
                self.files[path] = body
            if self.session:
                record_session(self.session, list(plan))
            self.pending = []
        return ApplyReport(changed, diff)


# ------------------------------------------------------------------ transactions

def _snapshot(path: str, backup_dir: str, store: dict) -> None:
    """Remember a path's state once, before its first change."""
    key = os.path.abspath(path)
    if key in store:
        return
    if not os.path.lexists(path):
        store[key] = None
        return
    dest = os.path.join(backup_dir, str(len(store)))
    (shutil.copytree if os.path.isdir(path) else shutil.copy2)(path, dest)
    store[key] = dest


def _restore(store: dict) -> None:
    for key, saved in store.items():
        if os.path.isdir(key) and not os.path.islink(key):
            shutil.rmtree(key)
        elif os.path.lexists(key):
            os.remove(key)
        if saved is not None:
            (shutil.copytree if os.path.isdir(saved) else shutil.copy2)(saved, key)


def _op_paths(op: Op) -> list:
    return [p for p in (op.path, op.dest if op.kind in ("mv", "cp") else None) if p]


def _run_op(op: Op) -> str:
    """Apply one op on disk; returns its diff text."""
    if op.kind == "edit":
        m = MultiEdit(granularity=DEFAULT_GRANULARITY)
        m.read(op.path)
        m.edit(0, op.subidx, op.start or "", op.text, op.end)
        return m.apply().diff
    if op.kind == "mv":
        _require(op.path)
        shutil.move(op.path, op.dest)
    elif op.kind == "cp":
        _require(op.path)
        (shutil.copytree if os.path.isdir(op.path) else shutil.copy2)(op.path, op.dest)
    elif op.kind == "rm":
        _require(op.path)
        shutil.rmtree(op.path) if os.path.isdir(op.path) else os.remove(op.path)
    elif op.kind == "mkdir":
        os.makedirs(op.path, exist_ok=True)
    else:
        raise MultiEditError("ME003", f"unknown op kind {op.kind!r}")
    return ""


def _require(path: str) -> None:
    if not os.path.lexists(path):
        raise MultiEditError("ME009", f"input file missing: {path}")


def transact(ops, dry_run: bool = False) -> ApplyReport:
    """Run ops in order; any failure restores every touched path and raises ME006."""
    ops = [o if isinstance(o, Op) else Op(*o) for o in ops]
    store: dict = {}
    with tempfile.TemporaryDirectory(prefix="multiedit-tx-") as backup_dir:
        changed, diffs = {}, []
        try:
            for op in ops:
                for p in _op_paths(op):
                    _snapshot(p, backup_dir, store)
                diffs.append(_run_op(op))
                changed[op.path] = changed.get(op.path, 0) + 1
        except (MultiEditError, OSError) as exc:
            _restore(store)
            raise MultiEditError("ME006", f"transaction rolled back: {exc}") from exc
        if dry_run:
            _restore(store)
    return ApplyReport(changed, "".join(diffs))


# ------------------------------------------------------------------ CLI handlers

def _cmd_read(args) -> int:
    m = MultiEdit(granularity=args.granularity, session=None if args.check else args.session)
    if args.check:
        if not args.session:
            raise MultiEditError("ME008", "read --check needs --session")
        for p in stale_paths(args.session, args.paths):
            print(p)
        return 0
    print(m.read(*args.paths))
    return 0


EDIT_KEYS = {"paths", "idx", "block", "start", "text", "end", "if-contains", "if-not-contains",
             "mode", "end-block"}


def _edit_spec(i: int, form) -> dict:
    """One (edit :key value ...) form as a dict; ME008 names the entry's place i in the request list."""
    if not isinstance(form, list) or not form or form[0] != "edit":
        raise MultiEditError("ME008", f"malformed edits: entry {i} is not an (edit ...) form")
    spec = plist(form[1:], f"entry {i}")
    unknown = sorted(set(spec) - EDIT_KEYS)
    if unknown:
        raise MultiEditError("ME008", f"malformed edits: entry {i} has unknown key(s) {', '.join(unknown)}")
    for key in ("block", "start"):
        if key not in spec:
            raise MultiEditError("ME008", f"malformed edits: entry {i} missing :{key}")
    if "paths" in spec and not (isinstance(spec["paths"], list) and all(isinstance(x, str) for x in spec["paths"])):
        raise MultiEditError("ME008", f"malformed edits: entry {i} :paths must be a list of path strings")
    return spec


def parse_edits(text: str) -> list:
    """The one (edits (edit ...) ...) form on stdin as a list of dicts; ME008 when malformed."""
    forms = read_sexps(text)
    if len(forms) != 1 or not isinstance(forms[0], list) or not forms[0] or forms[0][0] != "edits":
        raise MultiEditError("ME008", "malformed edits: stdin must hold one (edits (edit ...) ...) form")
    return [_edit_spec(i, f) for i, f in enumerate(forms[0][1:])]


def _entry_files(m, i, spec) -> list:
    """File indexes an entry addresses: each of :paths by its place in the last read, else :idx (default 0)."""
    if "paths" not in spec:
        return [spec.get("idx", 0)]
    order = [_norm(p) for p in m.order]
    missing = [p for p in spec["paths"] if _norm(p) not in order]
    if missing:
        raise MultiEditError("ME003", f"entry {i}: path(s) not among the files read: {', '.join(missing)}")
    return [order.index(_norm(p)) for p in spec["paths"]]


def _edit_entry(m, i, spec) -> None:
    """Queue one edit entry; its errors name the entry's own index i in the request list."""
    try:
        for idx in _entry_files(m, i, spec):
            m.edit(idx, spec["block"], spec["start"], spec.get("text", ""), spec.get("end"),
                   spec.get("if-contains"), spec.get("mode", "consume"), spec.get("end-block"),
                   spec.get("if-not-contains"))
    except MultiEditError as exc:
        if not exc.message.startswith(f"entry {i}"):
            exc.message = f"entry {i}: {exc.message}"
            exc.args = (f"{exc.code}: {exc.message}",)
        raise


def _autocreate(paths) -> None:
    for p in paths:
        if not os.path.exists(p):
            _atomic_write(p, "")
            print(f"multiedit edit: created {p}")


def _cmd_edit(args) -> int:
    edits = parse_edits(sys.stdin.read())
    m = MultiEdit(granularity=args.granularity, session=args.session)
    if args.work_order:
        m.use_work_order(args.work_order)
        check_listed(m.work_order, args.paths)
    _autocreate(args.paths)
    if args.session:
        stale = stale_paths(args.session, args.paths)
        if stale:
            raise MultiEditError("ME007", f"stale file in session {args.session}: " + ", ".join(stale))
    m.session = None  # the session check ran above; do not re-record the edit read
    m.read(*args.paths)
    m.session = args.session
    for i, spec in enumerate(edits):
        _edit_entry(m, i, spec)
    if not m.pending:
        if m.work_order is not None:
            check_work_order(m.work_order, args.paths)
        print("multiedit edit: no edits to apply")
        return 0
    report = m.apply(dry_run=args.dry_run)
    if args.dry_run:
        sys.stdout.write(report.diff)
    else:
        print(f"multiedit edit: {sum(report.changed.values())} edit(s) applied across {len(report.changed)} file(s)")
    return 0


def _cmd_fileop(kind):
    def handler(args) -> int:
        if kind in ("mv", "cp"):
            _run_op(Op(kind, args.src, args.dst))
        else:
            for p in args.paths:
                _run_op(Op(kind, p))
        return 0
    return handler


def _grep_files(paths) -> list:
    out = []
    for p in paths or ["."]:
        if os.path.isdir(p):
            for root, _dirs, files in os.walk(p):
                out.extend(os.path.join(root, f) for f in sorted(files))
        else:
            out.append(p)
    return out


def _cmd_grep(args) -> int:
    try:
        pattern = re.compile(args.pattern)
    except re.error as exc:
        raise MultiEditError("ME008", f"bad pattern: {exc}")
    found = False
    for path in _grep_files(args.paths):
        try:
            with open(path, encoding="utf-8", errors="replace") as fh:
                lines = fh.readlines()
        except OSError:
            continue
        hits = [i for i, l in enumerate(lines) if pattern.search(l)]
        found = found or bool(hits)
        shown: set = set()
        for h in hits:
            for i in range(max(0, h - args.context), min(len(lines), h + args.context + 1)):
                if i not in shown:
                    shown.add(i)
                    print(f"{path}:{i + 1}:{'> ' if i == h else '  '}{lines[i].rstrip()}")
            if args.context > 0 and h != hits[-1]:
                print("--")
    return 0 if found else 1


def _cmd_hash(args) -> int:
    for p in args.paths:
        _require(p)
        print(f"{sha256_file(p)[:16]}  {p}")
    return 0


def _cmd_wc(args) -> int:
    for p in args.paths:
        _require(p)
        with open(p, "rb") as fh:
            raw = fh.read()
        text = raw.decode("utf-8", errors="replace")
        print(f"{text.count(chr(10)):>8} {len(text.split()):>8} {len(raw):>8} {p}")
    return 0


def _cmd_stale(args) -> int:
    for p in stale_paths(args.session):
        print(p)
    return 0


def build_parser() -> argparse.ArgumentParser:
    ap = argparse.ArgumentParser(prog="multiedit", description="Block-addressed batch file read/write tool.")
    sub = ap.add_subparsers(dest="command", required=True)
    r = sub.add_parser("read", help="emit block-addressed text")
    r.add_argument("paths", nargs="+")
    r.add_argument("--granularity", type=int, default=DEFAULT_GRANULARITY)
    r.add_argument("--session")
    r.add_argument("--check", action="store_true")
    e = sub.add_parser("edit", help="apply s-expression edits from stdin")
    e.add_argument("paths", nargs="+")
    e.add_argument("--granularity", type=int, default=DEFAULT_GRANULARITY)
    e.add_argument("--session")
    e.add_argument("--work-order")
    e.add_argument("--dry-run", action="store_true")
    for name in ("mv", "cp"):
        p = sub.add_parser(name)
        p.add_argument("src")
        p.add_argument("dst")
    sub.add_parser("rm").add_argument("paths", nargs="+")
    mk = sub.add_parser("mkdir")
    mk.add_argument("paths", nargs="+")
    mk.add_argument("-p", action="store_true", help="accepted; parents are always made")
    g = sub.add_parser("grep")
    g.add_argument("pattern")
    g.add_argument("paths", nargs="*")
    g.add_argument("-C", "--context", type=int, default=0)
    sub.add_parser("hash").add_argument("paths", nargs="+")
    sub.add_parser("wc").add_argument("paths", nargs="+")
    sub.add_parser("stale").add_argument("--session", required=True)
    return ap


HANDLERS = {"read": _cmd_read, "edit": _cmd_edit, "mv": _cmd_fileop("mv"), "cp": _cmd_fileop("cp"),
            "rm": _cmd_fileop("rm"), "mkdir": _cmd_fileop("mkdir"), "grep": _cmd_grep,
            "hash": _cmd_hash, "wc": _cmd_wc, "stale": _cmd_stale}


def main(argv=None) -> int:
    if argv is not None and not isinstance(argv, (list, tuple)):
        raise TypeError("argv must be a list of strings or None")
    args = build_parser().parse_args(argv)
    try:
        return HANDLERS[args.command](args)
    except MultiEditError as exc:
        print(f"{exc.code}: {exc.message}", file=sys.stderr)
        return 1
    except BrokenPipeError:
        raise
    except OSError as exc:
        print(f"ME009: {exc}", file=sys.stderr)
        return 1


def run() -> int:
    """Entry for script use: main() plus the closed-pipe rule (exit 141, one stderr line)."""
    try:
        code = main()
        sys.stdout.flush()
    except BrokenPipeError:
        os.dup2(os.open(os.devnull, os.O_WRONLY), sys.stdout.fileno())
        try:
            print(TRUNCATED, file=sys.stderr)
        except BrokenPipeError:
            pass
        code = 141
    return code


if __name__ == "__main__":
    raise SystemExit(run())
