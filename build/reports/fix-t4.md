# fix-t4 (code updated to dc-reneg-t4 contracts)
Status: DONE except one STUCK fixture (below).
- c-fixtures: data keys verbatim both ways; only top-level :input keys hy-mangled into kwargs; keyword plists compare as maps at every depth (map-normal). tools/run_fixtures.py follows the same rules; the two runners agree.
- Adapters: unmangle steps removed (manifest, state, store); schema_export keyword-list workaround removed. wash.hy unchanged: it maps dataclass field names, which are Python identifiers, not data keys.
- c-freeze-fields: C240 accepts (json TEXT) whose JSON is an object. Dragonglass 29 regression passes; xfail removed.
- c-state: S016 for freeze-contract on an already frozen contract (held flag and evidence kind were already in place).
- c-stubs: Hy stub is a self-contained defn with a literal fixture table; adapter imports it from a temp dir.
- c-workorder: self-contained-check takes own-outputs; listed paths are exempt from O001.
- i-t4-docs: prose xfail removed; the c-bridge case runs and passes.
- tools/tests: unit count 76 (adds 2 verification tasks from dc-reneg-t3-plan); run_fixtures tests updated.
Tests: pytest 732 passed; tools/tests 28 passed; check_tdg all PASS; built lint 0 errors/warnings on design/.
STUCK: f-split-adversarial fixture "sections divided". The invariant says the implementation half keeps the full order minus Fixtures and Testing Requirements; the full order puts Chunk Context after Composability Requirements, but the fixture lists it right after Dependency Contracts. Fix: move "Chunk Context" in that fixture's :implementation list to after "Composability Requirements". tests/t4/test_workorder.py still asserts it as the one failing fixture, so the fix shows up.
