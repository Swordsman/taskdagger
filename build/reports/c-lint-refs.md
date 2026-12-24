done
Files: src/taskdagger/lint_refs.hy, tests/adapters/lint_refs.hy, tests/t2/test_lint_refs.py
Acceptance: run_fixtures c-lint-refs 7/7 passed; pytest tests/t2/test_lint_refs.py 9 passed (both runners); check_tdg.py all PASS; full suite green.
Notes:
- Resolution and load order use addressable forms other than from/to/merge-into: model.index holds bind port forms under the ids they name, which would make every bind target "resolve" (t1/vocab defect noted in c-lint-contract).
- Edge field names for structure are contains, sequence and refs (subject 'contract ID :contains' etc.), matching the f-ref-edges fixture's "contains".
- L102 applies to plain ref lists and contains; sequence duplicates are L402's, binds are compared whole within one refs.
- design/: 623 L103 infos (children declared after their module), no L101/L102/L104, one root.

## Re-verified after dc-reneg-lint-dogfood (2026-12-22): DONE
Ref fields now come from vocab types (id, ref, list of either), descending into non-addressable subforms (e.g. parties :provider/:consumers); REF-FIELDS list removed. New fixture 'unresolved phase' passes; 2 unit tests added.
