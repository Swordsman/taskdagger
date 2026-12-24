done
Files: src/taskdagger/lint_contract.hy, tests/adapters/lint_common.hy, tests/adapters/lint_contract.hy, tests/t2/test_lint_contract.py
Acceptance: run_fixtures c-lint-contract 23/23 passed; pytest tests/t2/test_lint_contract.py 15 passed (fixtures via both run_fixtures.py and c-fixtures run-contract); check_tdg.py all PASS; full suite 206 passed.
Notes for reviewers:
- t1/design defect: vocab gives from/to (and merge-into's to) a first arg of type id, so the model treats them as addressable. Every bind indexes its from/to ids, model.index[leaf] can be the from form, and the loader reports M001 duplicate id for any contract also named in a bind. lint_contract builds its own contract-only index (contracts-of) instead of model.index / model.children.
- L405 counts a fixture whose expected output holds an error/warning Diagnostic as an error case, matching check_tdg.has_error_diag; otherwise every frozen check() contract in design/ (all diagnostic-only) would be flagged.
- L408 covers contains cycles and precedence cycles from (nested) sequence steps.
- Design conflict (frozen invariants vs design/): design/ puts :task on module contracts that contain function contracts (L412 x50+), nests module contracts in tier module contracts (L406), and has modules with 0, 1, 11 or 20 children (L415). Implemented as written; see i-t2-lint.

## Re-verified after dc-reneg-lint-dogfood (2026-12-22): DONE
L406 allows module in module; L412 requires a build unit (no child has contains children); L415 lower bound only for grouping contracts (a module child), upper bound 10 for all. 18/18 f-contract-check; 3 unit tests added.
