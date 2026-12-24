done (NEW)
Files: src/taskdagger/tree.hy, tests/adapters/tree.hy, tests/t1/test_tree.py, tests/data/t1/tree/{ok,orphan,missing,escape,two-roots,no-root}.
Fixtures: run_fixtures c-tree 14/14. pytest tests/t1/test_tree.py 10 passed.
DESIGN DEFECT (c-tree invariant M009): ":views path ... escapes ROOT" is M009 and dropped, but design/suite.tdg declares
16 views that climb to the package root (../skill/SKILL.md, ../README.md, ...), and the template :path doc says paths "may climb
to the package root". read-root on design/ therefore gives 16 M009 and drops those views. Built to the contract as frozen;
the executor should renegotiate (likely: :views may climb to the package root, :contains may not).
TOOL DEFECT: tools/workorder.py sec_write_safety adds "(exists already: vendored, read-only)" when a tests/data path exists, so
creating the fixture data this order owns makes check_tdg report c-tree.md and index.md as "differs from regeneration". Not
caused by edits; check_tdg is otherwise clean. Also: tools/workorder.py --help regenerates all orders (no arg parsing).
tests/data/t1/absent is intentionally not created (FileNotFoundError fixtures).

Renegotiated (dc-reneg-build5 item 4): Root gains expansion-dir (declared (expansion :dir D), else expanded); orphans skips records-dir and expansion-dir. New fixtures declared and default expansion dir (tests/data/t1/tree/gen-declared, gen-default) and two unit tests. f-orphans 5/5.
