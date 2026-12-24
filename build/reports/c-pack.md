done (NEW)
Files: src/taskdagger/pack.hy, tests/adapters/pack.hy, tests/t1/test_pack.py, tests/data/t1/pack/{ok,loose,inner-comment}.
Fixtures: run_fixtures c-pack 10/10. pytest tests/t1/test_pack.py 9 passed.
Design: members are read with c-reader read-text (canonical grammar; c-reader is not in the order's requires list, used through
its public interface). Comments are found by a string-aware scan: depth-0 full-line comments become (comment TEXT), any
other comment raises P001 subject PATH:LINE. Items are ordered by source line. Unpack writes write-pretty of each form
without its final newline, comments as their text, joined per the contract, via atomic-write.
pack-tree and pack-check raise FileNotFoundError for a missing root dir; any read-root error is P005 carrying that code.
Limitation: a suite whose source uses Hy-only syntax (Code nodes, :reader hy with quasiquote) cannot be packed, since the pack
is canonical; read-text raises on it. Not in the contract either way.
