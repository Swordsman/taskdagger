done (NEW)
Files: src/taskdagger/lint_provenance.hy, tests/t2/test_lint_provenance.py
run_fixtures c-lint-provenance: 9/9 passed; c-fixtures run-contract agrees; pytest 7 passed.
check over design/: zero diagnostics.
Notes: L520 heads come from the vocab (any form whose spec declares :by). L522/L523 maybe = feature :status or open-question :stance in (maybe maybe-not). L525 is one diagnostic per form (subject = id), not per bad ref. Subject for id-less forms = first positional (feature id, inventory-decision number).
