done (UPDATED, redo tier 5)

Files: src/taskdagger/commands/common.hy, tests/t5/test_commands_common.py (adapter and __init__.hy unchanged).

- No JSON (dc-json-ban, dc-reneg-build4): json import and json-text removed. Ctx's output flag is as-sexp (was as-json).
- load-model uses the current c-loader interface: load-suite(root) for a suite (load-texts-at and the design/-only text filter are gone; the root's :contains decides what is read); legacy mode stays bridge load-json-forms (allow-conflict) then loader load-forms.
- New shared helpers plain and sexp-text: the one rendering of result data as canonical s-expressions (Diagnostics via c-diag to-plist, records as keyword lists of their fields, sets sorted). c-cli's --sexp output and text views, and k-lint -v, use them.
- New unit tests: Ctx fields, load-model on mini and on a missing root, sexp-text of records and diagnostics, and a scan that cli.hy, every commands module and multiedit.py hold no json import.

Acceptance: run_fixtures c-commands-common 5/5 PASS; pytest tests/t5/test_commands_common.py 15 passed; check_tdg all PASS.
