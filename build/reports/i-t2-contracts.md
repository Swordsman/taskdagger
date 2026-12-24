done (UPDATED)
Files: tests/t2/test_contracts_integration.py, tests/adapters/t2_contracts.hy, tests/data/t2/freeze-defects
Fixed: the defect sample's s.tdg renamed suite.tdg (the loader walks from the root since dc-redo-tree; with s.tdg nothing loaded and :blocked was ()).
The hash-record test reads the single freeze record design/records/freezes.tdg (build/contract-hashes.sexp is gone) and compares each hash with freeze-hash of the expanded contract; hash-record (used by tools/record_hashes.py) now uses freeze-hash; freezes.tdg re-recorded, unchanged.
run_fixtures 3/3; pytest 5 passed.
Design note for the executor: the fixture notes still name registry.json (JSON is banned, dc-json-ban); the vendored file stays JSON until the contract is renegotiated to an s-expression registry.
