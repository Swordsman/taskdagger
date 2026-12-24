done
UPDATED (redo build).
Files: tests/adapters/t5_docs_design.hy, tests/t5/test_verify_docs_design.py, tests/data/t5/docs-design-broken/ (refreshed copy of skill/, SKILL.md without trailing newline).
Acceptance:
- .venv/bin/python tools/run_fixtures.py v-t5-docs-design: 3/3 passed
- pytest: 6 passed in 77.76s (0:01:17)
- python3 tools/check_tdg.py: every check PASS. c-lint-rules on design/: 0 diagnostics; full built lint: info only (L103, L301). c-derive check-views on design/: clean.
Adapter now takes members and artifacts from the derived plan (c-plan chunk c-t5-docs-design, docs tasks) and adds c-derive check-views on the package root: each D010/D011 whose path is a member artifact becomes (member-id code artifact-path), artifact-path relative to the package root. A member without a 'real file clean' fixture (d-readme) uses its first fixture with expected output (). Paths not under skill/ (README.md) are linted from the package root. The broken copy was stale (old tools.md headings gave an extra DL001); refreshed. Tests: both runners, plan members equal the contract list, a repeated line (DL005), a hand-edited doc in a copied tree (D011), a missing doc (FileNotFoundError).
Uses taskdagger.loader, fixtures and model besides the listed requires (load the suite, read fixture inputs).
