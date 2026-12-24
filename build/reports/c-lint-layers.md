done
Files: src/taskdagger/lint_layers.hy, tests/adapters/lint_layers.hy, tests/t2/test_lint_layers.py
Acceptance: run_fixtures c-lint-layers 13/13 passed; pytest tests/t2/test_lint_layers.py 12 passed (both runners); check_tdg.py all PASS; full suite green.
Notes:
- design/ is clean under lint-layers (no error or warning).
- Node lookup skips from/to forms (node-of), since bind ports shadow contract ids in model.index.
- L210 dependencies: :for targets, contains children, and every id of an earlier top-level sequence step; reported once per (node, dependency).
- phase-of raises KeyError for an id not in model.index, else walks contains parents.
