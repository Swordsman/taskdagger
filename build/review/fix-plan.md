# Fix plan after independent review (dc-reneg-review)

Kinds: (a) code bug, the frozen contract already states the right behaviour; (b) design gap, contracts changed in this renegotiation. Repro: flip the named strict xfail in tests/review/ to a pass (drop its xfail mark once green). r3 repros are `tests/review/r3/test_e2e.py::test_case[N]` (`run.sh N`). Totals: 40 findings, 3 (a), 37 (b).

Areas touch disjoint files. Where a finding spans two areas it is assigned to one, and the other area's part is listed there as a prerequisite item (Bp-*, marked). Order: A and B in parallel, then C.

## Area A: t0-t2 modules (9)
Files: src/taskdagger/{writer,reader,hashing,fixtures,fsutil}.hy, their adapters under tests/adapters/, tests/t0-t2.

| id | kind | contracts | files | repro |
|---|---|---|---|---|
| r1-1 | b | c-writer, f-write-canonical | writer.hy, adapters/writer.hy (:sym, :kw inputs) | test_sym_and_int_have_distinct_identity |
| r1-2 | b | c-writer, f-write-canonical | writer.hy | test_unwritable_symbol_text_refused |
| r1-3 | a | c-reader | reader.hy | test_forbidden_char_after_digit_is_r006 |
| r1-4 | b | c-hashing, f-hash-input-from-form | hashing.hy | test_v2_hash_sees_string_invariants |
| r1-5 | b | c-hashing | hashing.hy | test_v2_nested_invariant_not_python_repr |
| r1-6 | b | c-hashing | hashing.hy (use model split-node) | test_hash_and_model_agree_on_keyword_valued_field |
| r1-7 | b | c-fixtures | fixtures.hy | test_keyword_only_list_order_matters |
| r1-8 | b | c-fixtures | fixtures.hy | test_duplicate_plist_key_not_silently_dropped |
| r1-9 | b | c-fsutil, f-atomic-write | fsutil.hy, adapters/fsutil.hy (:mode) | test_atomic_write_keeps_mode |

## Area B: t3-t4 modules (13 plus prerequisites)
Files: src/taskdagger/{state,store,archive,workorder,aar,scaffold,bridge,plan}.hy, their adapters, tests/t3-t4, tests/data/t3, tests/data/t4.

| id | kind | contracts | files | repro |
|---|---|---|---|---|
| r2-1 | b | c-state, f-verify-state | state.hy; tests/data/t3/exec/states/manual-block.json | test_legal_block_event_yields_consistent_state |
| r2-2 | b | c-workorder | workorder.hy (Referenced Contracts section, O002 on bare ids and src paths) | test_work_order_is_self_contained_for_named_primitives_and_suites |
| r2-3 | a | c-archive, f-archive-save | archive.hy | test_archive_save_rejects_evidence_for_another_task |
| r2-4 | a | c-archive | archive.hy | test_lookup_does_not_trust_index_entry_whose_dir_is_gone |
| r2-5 | b | c-state (S017) | state.hy | none; add a unit test |
| r2-6 | b | c-archive | archive.hy (temp dir then rename) | none; add a unit test |
| r2-7 | b | c-state (S014 types) | state.hy | none; add a unit test |
| r3-10 | b | c-aar, f-validate-aar, f-scaffold-aar | aar.hy (E006, counts from state) | test_case[9] (with C's aar-scaffold) |
| r3-11 | b | c-bridge | bridge.hy (export plan deps, contracts, fixtures, maturity, kind; import back) | test_case[10] (with C's from-sexpr write-nothing) |
| r3-12 | b | c-scaffold, f-scaffold-suite, i-t4-work | scaffold.hy (design/ layout, stub scenarios, open question) | test_case[11] (docs part in C) |
| r3-20 | b | c-aar | aar.hy (run-checks skips AAR-DIR) | none; add a unit test |
| r3-9 module part | b | c-aar, f-file-aar | aar.hy (AAR-DIR constant, file-aar path) | Bp for test_case[8] |
| r3-22 | b | c-plan | plan.hy only if Chunk lacks verification-task access; listing itself is C | none |

Prerequisites for area C (marked Bp; same files as above):
- Bp-sync (for r3-2, r3-8): c-state sync event (fixtures on f-apply-event with :base-suite, :sync-contracts; adapters/state.hy gains both; tests/data/t3/exec/ab), S027, S028.
- Bp-ledger (for r3-3, r3-7): c-store load-ledger, save-ledger on .taskdagger/freezes.json.
- Bp-evidence (for r3-4, r3-6): c-state report-done with evidence field, S018; record-evidence check range (r2-7).

## Area C: t5 CLI, commands, docs, e2e (18)
Files: src/taskdagger/cli.hy, src/taskdagger/commands/*.hy, src/taskdagger/multiedit.hy, pyproject.toml (multiedit console script only), skill/, tools/gen_tools_md.py, tests/t5, tests/data/t5, tests/adapters for t5, tests/review/r3.

| id | kind | contracts | files | repro |
|---|---|---|---|---|
| r3-1 | b | c-commands-common, c-commands-query, f-q-ready | commands/common.hy (allow-conflict on legacy reads), query.hy; tests/data/t5/legacy/dag-conflict.json | test_case[1] |
| r3-2 | b | c-commands-common (load-world), c-commands-exec (sync, init), f-k-freeze | common.hy, exec.hy, contract.hy; needs Bp-sync | test_case[2] |
| r3-3 | b | c-commands-exec, c-store, f-k-freeze | exec.hy; needs Bp-ledger | test_case[3] |
| r3-4 | b | c-commands-exec, f-e-record-evidence, d-executor | exec.hy (record-evidence), skill/references/executor.md; tests/data/t5/mini-built | test_case[4] |
| r3-5 | b | c-commands-query, f-q-completion-report | query.hy; tests/data/t5/mini-unverified | test_case[16] |
| r3-6 | b | c-commands-exec, f-e-report-done | exec.hy (CE006, CE007); evidence/c-a-fail.json, evidence/notes.txt in mini; needs Bp-evidence | test_case[5] |
| r3-7 | b | c-commands-common (set-maturity, contract-view), c-commands-contract, c-commands-query | common.hy, contract.hy, query.hy; workorder header reads the tree; needs Bp-ledger | test_case[6] |
| r3-8 | b | c-commands-common (freeze-drift), c-commands-contract, c-commands-exec, f-k-freeze | common.hy, contract.hy, exec.hy; needs Bp-sync | test_case[7] |
| r3-9 | b | c-commands-suite, d-aar | suite.hy (aar-scaffold --file, compile and prewash read AAR-DIR), skill/references/aar.md; needs B's r3-9 module part | test_case[8] |
| r3-13 | b | d-orchestrator, d-design-phase | skill/references/orchestrator.md (Freezing heading, worked set, review), design-phase.md (brief format, layout) | none; doclint fixtures |
| r3-14 | b | c-multiedit, d-tools | multiedit.hy (entry idx), tools.md example | test_case[13] |
| r3-15 | b | c-cli, f-main | cli.hy (help epilog) | test_case[14] |
| r3-16 | b | c-cli, f-emit | cli.hy (stderr, FILE:LINE); adapters/cli.hy emit-of returns :err | none; f-emit fixtures |
| r3-17 | b | c-commands-suite | suite.hy (conversion --out anywhere, stdout default) | test_case[15] |
| r3-18 | b | c-cli, c-commands-* | query.hy, exec.hy, contract.hy, suite.hy text views | none |
| r3-19 | b | c-commands-suite, d-tools | suite.hy (migrate raw to stdout), tools.md | none |
| r3-21 | b | c-commands-contract | contract.hy (lint text view) | none |
| r3-22 | b | c-plan, c-commands-exec | exec.hy, query.hy (chunk listings show verification-task) | none |
| r3-23 | b | d-skill | skill/SKILL.md router line | none |
| r3-24 | b | c-multiedit | pyproject.toml console script multiedit | none |

Also in C: r3-12 docs part (design-phase.md) and the e2e contract: i-t5-surface case "lifecycle" in tests/adapters/t5_surface.hy, walking build/review/r3-e2e.md steps as listed in i-t5-surface's invariant. f-exec-handlers gains record-evidence and sync; regenerate tools.md with tools/gen_tools_md.py.

Count note: C's table has 20 rows; r3-9 is shared with B (module part) and r3-12's code is in B, so C owns 18 findings outright plus those two parts. A 9, B 13, C 18: 40.
