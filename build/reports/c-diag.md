done (redo: UPDATED)
to-json renamed to-plist per f-diag-plist (JSON banned). Adapter json-of -> plist-of; tests renamed. Files: src/taskdagger/diag.hy, tests/adapters/diag.hy, tests/t0/test_diag.py. 14/14 fixtures pass.
Note: a transitional alias (setv to-json to-plist) is kept because c-cli (t5, not mine) still imports to-json; drop it when c-cli is rebuilt to --sexp output.
Gate: run_fixtures all pass; pytest tests/t0 125 passed; check_tdg PASS (rules, current, outputs). Full suite 1031 passed, 70 failed, all 70 pre-existing in later tiers (same set before this change minus the old f-diag-json failure); no regression.

Renegotiated (dc-reneg-build5 item 6): the transitional to-json alias is gone from diag.hy (no importer left); contract text unchanged.
