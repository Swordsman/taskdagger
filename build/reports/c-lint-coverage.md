done
Files: src/taskdagger/lint_coverage.hy, tests/adapters/lint_coverage.hy, tests/t2/test_lint_coverage.py
Acceptance: run_fixtures c-lint-coverage 8/8 passed; pytest tests/t2/test_lint_coverage.py 10 passed (both runners); check_tdg.py all PASS; full suite green.
Notes:
- Tree-node test uses the first form of a tree head carrying the id, not model.index (from/to forms shadow contract ids there; see c-lint-contract report).
- L512's not-kind is satisfied by any of why-not/what-not/how-not; its subject is "why-not" when none exists (the contract names no head for it).
- L511 phase inheritance walks contains parents locally (lint-layers is a sibling, not a listed requirement).
- Design conflicts on design/: L502 x4 (scenarios exercise how-not forms hn-*, which the invariant does not count as tree nodes) and L510 (design/ has no open-question; check_tdg treats any open-question as a finding). Implemented as written; see i-t2-lint.

## Re-verified after dc-reneg-lint-dogfood (2026-12-22): DONE
Nots (why-not what-not how-not) count as tree nodes for L502/walk checks. 7/7 f-coverage-check; 1 unit test added.
