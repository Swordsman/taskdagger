done
NEW (redo build).
Files: tests/t5/test_doc_wash.py.
Acceptance:
- .venv/bin/python tools/run_fixtures.py d-wash: 2/2 passed
- pytest: 15 passed in 25.82s
- python3 tools/check_tdg.py: every check PASS. c-lint-rules on design/: 0 diagnostics; full built lint: info only (L103, L301). c-derive check-views on design/: clean.
Tree (design/skill/wash.tdg) and both views (skill/references/wash.md, skill/wash/v2-wash.md) unchanged and fresh; the test file is new. Extra tests: no preset stop rule pattern in either shipped text; the v2-wash prompt is its own view (t-wash-v2-prompt). Its verbatim match to type 0's v2 prompt is not checkable here (the v2 source is not in this repo).
Test file regenerated to the current contract: no word budget (dc-redo-rules); both fixture runners; the doc equals c-derive render-view of its template byte for byte; template and every rule node live in the owned .tdg; every rule renders (placed or a shown status) with its text present; type0 rules carry :quote; c-lint-rules clean for the unit's rules; headings in template order; references resolve; hygiene (ASCII only, no home paths, no repeated lines); invariant phrases.
