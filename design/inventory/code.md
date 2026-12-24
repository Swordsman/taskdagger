# taskdagger code inventory

Newest copy: /home/claude/swordsman/sync_swords_plugin/skills/taskdagger/references/ (abbrev R/). Older: /home/claude/cbtdag/skill/references/.
Line counts: taskdagger-cli.py 3465, washing_machine.py 1215, multiedit.py 696, design_suite_check.py 631.

## Capabilities

CLI shape: `taskdagger-cli.py [--dag P] <command> [args...] [-v] [--force] [--mode sequential|parallel|hybrid] [--tier T] [--archive P] [--json] [--impl-ref P] [--work-order P] [--explain]`. DAG path: --dag > $TASKDAGGER_FILE > ./task-dag.json|tasks.json|dag.json. State file: `<dag stem>-progress.json` beside the DAG (atomic tmp+rename write). Every load runs normalize_dag (alias mapping) first.

| id | file | command/function | what it does | I/O |
|---|---|---|---|---|
| CD-001 | taskdagger-cli.py | schema-check [--json] | normalize_dag report: alias fields mapped (metadata.contracts.provides/requires -> contract_ids, members/member_task_ids, boundary_contracts, contract_maturity, parties.provider/consumers), conflicts; exits nonzero on conflict | reads dag.json |
| CD-002 | " | status [-v] | totals for tasks/contracts/chunks, % done, boundary-frozen %, verified % | dag + state |
| CD-003 | " | queues, tasks [queue] | list queues; tasks with status, optionally by queue | dag + state |
| CD-004 | " | task <id> | full task detail plus state | dag + state |
| CD-005 | " | ready [--tier T] | tasks in status ready | state |
| CD-006 | " | blocked | blocked tasks with blocked_by/reason | state |
| CD-007 | " | crit-path (aliases critical-path, critpath) | progress along metadata.critical_path_task_ids (does not compute one) | dag metadata + state |
| CD-008 | " | deps <id>, dependents <id> | upstream / downstream tasks | dag |
| CD-009 | " | artifacts <id>, libs [id], hints, index | task artifacts, library list, DAG hints, compact id index | dag |
| CD-010 | " | structure | roots/leaves/chains/branch/merge counts, levels (assign_levels), max width, graph type label | dag |
| CD-011 | " | contracts, contract <id>, contract-status, frozen-boundary, broken | contract listing/detail, maturity rollups, boundary frozen view, broken list | dag + state |
| CD-012 | " | parallel-ready | tasks whose contracts are all frozen | state |
| CD-013 | " | chunks, chunk <id>, chunk-ready | chunk listing/detail (members, verification flags, boundary/internal contracts), chunks ready to build | dag + state |
| CD-014 | " | verify-state | detects state contradictions (e.g. CHUNK_ROLLUP_MISMATCH) | dag + state |
| CD-015 | " | init [--mode] [--force] | builds state: tasks (status, readiness_mode, attempts, max_attempts=3, timings, error_history, chunk_id), contracts (maturity, boundary flag), chunks, execution_log, metrics; roots ready | writes state |
| CD-016 | " | start / complete [msg] / fail <err> / skip / note <text> | task state machine; complete updates chunk member counts -> chunk verifying, then update_ready_status; fail retries until max_attempts then propagate_blocked + chunk failed | state |
| CD-017 | " | freeze-contract <id> [--explain] | runs validate_freeze_gate (fixture presence happy+error, S2 self-contradiction via set-arithmetic invariant vs referenced contract signature, category registry checks), sets frozen, recomputes parallel readiness | dag + state |
| CD-018 | " | break-contract <id> <reason>, promote-contract <id> <rationale> | mark broken; promote observed -> provisional/frozen tier | state |
| CD-019 | " | chunk-start / chunk-verify / chunk-fail <reason> / expose-outputs <chunk> | chunk lifecycle pending->building->verifying->verified/failed; expose outputs to consumers | state |
| CD-020 | " | contract-hash [id], verify-hashes | semantic sha256 (16 hex) over canonical {signature, sorted invariants, sorted side_effects, sorted fixtures}; signature-only hash for near-miss; compare with stored contract_hash | dag |
| CD-021 | " | archive-save <id> [--impl-ref] [--work-order], archive-lookup <id>, replay-report, archive-list, archive-info <hash>, archive-reindex | content-addressed archive `{archive}/{hash}/contract.json, work_order.md, implementation_ref` + index.json; lookup = exact -> near-miss (sig hash) -> hierarchical children (derive_constituent_contracts); conventions compatibility check | archive dir (--archive > {dag_dir}/.taskdagger/contract-archive, + $TASKDAGGER_ARCHIVE read-only) |
| CD-022 | " | helpers: normalize_dag, build_*_index, calculate_metrics, update_ready_status (sequential/parallel/hybrid), propagate_blocked, find_chains, assign_levels, calculate_max_parallelism, get_critical_path_status, canonical_contract, _hash_obj, resolve_archive_dirs, load/save/rebuild_archive_index, find_archive_entry, current_conventions | internals | - |
| CD-023 | design_suite_check.py | `design_suite_check.py [directory=design] [--version V] [--stale TEXT] [--quiet]` | validates versioned design suite docs `<name>_v<ver>.md` + companions: s-expr node/edge parsing, matrices, gloss, cycles (find_cycles), companion correspondence, walkthrough & scenario coverage, stale-term scan; exit nonzero on defects | reads design/*.md |
| CD-024 | washing_machine.py | `start --phase --about`, `prewash`, `load` (slots A legit / B junk / C), `collect` (= --collect-results), `status`; globals --cycle --json --force --open-up-and-give-me-my-stuff | context-window-washing loop: composes pass questions, detects restatements (stem/token similarity), dwindling yields/stall decides termination, not the agent | wash cycle JSON in wash_dir() + scope pointer |
| CD-025 | multiedit.py | read, edit (JSON edits on stdin), mv, cp, rm, mkdir, grep, hash (sha256 short), wc | block-addressed batch read/write with collision-free sentinel tokens (shortest_absent_token), atomic writes | arbitrary files |
| CD-026 | cbtdag/taskdagger_scheduler.py | scheduler | parallel per-file scheduler for v1.1 DAGs with files[] (alert FIFO) | dag + output dir |
| CD-027 | cbtdag/*.sh | build_check / build_digest / build_monitor / build_status_writer / taskdagger_alert_watcher | read scheduler state; periodic digest via ds; sleep-then-check wakeup (single instance); write pisces/current-status.txt + completion marker; block on alert FIFO | scheduler output dir |
| CD-028 | cbtdag/scripts | agenda_report.py / package_skill.py / session_history.py | agenda state from agenda/ dirs; package skill/ into bundles; searchable DB of Claude Code JSONL logs + git | - |

## Test results
- Newest: `python3 -m pytest -q scripts/tests/test_taskdagger_schema.py` -> 5 passed (schema normalization only; nothing covers state machine, freeze gate, archive).
- Older repo: `pytest -q /home/claude/cbtdag/tests` -> 219 passed (test_cli, test_freeze_gate, test_design_suite_check, test_multiedit, test_scheduler, etc.; run against the older CLI copy).

## Bugs
Probes in /tmp/tdprobe with a 3-task dag (a -> b -> c; b,c in chunk k1; contract c1). Line numbers refer to newest taskdagger-cli.py.

| id | status | file:line | repro | expected |
|---|---|---|---|---|
| BG-001 | confirmed | taskdagger-cli.py:2241 | `init` then `start c` (c pending, deps unmet) -> "Started" | only ready tasks may start; pending rejected |
| BG-002 | confirmed | taskdagger-cli.py:2280-2330 | `complete c` twice, without start -> both succeed; chunk shows 2/2 members, status verifying; verify-state then reports CHUNK_ROLLUP_MISMATCH | complete requires in_progress; idempotent; member count derived not incremented |
| BG-003 | confirmed | taskdagger-cli.py:2334 | complete prints "Now ready: a" (a was already ready) | list only tasks newly made ready |
| BG-004 | confirmed | taskdagger-cli.py:2344 | `fail a x` on never-started task -> "Failed attempt 0 (will retry)" | fail requires in_progress |
| BG-005 | confirmed | taskdagger-cli.py:2413 | `skip b` accepted on any status (incl. completed/in_progress); chunk counts not updated | validate status; update chunk rollup |
| BG-006 | confirmed | taskdagger-cli.py (no cycle check anywhere) | cyclic dag x<->y: schema-check clean, init succeeds with 0 ready, structure says LINEAR depth 0 | reject cycles at schema-check/init with the cycle path |
| BG-007 | confirmed | taskdagger-cli.py:2109 | dependency on unknown id "ghost": init ok, task never ready, no error | reject dangling dependency refs |
| BG-008 | confirmed | taskdagger-cli.py:2112 | duplicate task ids: init silently keeps one | reject duplicate ids |
| BG-009 | confirmed | taskdagger-cli.py:478, 2109 | `{}` dag: status/init crash KeyError 'tasks' | clean schema error |
| BG-010 | confirmed | taskdagger-cli.py:2001 | chunk-verify succeeds while boundary contract c1 is broken and verification flags were never run; it just sets both flags True | verify must require frozen boundary contracts and actual composition/conformance evidence |
| BG-011 | confirmed | taskdagger-cli.py:1508 (validate_freeze_gate) | contract in orchestrator shape (type_signature/invariants top level) skips S2 self-contradiction check: gate reads only definition.signature/definition.invariants | gate must read both shapes (as canonical_contract does) |
| BG-012 | confirmed | taskdagger-cli.py:2751 | invariants that are dicts hashed via str(): {"a":1,"b":2} vs {"b":2,"a":1} give different hashes | canonical JSON (sort_keys) for every element |
| BG-013 | confirmed | taskdagger-cli.py:2738 | `type_signature: {}` falls through `or` to definition.signature; empty/falsy values swap sources silently | explicit field presence, not truthiness |
| BG-014 | confirmed | taskdagger-cli.py:1816 | break-contract on any maturity, no effect on in-progress dependents or chunks already verified | breaking should block/flag consumers and dependent chunks |
| BG-015 | confirmed | taskdagger-cli.py:1707 | freeze-contract c1 made b "parallel_ready" with provider task a not done; freeze passes with no stored contract_hash so verify-hashes later has nothing to compare | freeze should record contract_hash; readiness semantics documented |
| BG-016 | suspected | taskdagger-cli.py:2653 assign_levels | on cycles, loop breaks and nodes are silently dropped -> wrong max parallelism | report unplaced nodes |
| BG-017 | suspected | taskdagger-cli.py:2721 | crit-path never computed; only reads metadata.critical_path_task_ids | compute longest path when absent |
| BG-018 | suspected | taskdagger-cli.py:2442 | note overwrites earlier note | append with timestamp |
| BG-019 | suspected | taskdagger-cli.py:2579 propagate_blocked | blocked tasks never unblocked when the failed task is later retried/skipped | unblock on recovery |
| BG-020 | suspected | taskdagger-cli.py:2988 | archive-save archives even with no passing fixture run (warning only) | require evidence or --force |
| BG-021 | suspected | taskdagger-cli.py:411 save_state | no lock: concurrent workers (parallel design) can lose updates | file lock or compare-and-swap |

Others probed OK: empty dag `{"tasks":[]}` init/status fine; unicode task name fine; multiedit unicode read/hash fine, bad JSON on edit gives clean error; design_suite_check on empty dir gives clean defect; washing_machine status with no cycle gives clean error.

## Diff between copies
- Older cbtdag/skill/references/taskdagger-cli.py (identical to /home/claude/cbtdag/taskdagger-cli.py) lacks the schema layer: no normalize_dag, _as_list/_as_scalar/_add_conflict/_append_mapped helpers, no schema-check command or conflict report; load_dag there reads raw JSON (newest splits read_dag_file + normalizing load_dag). Diff is ~363 lines, essentially that addition.
- design_suite_check.py, washing_machine.py, multiedit.py: identical in both copies.
- cbtdag has extra pieces absent from the plugin: taskdagger_scheduler.py, build/alert shell scripts, scripts/ tools, and a 219-test suite.
