done
UPDATED (redo build): adapter steps moved to the rebuilt units: schema-sample uses validate-form, schema-dag uses validate-legacy on c-bridge tree-to-json data (no JSON text), new views-check step runs c-derive check-views over a temp copy of design/ placed beside copies of ../skill and ../README.md (template views climb to the package root). Removed the dead node-json helper; tests updated (GL013, "own views fresh").
Files: tests/adapters/t4_docs.hy, tests/t4/test_integration_docs.py.
run_fixtures.py i-t4-docs: 8/8. Built runner: 0 failures. pytest test_integration_docs.py: 13 passed. check_tdg.py: all PASS.
Note: schema-dag uses c-bridge (t4-legacy, rebuilt in parallel) through tree-to-json only; it passes against the current tree's bridge.
