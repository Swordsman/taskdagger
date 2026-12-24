done
NEW (redo build).
Files: tests/t5/test_doc_readme.py.
Acceptance:
- .venv/bin/python tools/run_fixtures.py d-readme: 2/2 passed
- pytest: 16 passed in 25.38s
- python3 tools/check_tdg.py: every check PASS. c-lint-rules on design/: 0 diagnostics; full built lint: info only (L103, L301). c-derive check-views on design/: clean.
Tree (design/readme.tdg), README.md and skill/llms.txt unchanged and fresh; test file new. Extra tests: no Status heading; llms.txt lists SKILL.md and every reference once, each with a when-to-load line; no operator notes or stop rule.
Test file regenerated to the current contract: no word budget (dc-redo-rules); both fixture runners; the doc equals c-derive render-view of its template byte for byte; template and every rule node live in the owned .tdg; every rule renders (placed or a shown status) with its text present; type0 rules carry :quote; c-lint-rules clean for the unit's rules; headings in template order; references resolve; hygiene (ASCII only, no home paths, no repeated lines); invariant phrases.
