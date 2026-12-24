"""Move contract maturity out of .tdg source into the suite's freeze record (dc-fix6-A, S1 and S2).

Usage: .venv/bin/python tools/migrate_maturity.py ROOT [ROOT ...]
For each suite ROOT: every base contract form whose source says :maturity frozen or broken loses that token (text edit
at the token's position, nothing else in the file changes), and the root's freeze record (RECORDS/freezes.tdg, c-store)
gets an entry for it with the replay key (recipe v2) and the content digest of its expanded contract; a broken one is
marked :broken "migrated from source". Entries already in the record are re-recorded with current digests. Generated
expansion output is not rewritten here: run `taskdagger expand` in each root that has it.
"""
import os
import sys

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path[:0] = [os.path.join(BASE, "src"), BASE]
import hy  # noqa: F401,E402
from taskdagger.nodes import Kw  # noqa: E402
from taskdagger.loader import load_suite  # noqa: E402
from taskdagger.expand import load_expanded, content_digest  # noqa: E402
from taskdagger.commands.common import contract_forms, current_hash  # noqa: E402
from taskdagger.store import load_ledger, save_ledger  # noqa: E402

MOVED = ("frozen", "broken")
NOW = "2026-12-24T00:00:00Z"


def offset(lines, pos):
    return sum(len(x) for x in lines[:pos.line - 1]) + pos.col - 1


def maturity_token(node):
    """(kw, value) of NODE's :maturity pair, else None."""
    items = list(node)
    for i in range(2, len(items) - 1):
        if isinstance(items[i], Kw) and str(items[i]) == "maturity":
            return items[i], items[i + 1]
    return None


def strip_token(text, kw, val):
    """TEXT without the ' :maturity VALUE' token; a line left blank by it goes too."""
    lines = text.splitlines(keepends=True)
    start, end = offset(lines, kw.pos), offset(lines, val.pos) + len(str(val))
    while start > 0 and text[start - 1] in " \t":
        start -= 1
    if start > 0 and text[start - 1] == "\n" and text[end:end + 1] == "\n":
        end += 1
    return text[:start] + text[end:]


def strip_sources(root):
    """Remove moved :maturity tokens from ROOT's source files; {id: maturity} of the moved contracts."""
    model, _ = load_suite(root)
    edits, moved = {}, {}
    for f in contract_forms(model):
        tok = maturity_token(f.node)
        if tok is None or str(tok[1]) not in MOVED or getattr(tok[0], "pos", None) is None:
            continue
        moved[f.id] = str(tok[1])
        path = f.file if os.path.isabs(f.file) else os.path.join(root, f.file)
        edits.setdefault(path, []).append(tok)
    for path, toks in edits.items():
        with open(path, encoding="utf-8", newline="") as h:
            text = h.read()
        for kw, val in sorted(toks, key=lambda t: (t[0].pos.line, t[0].pos.col), reverse=True):
            text = strip_token(text, kw, val)
        with open(path, "w", encoding="utf-8", newline="") as h:
            h.write(text)
    return moved


def record(root, moved):
    """Write ROOT's freeze record: every MOVED contract plus every entry already there, with current digests."""
    ledger = load_ledger(root)
    model, _ = load_expanded(root)
    out = {}
    for f in contract_forms(model):
        if f.id not in moved and f.id not in ledger:
            continue
        prev = ledger.get(f.id, {})
        entry = {"recipe": 2, "hash": current_hash(model, f), "content": content_digest(f.node),
                 "at": prev.get("at", NOW), "by": prev.get("by", "tools/migrate_maturity.py")}
        if moved.get(f.id) == "broken" or "broken" in prev:
            entry["broken"] = prev.get("broken", "migrated from source")
        out[f.id] = entry
    if out or ledger:
        save_ledger(root, out)
    return len(out)


def main(argv):
    for root in argv[1:]:
        moved = strip_sources(root)
        n = record(root, moved)
        print(f"{root}: {len(moved)} moved, {n} recorded")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
