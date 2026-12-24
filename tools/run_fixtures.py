"""Bootstrap fixture runner: runs a unit's or contract's fixtures against its :entry.

Usage: .venv/bin/python tools/run_fixtures.py ID [ROOT]   (ID is a build unit or any contract id)
Stands in for c-fixtures (t1) until it exists; implements the same from-data / to-data / compare rules.
Exit 0 when every fixture passes, 1 on any failure, 2 on a usage error.
"""
import dataclasses
import importlib
import os
import sys
from pathlib import Path

from check_tdg import Kw, Node, Str, Sym, parse, split_form
from tdg_units import ROOT, build_units, fields, load_design, write


# ---------------------------------------------------------------- data conversion

def is_plist(x):
    return isinstance(x, list) and len(x) % 2 == 0 and len(x) > 0 and all(isinstance(k, Kw) for k in x[::2])


def from_data(x, mangle):
    """Fixture node -> Python value (c-fixtures from-data)."""
    if isinstance(x, list):
        if is_plist(x):
            return {str(k): from_data(v, mangle) for k, v in zip(x[::2], x[1::2])}
        return [from_data(y, mangle) for y in x]
    if isinstance(x, Sym) and x in ("true", "false"):
        return x == "true"
    if isinstance(x, Sym) and x == "nil":
        return None
    if isinstance(x, Str):
        return str(x)
    return x


def kwargs_of(inp, mangle):
    if inp is None or (isinstance(inp, list) and len(inp) == 0):
        return {}
    v = from_data(inp, mangle)
    if not isinstance(v, dict):
        raise ValueError(f"fixture :input is not a keyword plist: {write(inp)}")
    return {mangle(k): x for k, x in v.items()}


def quote(s):
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n").replace("\t", "\\t") + '"'


def canon(x, unmangle):
    """Python result -> canonical text (c-fixtures to-data, then written)."""
    cls = type(x).__name__
    if x is None:
        return "nil"
    if isinstance(x, bool):
        return "true" if x else "false"
    if isinstance(x, int):
        return str(int(x))
    if isinstance(x, str):
        if cls == "Sym":
            return str.__str__(x)
        if cls == "Kw":
            return ":" + str.__str__(x)
        return quote(str.__str__(x))
    if isinstance(x, (list, tuple)):
        return "(" + " ".join(canon(y, unmangle) for y in x) + ")"
    if isinstance(x, dict):
        items = sorted((str(k), v) for k, v in x.items())
        return "(" + " ".join(f":{k} {canon(v, unmangle)}" for k, v in items) + ")"
    if cls == "Diagnostic":
        parts = ["Diagnostic", ":code", canon(x.code, unmangle), ":severity", str(x.severity)]
        if getattr(x, "subject", None) is not None:
            parts += [":subject", canon(x.subject, unmangle)]
        return "(" + " ".join(parts) + ")"
    if dataclasses.is_dataclass(x):
        parts = [cls] + [f":{unmangle(f.name)} {canon(getattr(x, f.name), unmangle)}" for f in dataclasses.fields(x)]
        return "(" + " ".join(parts) + ")"
    raise TypeError(f"to-data: unsupported value of type {cls}")


def map_normal(x):
    """Node with every keyword plist's pairs sorted by key, at every depth."""
    if is_plist(x):
        pairs = sorted(zip(x[::2], x[1::2]), key=lambda p: str(p[0]))
        return [y for k, v in pairs for y in (k, map_normal(v))]
    if isinstance(x, list):
        return [map_normal(y) for y in x]
    return x


def renormal(text):
    """Canonical text with keyword plists sorted (actual side)."""
    return write(map_normal(parse(text, "<actual>")[0]))


def canon_expected(x):
    return write(map_normal(x))


def diag_list(x):
    return isinstance(x, list) and len(x) > 0 and all(isinstance(y, list) and y and y[0] == "Diagnostic" for y in x)


# ---------------------------------------------------------------- one fixture

class EntryMissing(Exception):
    pass


def load_entry(entry, mangle):
    mod, _, name = entry.partition(":")
    try:
        m = importlib.import_module(mod)
    except ModuleNotFoundError as e:
        if e.name and (mod == e.name or mod.startswith(e.name + ".")):
            raise EntryMissing(f"entry module {mod} does not exist yet (not built)") from None
        raise
    fn = getattr(m, mangle(name), None)
    if fn is None:
        raise EntryMissing(f"entry {mod} has no function {name}")
    return fn


def expected_error(spec):
    if isinstance(spec, list):
        return str(spec[0]), (str(spec[1]) if len(spec) > 1 else None)
    return str(spec), None


def run_fixture(fx, entry, hy):
    """Return (ok, detail) for one fixture form."""
    f = split_form(fx)[1]
    label = str(fx[1])
    has_out, has_err = "expected-output" in f, "expected-error" in f
    if has_out == has_err:
        return label, False, "malformed fixture"
    if not entry:
        return label, False, "contract has no :entry"
    try:
        fn = load_entry(entry, hy.mangle)
        kwargs = kwargs_of(f.get("input"), hy.mangle)
    except EntryMissing as e:
        return label, False, str(e)
    try:
        result = fn(**kwargs)
    except Exception as e:
        if not has_err:
            return label, False, f"raised {type(e).__name__}: {e}"
        want, code = expected_error(f["expected-error"])
        if type(e).__name__ != want:
            return label, False, f"raised {type(e).__name__}, expected {want}"
        if code is not None and getattr(e, "code", None) != code:
            return label, False, f"code {getattr(e, 'code', None)!r}, expected {code!r}"
        return label, True, ""
    if has_err:
        return label, False, f"returned normally, expected {write(f['expected-error'])}"
    exp = f["expected-output"]
    try:
        if diag_list(exp) and isinstance(result, (list, tuple)):
            got, want = sorted(renormal(canon(r, hy.unmangle)) for r in result), sorted(canon_expected(e) for e in exp)
        else:
            got, want = renormal(canon(result, hy.unmangle)), canon_expected(exp)
    except TypeError as e:
        return label, False, str(e)
    return label, got == want, "" if got == want else f"got {got} want {want}"


# ---------------------------------------------------------------- selection and driver

def fixtures_of(design, cid, root):
    """[(contract id, entry, fixture node)] for one contract; fixture-file forms are expanded."""
    f = fields(design["contracts"][cid]["node"])
    iface = fields(f["interface"]) if f.get("interface") else {}
    entry = str(iface["entry"]) if iface.get("entry") else None
    out = []
    for fx in f.get("fixtures") or []:
        if fx[0] == "fixture-file":
            path = root / str(split_form(fx)[0][0])
            out += [(cid, entry, n) for n in parse(path.read_text(), str(path)) if n and n[0] == "fixture"]
        else:
            out.append((cid, entry, fx))
    return out


def select(design, target):
    for u in build_units(design):
        if u["id"] == target:
            return u["provides"]
    if target in design["contracts"]:
        return [target]
    return None


def run(target, root=ROOT):
    root = Path(root).resolve()
    design = load_design(root)
    ids = select(design, target)
    if ids is None:
        print(f"run_fixtures: unknown unit or contract {target}")
        return 2
    os.chdir(root)
    for p in (str(root / "src"), str(root)):
        if p not in sys.path:
            sys.path.insert(0, p)
    import hy  # noqa: F401  (must precede any .hy import)
    rows = [(c,) + run_fixture(fx, entry, hy) for cid in ids for c, entry, fx in fixtures_of(design, cid, root)]
    for cid, label, ok, detail in rows:
        print(f"{'PASS' if ok else 'FAIL'}  {cid}  {label}" + (f"  -- {detail}" if detail else ""))
    bad = sum(1 for r in rows if not r[2])
    print(f"{len(rows) - bad}/{len(rows)} passed")
    return 1 if bad or not rows else 0


def main(argv):
    if len(argv) < 2:
        print(__doc__)
        return 2
    return run(argv[1], argv[2] if len(argv) > 2 else ROOT)


if __name__ == "__main__":
    sys.exit(main(sys.argv))
