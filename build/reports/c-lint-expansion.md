done (NEW)
Files: src/taskdagger/lint_expansion.hy, tests/adapters/lint_expansion.hy, tests/t2/test_lint_expansion.py, tests/data/t2/expand/{suite,m}.tdg
run_fixtures c-lint-expansion: 7/7 passed; c-fixtures run-contract agrees; pytest 8 passed.
check-expansion on design/ (generators ()): zero diagnostics.
Interpretation a reviewer should confirm: outputs and directories of an :outputs row that carries :interim are skipped (the interim tool checks them until :until is built); core EXP outputs belong to the row whose :generator is c-expand. Without this, design/ gets L602 for every expanded/contracts/*.tdg, since contracts are still hand-written until m-contracts-to-source. The contract text does not state the skip; suggest adding it at renegotiation.
:path ":views" is a placeholder, not scanned. check(model, root, generators) is the c-lint entry ([] when root is None).

Renegotiated (dc-reneg-build5, item 5 consequence): row directories are scanned for L603 only when generators are given (EXP always); new fixture without generators only EXP is scanned; 8/8.
