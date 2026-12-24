done (UPDATED for the redo)
Files: src/taskdagger/store.hy, tests/adapters/store.hy, tests/t3/test_store.py.
Changes: no JSON. RECORDS = c-tree records-dir(ROOT). state.tdg is one canonical (run-state K V ...) form (to-data/from-data; empty dicts under known dict keys restored on read); checkpoints.tdg holds (checkpoint :revision :at :event) lines; freezes.tdg holds (freeze ID :recipe 2 :hash :at :by) lines sorted by id. append-checkpoint takes an optional manifest; a (program ENTRY) log.sink is also called with the event form. New load-checkpoints helper.
Note: commands/common.hy and commands/contract.hy (t5) use load-state/save-state/load-ledger/record-freeze through the same signatures; record-freeze entries now carry recipe 2.
run_fixtures 11/11; built c-fixtures 11/11; pytest 15 passed; check_tdg PASS; lint clean.
