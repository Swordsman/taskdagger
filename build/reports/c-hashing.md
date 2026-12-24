done (UNCHANGED)
Redo build round 2: re-verified against the current work order; no code change needed.
run_fixtures c-hashing: 26/26 passed; c-fixtures run-contract agrees on every leaf contract.
Built lint on design/: zero errors and warnings; check_tdg PASS.
dc-reneg-build4 (UPDATED): no JSON. Recipe 1 (json.dumps), hash-v1, H001 and H003 removed; RECIPES = {2}; identity is write-canonical of the hash-bearing subset; signature-hash takes a HashSubset (recipe 1 is H004); hash-input-from-json stays as the bridge path. run_fixtures c-hashing 18/18; pytest tests/t2/test_hashing.py 18 passed; recipe 2 hashes unchanged.
