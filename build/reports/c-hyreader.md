done (redo: UPDATED)
Added read-hy-source: Symbol/Keyword/String/Integer/Expression as read-hy (quasiquote/unquote/unquote-splice become SLists headed by that symbol); every other model becomes Code with its source text sliced by Hy positions (hy.repr fallback); never R100; TypeError for non-str. read-hy and dual-check unchanged.
Files: src/taskdagger/hyreader.hy, tests/adapters/hyreader.hy (new, source-kinds), tests/t0/test_hyreader.py. 7/7 fixtures pass.
Still true from the first build: hyreader imports taskdagger.reader (read-text, ReadError), which the work order's Requires list omits.
Gate: run_fixtures all pass; pytest tests/t0 125 passed; check_tdg PASS (rules, current, outputs). Full suite 1031 passed, 70 failed, all 70 pre-existing in later tiers (same set before this change minus the old f-diag-json failure); no regression.
