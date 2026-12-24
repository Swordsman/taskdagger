done (UPDATED)
Files: src/taskdagger/freeze.hy
freeze-check runs every check over the expanded model (c-freeze-assembly expanded) and its hash is freeze-hash of the expanded contract, never the source text of a macro call. A macro-call contract id now resolves (it is indexed only after expansion).
run_fixtures: 11/11; c-fixtures agrees; tests/t2/test_freeze.py passes.
