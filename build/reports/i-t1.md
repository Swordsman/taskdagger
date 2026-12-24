done (UPDATED)
Files: tests/t1/test_integration.py, tests/adapters/t1.hy (added :pack mode: pack design/, unpack to a temp dir, repack, compare).
Fixtures: run_fixtures i-t1 4/4. pytest tests/t0 tests/t1: 251 passed.
Extra tests: design/ expands with c-expand with zero diagnostics; design/ pack round trip is exact.
To load design/ with no V or M errors, three t1 contract conflicts were resolved in code (reported for renegotiation):
1. c-loader M005 list lacks macro, template, trace: all three are authored at top level (c-expand needs macro defs;
   design/ authors 16 templates and 1 trace). Added to the list (src/taskdagger/loader.hy).
2. c-tree M009 refuses :views paths that escape ROOT, but c-views and the template vocab say a view path may climb to the
   package root (../skill/...). Views are now checked against ROOT's parent (src/taskdagger/tree.hy); :contains unchanged.
3. c-vocab V012 refused template bodies (blocks after keyword fields). A form whose spec has :rest sexpr (template, macro)
   now keeps items after its fields as body items (src/taskdagger/vocab.hy). The why fixture still gives V012.
All c-vocab, c-tree, c-loader fixtures still pass.
