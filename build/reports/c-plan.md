done (UPDATED for the redo)
Files: tests/data/t3/plan-basic, plan-cycle, plan-gate, plan-none, plan-orphan (s.tdg renamed suite.tdg: the loader walks from the root since dc-redo-tree, so s.tdg loaded nothing and every fixture saw P101).
Code unchanged: src/taskdagger/plan.hy already matches the current contract.
run_fixtures c-plan 9/9; built c-fixtures run-contract 9/9 (agree); pytest tests/t3/test_plan.py pass; check_tdg PASS; built lint on design/ 0 errors 0 warnings.
