done (UPDATED)
Files: tests/data/t1/fixture-suite (s.tdg replaced by suite.tdg :contains ("f.tdg") + f.tdg).
Code unchanged: src/taskdagger/fixtures.hy already met the current contract.
Fixtures: run_fixtures c-fixtures 16/16. pytest tests/t1/test_fixtures.py 14 passed.
Cause of the earlier failure: the fixture suite was a single s.tdg with no suite.tdg root, which the redo's tree rules
(c-tree: root is ROOT/suite.tdg, alone) no longer load, so f-add was not in the index (KeyError).
Agreement: the built run-contract on design/ gives all-true for f-expand-tree, f-collect-macros, f-expansion-digest,
f-eval-form and f-load-texts, matching tools/run_fixtures.py.
