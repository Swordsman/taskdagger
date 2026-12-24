done (UPDATED for the redo)
Files: src/taskdagger/lint.hy, tests/t2/test_lint.py
run_fixtures c-lint: 4/4 passed; pytest tests/t2/test_lint.py 10 passed.
Changes: RULE-SETS gains provenance, rules, expansion (in contract order); each check gets a ctx (reserved, root, generators); expansion runs only when root is given. lint(model, rules, reserved, load-diagnostics, root, generators).
by-rule maps codes by longest prefix: L52 provenance, L53 rules, L6 expansion, other L5 coverage (L52x/L53x sit inside coverage's L5 range; the contract does not say how by-rule attributes them).
Entry for callers: (lint model :load-diagnostics ld :root "design") runs every set. commands/contract.hy k-lint (t5) still passes no root, so the CLI skips expansion until c-commands-contract is rebuilt.
Built lint on design/ (all sets, root design, no generators): 3 errors, all from unchanged rule sets, all design defects the interim check_tdg.py does not test:
- L303 wash-slot (term :cat component) contains term wash (:cat protocol) (design/spec.tdg:19).
- L504 wt-base and wt-expand (design/spec.tdg:146,151): no walk validates them.
No warnings. provenance, rules, expansion: 0.
