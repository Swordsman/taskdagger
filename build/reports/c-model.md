done
Files: src/taskdagger/model.hy, tests/adapters/model.hy, tests/t1/test_model.py, tests/data/t1/contains/s.tdg
run_fixtures c-model: 12/12 passed. pytest tests/t1/test_model.py: 12 passed; full suite passes. check_tdg: all PASS.
Notes:
- model.hy also owns construction, used by the loader: split-node, make-form, collect-forms(vocab, file, nodes), make-model(root, files, forms, vocab). The vocab is passed in (duck-typed); model imports only taskdagger.nodes.
- Model.forms = every headed top-level form plus every nested addressable form (preorder, file then position order). Nested non-addressable forms (cite, interface...) are reached via field.
- Nested forms are found by vocabulary types only (form/list/or), so sexpr values such as fixture :input are never indexed.
- Form and Model are frozen with eq=False (hash by identity) because they hold dicts.
- Form.id is None for term forms; terms are keyed by term symbol in Model.terms. First occurrence wins in index/terms; the loader reports duplicates.
- contains/s.tdg gives c-a :maturity frozen (the contract text omits it) so the file is also vocab-clean.

## Re-verified after dc-reneg-lint-dogfood (2026-12-22): DONE
No code change: model already derives addressability from vocab arg types, so (ref contract) ports are not indexed. f-field fixture count 3->4; added test_bind_ports_not_indexed. All fixtures pass in both runners.
