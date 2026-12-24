"""Re-record the freeze record design/records/freezes.tdg from the design tree with the built c-hashing (recipe v2).

Usage: .venv/bin/python tools/record_hashes.py [ROOT]
One record kind (dc-redo-tree, c-store): (freeze ID :recipe 2 :hash FULL :content C :at T :by B), one per contract of the
expanded tree, sorted by id, nothing else in the file. An entry whose digests are unchanged keeps its :at and :by. The
digests come from tests.adapters.t2_contracts:hash-record: the replay key, recipe v2 over each expanded contract
(c-freeze-assembly freeze-hash), and the content digest of the whole expanded contract (c-expand content-digest,
dc-fix6-A S2), the two digests freeze-contract records. Used by the
executor to re-record after a renegotiation (frozen, broken, re-frozen) of many contracts at once.
"""
import re
import sys
from datetime import datetime, timezone
from pathlib import Path

BASE = Path(__file__).resolve().parent.parent
OUT = BASE / "design" / "records" / "freezes.tdg"
REC = re.compile(r'\(contract-hash (\S+) :recipe (\d+) :full "([0-9a-f]{64})" :content "([0-9a-f]{64})"\)')
OLD = re.compile(r'\(freeze (\S+) :recipe (\d+) :hash "([0-9a-f]{64})"(?: :content "([0-9a-f]{64})")? :at "([^"]*)" :by "([^"]*)"\)')


def main(argv):
    root = argv[1] if len(argv) > 1 else "design"
    sys.path[:0] = [str(BASE / "src"), str(BASE)]
    import hy  # noqa: F401  (enables .hy imports)
    from tests.adapters.t2_contracts import hash_record
    text = hash_record(str(BASE / root) if not Path(root).is_absolute() else root)
    old = {m[0]: m for m in OLD.findall(OUT.read_text())} if OUT.exists() else {}
    now = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    lines = []
    for cid, recipe, full, content in sorted(REC.findall(text)):
        prev = old.get(cid)
        same = prev and prev[2] == full and prev[3] in ("", content)
        at, by = (prev[4], prev[5]) if same else (now, "tools/record_hashes.py")
        lines.append(f'(freeze {cid} :recipe {recipe} :hash "{full}" :content "{content}" :at "{at}" :by "{by}")')
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text("\n".join(lines) + "\n")
    print(f"wrote {OUT.relative_to(BASE)} ({len(lines)} contracts)")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
