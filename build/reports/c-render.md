done
UPDATED (redo build): pack-suite now packs c-tree reached-files (the root walk, suite.tdg first, then :contains in order) instead of a folder glob with an archive exclude list; no readable root raises FileNotFoundError. Added tests/data/t4/pack-suite/suite.tdg (:contains ("a.tdg" "sub/b.tdg")); a.tdg became a term so the suite has one header. Uses taskdagger.tree (read-root, reached-files), listed under Requires.
Files: src/taskdagger/render.hy, tests/t4/test_render.py, tests/data/t4/pack-suite/{suite.tdg,a.tdg}.
run_fixtures.py c-render: 13/13. Built runner: 0 failures. pytest test_render.py: 20 passed. check_tdg.py: all PASS.
