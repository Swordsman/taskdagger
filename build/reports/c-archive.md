done (UPDATED for the redo)
Files: src/taskdagger/archive.hy, tests/adapters/archive.hy, tests/t3/test_archive.py.
Changes: no JSON. Entry dir holds contract.tdg, entry.tdg (one (archive-entry ID :conventions :executor-authored :hash :hash-recipe-version :saved-at :signature-hash) form), evidence.tdg (one (Evidence ...) line per item), work_order.md, implementation_ref; archive root holds index.tdg ((index-entry "SHORT" :hash :id :signature-hash) lines sorted). Default archive is RECORDS/contract-archive (c-tree records-dir).
Note: the short hash is written as a string atom, because a 16-hex short hash that starts with a digit is not a valid symbol (W002); contract says (index-entry SHORT-HASH ...) without saying which atom.
Data: tests/data/t3/archive/suite s.tdg renamed suite.tdg (committed with c-plan).
run_fixtures 24/24; built c-fixtures 24/24; pytest 21 passed; check_tdg PASS; lint clean.
