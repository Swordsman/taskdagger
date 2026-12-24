done (NEW)
Files: src/taskdagger/expand.hy, tests/adapters/expand.hy, tests/t1/test_expand.py. Touched c-base (src/taskdagger/base.hy,
tests/t1/test_base.py) and c-loader (src/taskdagger/loader.hy), both t1 units of this tier, see below.
Fixtures: run_fixtures c-expand 14/14. pytest tests/t1/test_expand.py 11 passed.
Design: collect-macros reads top-level (macro ...) forms (X003/X004); expand-tree builds a c-base Env, macroexpand-1 with
Hy until the head is a base head (cycle = canonical text already on the stack, X002; else X005), then expands nested
project-macro calls; Code left over is X007. Core output EXP/FILE.tdg = header line + one canonical contract per line.
Generators are callables model -> {path: text}, run over the expanded model (load-forms of expanded nodes); X006 on reuse.
Header DIGEST = 16-hex digest-forms of the source top-level forms (layout-free).
DESIGN DEFECT (c-loader M005 vs c-expand/c-base): macro is a meta form and not in c-loader's top-level list, so the loader
dropped every project macro definition and c-expand could never see them. Loader now allows macro at top level (one-word
change, marked in code). Renegotiate c-loader's M005 list (also template, trace from the earlier report). Loader still
reports V001 for macro-call heads (e.g. (leaf f-a)); lint on a macro tree will need that relaxed too.
c-base fixes needed by c-expand: form-of accepts Hy keyword args as fields (the contract's fixture writes
(form-of "contract" id :level ...)); model->node maps a Hy bracket List to a list (quasiquoted () reads as []).
Not built: contract-digest (needs c-hashing recipe v2, tier t2; importing it would break tier direction).
