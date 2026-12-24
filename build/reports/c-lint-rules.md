done (NEW)
Files: src/taskdagger/lint_rules.hy, tests/t2/test_lint_rules.py
run_fixtures c-lint-rules: 7/7 passed; c-fixtures run-contract agrees; pytest 8 passed.
check over design/: zero diagnostics (matches tools/check_tdg.py rules: PASS).
Notes: ported from the interim check_rules/check_single_source. md block index N counts md blocks across the whole template (sections flattened), 1-based. L533 sections are a template's top-level (section ...) headings plus top. L535 only for rule texts of 20+ chars (as the interim tool; the contract gives no minimum: a reviewer may want this confirmed).
