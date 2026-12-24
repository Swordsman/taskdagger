done (redo: UPDATED)
write-canonical now refuses a Code node (c-nodes invariant: 'refuses a Code with W-error') with WriteError W003. Files: src/taskdagger/writer.hy, tests/t0/test_writer.py (test_code_refused). 15/15 fixtures pass.
Minor design gap: the contracts name no specific code for refusing Code; W003 chosen as the next free W code. Renegotiate if another code is intended.
Gate: run_fixtures all pass; pytest tests/t0 125 passed; check_tdg PASS (rules, current, outputs). Full suite 1031 passed, 70 failed, all 70 pre-existing in later tiers (same set before this change minus the old f-diag-json failure); no regression.
