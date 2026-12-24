done (UPDATED)
Files: src/taskdagger/freeze_assembly.hy, tests/t2/test_freeze_assembly.py
New: expanded(model) -> #(expanded-model expansion|None) and freeze-hash(model, id, pair=None) -> HashResult recipe 2: c-expand contract-digest over the expanded contract with recipe v2 (hash-input-from-form over the expanded model) injected as the hasher.
With no project macro the model is returned as is (base forms expand to themselves; checked on design/: 0 of 1373 forms differ), so design/ pays no expansion cost.
run_fixtures: 9/9; c-fixtures agrees; pytest 3 new tests (macro call and hand expansion freeze to one hash; unknown id KeyError; freeze-check hash equals freeze-hash).
Requires c-expand and c-loader (load-forms), both t1.
