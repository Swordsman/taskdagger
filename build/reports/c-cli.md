done (UPDATED, redo tier 5)

Files: src/taskdagger/cli.hy, tests/adapters/cli.hy, tests/t5/test_cli.py; also src/taskdagger/commands/purposes.hy (the --help command table text; no unit owns it: pack, unpack, render-views added, wash-prompt and wash-collect reworded) and tests/data/t5/make_minis.py (the generator of every t5 suite; no unit owns it). __main__.py, scripts/taskdagger-cli.py and the legacy JSON inputs unchanged.

- Output is s-expressions only: --sexp (replaces --json) prints one (result :data D :diagnostics (DIAG ...) :exit N), each DIAG c-diag to-plist as a keyword list; text views render non-string data as canonical s-expressions. No json import; c-cli no longer imports diag's to-json alias, so the executor can drop that alias from diag.hy (not mine).
- Upward needs (dc-tier-direction): GENERATORS = (stubs-generator, work-orders-generator, views-generator). Each follows the root's :outputs rows for its generator (c-stubs, c-workorder, c-derive): stubs per contract with an :entry and fixtures under the row's path; work orders per plan task stamped with the suite digest, never the clock; views via c-derive rendered. EFFECTS maps fetch, clock, read-file, match-quote, gloss. Handlers get both through their args (inject-upward), so no command module imports cli.
- Adapters read stdout as one s-expression (read-result), shared by the commands adapters.
- New unit tests: exact --sexp form, s-expression text view, generators follow :outputs rows and run through expand-tree, lint catches a hand edit of mini's expansion (L601), EFFECTS cover c-base's effect names.

For the next tier: i-t5-surface's lifecycle adapter still passes --json and parses JSON (tests/t5/test_integration.py test_legacy_case_clean now fails; it passed before only because the old CLI printed JSON). With GENERATORS registered, lint --suite design reports 262 L602 for the never-generated records/stubs (see c-commands-contract report).

Acceptance: run_fixtures c-cli 15/15 PASS; pytest tests/t5/test_cli.py 24 passed; check_tdg all PASS. Full suite: 19 failed, 1243 passed (baseline before tier 5: 71 failed); the only new failure is the i-t5-surface one above; the rest are f-q-ready (see c-commands-query), the d-* docs units and their verifications, and i-t5-surface.

Renegotiated (dc-reneg-build5 item 7): src/taskdagger/commands/purposes.hy and tests/data/t5/make_minis.py are now c-cli artifacts.
