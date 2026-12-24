done
UPDATED (redo build).
Files: tests/t5/test_doc_skill.py.
Acceptance:
- .venv/bin/python tools/run_fixtures.py d-skill: 2/2 passed
- pytest: 14 passed in 25.21s
- python3 tools/check_tdg.py: every check PASS. c-lint-rules on design/: 0 diagnostics; full built lint: info only (L103, L301). c-derive check-views on design/: clean.
Tree source design/skill/skill.tdg and skill/SKILL.md unchanged (already the regenerated view). Extra tests: frontmatter, each of the 12 references (now including economics and wash) named once under References, the dag.json route goes to-sexpr then Validating a suite then Freezing, router rows name who runs each phase.
Test file regenerated to the current contract: no word budget (dc-redo-rules); both fixture runners; the doc equals c-derive render-view of its template byte for byte; template and every rule node live in the owned .tdg; every rule renders (placed or a shown status) with its text present; type0 rules carry :quote; c-lint-rules clean for the unit's rules; headings in template order; references resolve; hygiene (ASCII only, no home paths, no repeated lines); invariant phrases.
