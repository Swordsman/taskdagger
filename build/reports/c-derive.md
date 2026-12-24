done
NEW (redo build): src/taskdagger/derive.hy renders every :views entry of the root (features, errata, plan-summary, gate-sweep, docs, template), write-views writes them under ROOT, check-views gives D010/D011/D012.
Files: src/taskdagger/derive.hy, tests/adapters/derive.hy, tests/t4/test_derive.py, tests/data/t4/views/{suite.tdg,f.tdg}.
run_fixtures.py c-derive: 10/10. Built runner: 0 failures. pytest test_derive.py: 12 passed. check_tdg.py: all PASS.
Byte identity: test_byte_identical_to_interim_render_views proves rendered("design") equals tools/render_views.py render_all() for all 37 view files (paths, docs dirs and bytes), and check-views on design/ is clean. tools/render_views.py can be retired.
Contract notes for the executor:
- c-derive invariants mix two specs of check-views: check-views(root) with its own D010-D012 semantics (implemented, fixtures use it) and "check-views(root, generators) is c-lint-expansion check-expansion restricted to view paths, L60x mapped to D01x". Implemented the direct comparison; generators is accepted and unused.
- Template kind is rendered from the block language (md, rule, section, rules) as the first invariant states, not through c-base evaluation as the second invariant says; both yield identical output today.
- render-view takes an extra template argument (the view's :template) for kind template; the contract signature omits it.
- The interim script did not exclude rules placed by (rule ID) from (rules) bullets; c-derive follows the contract and excludes them (no effect on design/ today).
