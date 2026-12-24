done (UPDATED)
Files: src/taskdagger/loader.hy, tests/t1/test_loader.py, tests/data/t1/{clean,dup-id,one-bad-file,no-header,orphan-load}.
Fixtures: run_fixtures c-loader 13/13. pytest tests/t1/test_loader.py 15 passed.
Now walks from the root via c-tree (read-root, reached-files, orphans); never globs. Model.files = reached-files.
Source read by the root's :reader: hy -> read-hy-source (a Hy reader error maps to the in-house ReadError code, else R001);
canonical -> read-text + dual-check (M011). load-forms adds the in-memory closure checks (M010/M008) and M003/M004.
DESIGN DEFECT 1 (c-loader test-suite invariant vs c-tree M007): "clean = suite.tdg with header + one why" contradicts c-tree's
M007 (suite.tdg holds only its suite form) and the suite vocab doc ("alone in ROOT/suite.tdg"). Built clean and orphan-load as
suite.tdg :contains ("why.tdg") + why.tdg; all fixture expectations hold.
DESIGN DEFECT 2 (c-loader M005 list): template and trace are meta forms authored at top level in design/, but are not in the
allowed list, so load-suite on design/ gives 16 M005 (template) + 1 (trace). Plus 16 M009 from the c-tree :views defect.
Note: suite.tdg's own forms are check-formed by read-root and again by indexing; load-suite drops read-root's V codes to avoid duplicates.
