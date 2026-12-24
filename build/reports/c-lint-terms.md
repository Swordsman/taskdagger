done
Files: src/taskdagger/lint_terms.hy, tests/t2/test_lint_terms.py (adapter: shared tests/adapters/lint_common.hy, check-codes)
Acceptance: run_fixtures c-lint-terms 13/13 passed; pytest tests/t2/test_lint_terms.py 14 passed (both runners); check_tdg.py all PASS; full suite green.
Notes:
- L304 "any string field" read as a form's own field values (a str, or the str items of a plain list), plus its id or term symbol and its :term; nested headed values (interface, fixtures) are not string fields. Otherwise the lint contracts' own signatures and invariants, which quote the default ('chl',), would flag themselves.
- L302 skips a term whose layers differ only between nots and one plain layer (L209's case).
- design/: 59 L301 infos and one L304 error: features.tdg F-out-22 :text "Wash Phase 0 via CHL-companion machinery". Design defect (reserved word in an out-of-scope feature text) or the reserved list needs an exemption; not edited.
