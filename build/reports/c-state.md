done (UPDATED for the redo)
Files: tests/data/t3/exec/states/*.tdg (the six JSON state files converted to one (run-state ...) form each, written by c-store state-text, round-trip checked; JSON files removed), tests/adapters/state.hy (reads state files with c-store read-state-file; adapter-only dependency on c-store, which is built in the same tier).
Code unchanged: src/taskdagger/state.hy already keeps state as plain data.
Data dirs ab, abc, nested: s.tdg renamed suite.tdg (committed with c-plan, root walk since dc-redo-tree).
run_fixtures 54/54; built c-fixtures 54/54; pytest tests/t3/test_state.py 43 passed; check_tdg PASS; lint clean.
