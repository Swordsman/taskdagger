done (UPDATED for the redo)
Files: src/taskdagger/manifest.hy, tests/t3/test_manifest.py.
Changes: defaults gain wash.slot (preset v2-wash) and wash.options (), log.sink records, secrets.resolve env, health-checks, notify (sink none, on gate stuck failed), provider requests-per-minute 0, health-check before dispatch on-fail halt; closure-count/skepticism/emphasis/escalate left the core and N003; sexpr fields convert to plain values (keyword lists to dicts); N011 (bad module:function entries), N012 (provider key with unimportable secrets program); manifest layers read from c-tree records-dir(ROOT).
Health-checks are held as a dict name -> settings (contract says 'list of name -> {...}', default ()); default is {}.
Design defect: c-manifest invariant moves token-budget out of the core, but f-defaults 'key defaults' still expects wash.token-budget.worker 50000; kept that one default so the fixture passes.
run_fixtures 29/29; built c-fixtures 29/29; pytest 29 passed; check_tdg PASS; lint clean.
