UNCHANGED (redo build, re-verified 2026-12-23)
Code and tests already meet the current work order; no files changed.
Fixtures: tools/run_fixtures.py c-bridge 14/14; built fixtures.hy run-contract agrees (all ok, same counts).
pytest tests/t4/{aliases,bridge,migrate,legacy_integration}: 46 passed. tools/check_tdg.py: rules, current, outputs PASS.
Dragonglass 29 regression passes; canonical-JSON round trip of sift dag.json is byte-identical.
Note for reviewer: src/taskdagger/cite.hy and freeze_fields.hy (other tiers) still import json despite the redo's JSON ban; bridge is meant to be the only JSON reader/writer.
Full suite (no changes, so before = after): t0 125, t1 128, t2 224, t3 153 all pass; t4 171 pass / 47 fail / 4 errors, t5 237 / 62, review 31 / 8; all failures in units outside c-t4-legacy (being rebuilt in parallel).

Renegotiated (dc-reneg-build5 item 2): new f-read-json, read-json(path) -> dict (the one JSON reader; B010 for a non-object top level); load-json-forms reads through it. run_fixtures c-bridge 27/27; tests/t4/test_bridge.py passes.
