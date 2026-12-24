done
UPDATED (redo build).
Files: tests/adapters/t5_docs_run.hy, tests/t5/test_verify_docs_run.py, tests/data/t5/docs-run-broken/ (refreshed copy of skill/, references/orchestrator.md without trailing newline).
Acceptance:
- .venv/bin/python tools/run_fixtures.py v-t5-docs-run: 3/3 passed
- pytest: 7 passed in 80.21s (0:01:20)
- python3 tools/check_tdg.py: every check PASS. c-lint-rules on design/: 0 diagnostics; full built lint: info only (L103, L301). c-derive check-views on design/: clean.
Adapter reuses verify-chunk from the v-t5-docs-design adapter with chunk c-t5-docs-run, so members now include d-wash, d-economics and d-readme (the old list had six). Tests: both runners, plan members equal the contract list, repeated line (DL005), hand-edited v2-wash.md (d-wash D011), hand-edited llms.txt (d-readme D011), missing doc.
