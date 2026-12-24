# Review r6d: end-to-end user journey (redo layout)

Reviewer r6d, 2026-12-24, branch td/r6d at 9595636. Installed CLI only (`.venv/bin/taskdagger`, `multiedit`), skill docs (skill/SKILL.md and references) as the only manual, temp dirs under /tmp/r6d. Repros: tests/review/r6d/test_r6d_e2e.py (21 cases, all xfail strict; each fails at its stated assertion when run with --runxfail), project text in tests/review/r6d/proj_data.py.

Journey project: a text stats library. Brief scaffolded; mission, spec, scenarios, walkthrough written; one project macro `counter` in design/macros.tdg; c-words and c-lines are `counter` calls in design/modules/core.tdg, i-stats (integration) a base form; plan.tdg holds project c-stats and module c-core.

## Findings

| id | sev | module / contract | problem | repro | fix |
|---|---|---|---|---|---|
| REVIEW-r6d-1 | blocker | c-commands-contract f-k-freeze, set-maturity (design/modules/t5-surface.tdg); c-archive f-verify-hashes | `freeze-contract` refuses every contract written as a project macro call (CC010, as the contract says). The only way left is writing `frozen` in the call by hand: no freeze gate runs, no freeze record is written, `verify-hashes` exits 0 with a CC009 warning, and a later signature edit is never caught (no CC008). Contracts compiled from the spec are therefore not lockable, which defeats the 09:48 ruling. | test_freeze_contract_freezes_a_macro_call_contract, test_edit_after_hand_freeze_of_macro_contract_is_caught | Freeze by id over the expanded contract: run the gate on the expansion, record its hash, and put maturity in the tree as a node the call reaches (a maturity arg or a `(freeze ID)` record form), never refuse; make a frozen contract without a record an error. |
| REVIEW-r6d-2 | blocker | d-orchestrator, d-design-phase (design/skill/orchestrator.tdg, design-phase.tdg) | The docs teach hand-written contracts: orchestrator.md step 1 "Write every module contract under `design/contracts/`", design-phase.md lists `design/contracts/*.tdg` as a spec part, the Freezing worked set is base forms, and no doc shows a `(macro ...)` definition or a call. The default expansion dir is `expanded/`, not contracts/. A new user cannot learn the 09:48 model from the docs. | test_skill_docs_teach_contracts_as_macro_calls | Add a worked project macro plus calls to orchestrator.md (Plan assembly step 1 and Freezing); say contract source is macro calls reached from the root and the expansion dir is generated. |
| REVIEW-r6d-3 | blocker | c-bridge f-json-to-tree; c-state/c-store writer; c-tree read-root | SKILL.md "I have a dag.json" path cannot reach a build. `to-sexpr` writes one file with the suite form and every other form; as suite.tdg every command fails M007. Split by hand into root plus member, `init` fails `CL006 WriteError W002: kw text 'project:legacy-p' would not read back` (the converter's project id). `--dag dag.json init` fails the same way, so a legacy DAG can be queried but never executed. | test_to_sexpr_output_is_a_loadable_buildable_suite, test_converted_suite_can_init_state, test_legacy_dag_init | to-sexpr writes a root suite.tdg plus a member file; the converter emits ids the state writer can write (or state keys task ids as strings). |
| REVIEW-r6d-4 | blocker | c-scaffold f-scaffold-suite | The scaffold declares no `:views`/`:outputs`, so in a new project a hand edit to a generated doc passes `lint` (only `render-docs --check` sees it). Contradicts 09:48 ("lint fails if anything that should be expanded was edited by hand") and 09:52 (docs generated like anything else). | test_scaffold_lint_fails_on_hand_edited_generated_doc | Scaffold writes the docs view and an :outputs table (contracts, docs) in suite.tdg, plus macros.tdg and walkthrough.tdg stubs. |
| REVIEW-r6d-5 | major | c-cli f-make-ctx; d-design-phase | design-phase.md: "Commands run from DIR". The root is ROOT/suite.tdg and the scaffold puts it in DIR/design, so from DIR every model command fails M003 and `lint` prints 7 false errors (L501 x6, L510) instead of M003. Work orders say run from the project folder with `--suite design`; no skill doc says so. | test_commands_run_from_the_scaffold_dir | Default the suite root to ./design when ./suite.tdg is absent and ./design/suite.tdg exists, or document `--suite design` everywhere; lint reports M003 like the rest. |
| REVIEW-r6d-6 | major | c-cli argument paths (c-commands-exec, c-commands-suite) | Path arguments resolve against the suite root, not the working dir: `report-done --evidence ev/x.tdg` from the project folder is CE004; `work-order --out wo.md` writes design/wo.md (inside design/, which the order forbids editing); `from-sexpr TDG` reads under design/. `--archive DIR` is cwd-relative. Putting evidence under design/ to satisfy it makes the tree fail M010. | test_evidence_path_is_relative_to_the_working_dir | Resolve every path argument against the working dir; only tree-internal paths are root-relative. |
| REVIEW-r6d-7 | major | c-lint f-lint | `lint`, the exit gate, reports 0 errors on trees every other command refuses: a vocab error (`term :cat domain`, V005) and an orphan .tdg under design/ (M010). | test_lint_reports_vocab_errors_other_commands_refuse, test_lint_reports_orphan_tdg | lint includes the load diagnostics (V*, M*) of load-expanded. |
| REVIEW-r6d-8 | major | c-workorder f-self-contained-check | `work-order` exits 1 on every scaffolded project: O002 "id design is named but has no definition section" (scaffold phase id `design` vs the fixed text "design/") and "id ib1" (inside a :source string). The order is still written and printed. | test_work_order_on_scaffolded_project_exits_zero | Check only ids the order cites (backquoted or in citation lines), not words of the fixed template or of quoted :source text. |
| REVIEW-r6d-9 | major | c-commands-exec f-e-report-done, f-e-record-evidence | `report-done c-lines --evidence` accepts an Evidence record whose `:contract` is c-words, and the task completes. `record-evidence --chunk c-core --check N` takes one file for all seven checks with no check of contract or label. "Done on evidence" is not enforced. | test_report_done_refuses_evidence_for_another_contract | Refuse (CE00x) evidence whose :contract is not the task (or the chunk). |
| REVIEW-r6d-10 | major | c-pack f-pack-tree, f-unpack-tree | `pack` leaves out the records dir, so after `unpack` every frozen contract is CC009 (no freeze record) and frozen-edit detection is gone; unpack also relays out every file (not the authored bytes). The user's principle: pack emits the whole tree, unpack splits it back. | test_pack_unpack_keeps_freeze_records | Pack the root's :records (freeze record at least) and source text verbatim; unpack restores both. |
| REVIEW-r6d-11 | major | c-bridge f-tree-to-json, f-json-to-tree; c-commands-suite f-s-legacy-input | tdg to dag.json to tdg drops signature, entry, side effects, review and :for and turns the ordering into binds its own lint rejects (L401 x3, L411); c-words' hash changes 055a13883b675fd3 to 06b2ac09e8bc42db, so archive replay misses. `from-sexpr` takes neither a multi-file suite (M008 per member) nor a pack (V001 taskdagger-pack); only a hand-made one-file suite works. (r3 F8 partly fixed: fixtures and kind now survive; JSON to tdg to JSON is byte-identical.) | test_bridge_round_trip_keeps_contract_identity | Carry the remaining contract fields through legacy metadata; emit ordering as ordering; from-sexpr reads the suite root. |
| REVIEW-r6d-12 | major | c-commands-common f-load-model (legacy mode) | `--dag FILE` run in a suite dir syncs that suite's run state into the legacy view: `status` reports `(:completed 1 :pending 2 :ready 1)` for a 3-task DAG (the suite's completed c-words counted), plus S027 warnings. r3-rerun open item; the data is now wrong, not just noisy. | test_dag_mode_inside_a_suite_does_not_read_suite_state | Legacy mode keeps its state beside the dag file (or in memory), never the cwd suite's records dir. |
| REVIEW-r6d-13 | major | d-wash, d-tools | wash.md says "The manifest's wash.slot picks what fills it", but no doc names the manifest file (ROOT/.taskdagger/manifest.tdg) or the slot syntax (`(wash :slot (prompt PATH))`, `none`, `:stop`); found only in src vocab. A custom prompt with no `:stop` never closes and there is no command to close a wash record, so the design exit gate ("a wash ran clean") cannot be ticked. | test_skill_docs_say_where_the_manifest_lives | Document the manifest path and slot forms in wash.md; say how a custom slot ends (its :stop, or a wash-close command). |
| REVIEW-r6d-14 | minor | c-cli f-emit / c-diag | Lint and most commands print diagnostics as `-:` with no file or line; L601 does not name the file that differs (r3 F13 still open). | test_lint_diagnostics_name_the_file | Print the subject path for file-level codes. |
| REVIEW-r6d-15 | minor | c-aar f-scaffold-aar | `aar-scaffold milestone` writes `:chunks-total 0 :chunks-verified 0` with one chunk (verified in the journey); the --file draft has no trailing newline. r3-rerun open item. | test_aar_milestone_counts_chunks | Count chunks from state. |
| REVIEW-r6d-16 | minor | c-wash / c-wash-presets | The v2-wash preset prepends "Scope: phase design, about suite." to type 0's verbatim prompt; wash.md says run it as written, and the prompt's point is no structure or goal. | test_v2_preset_sends_the_prompt_as_written | Send the preset text alone; keep scope in the record. |
| REVIEW-r6d-17 | minor | c-cli handler wrapping | Library errors escape as `CL006 WashError/WriteError`: wash-collect on a closed record (Y002), wash-prompt with a missing prompt file (Y007; wash-start does not check it), a Hy bytes literal in a fixture makes lint and expand crash with W003 and no position. | test_closed_wash_collect_is_a_plain_diagnostic | Emit the inner code as a positioned diagnostic. |
| REVIEW-r6d-18 | minor | c-commands-query f-q-completion-report | After a frozen contract is edited (CC008, `broken` lists it), `completion-report` still exits 0 with `:complete true`. | transcript step 9 | Count drifted frozen contracts as not complete. |
| REVIEW-r6d-19 | minor | d-executor | Evidence format: docs say "one .tdg form with :contract, :label, :ok and :detail"; the head must be `evidence` (a plist like contract-validate's own output is CE006). | transcript step 6 | Name the head and show one record. |
| REVIEW-r6d-20 | minor | c-aar f-validate-aar, f-compile-findings | aar-validate accepts and aar-compile compiles a finding the report does not name in :findings; aar-compile prints Python repr `Check(finding=...)`, not an s-expression. | transcript step 11 | Validate :findings membership; print checks as forms. |
| REVIEW-r6d-21 | minor | c-wash record | The wash record has no A/B/C slots (aar.md: "Wash records hold each cycle's ... A, B and C items"), and is a dataclass dump (`WashRecord`, `Slot`, `(Dict)`, `nil`) outside the vocab. | transcript step 10 | Record slots or fix aar.md; write records as vocab forms. |
| REVIEW-r6d-22 | minor | c-workorder / c-commands-contract work-order | `work-order --out` still prints the order on stdout; dogfood: `work-order c-expand` differs from build/workorders/c-t1/c-expand.md in the archive line and the trailing newline (dc-reneg-build7 says one format). | transcript step 13 | One writer for both; --out writes only the path. |
| REVIEW-r6d-23 | minor | d-tools | `migrate` still says "v2 dag.json or tdag DAG (tasks only)" with tdag undefined (r3 F16). | tools.md | Define tdag (tdag v1.3 DAG: epic, queues, tasks). |

Counts: 4 blocker, 9 major, 10 minor.

## Recheck of r3-e2e and r3-e2e-rerun findings

| r3 | status now |
|---|---|
| F1 Dragonglass --dag U001 errors | fixed for queries (warnings, data); executing a legacy DAG is now blocked, r6d-3 |
| F2 init/state lose freezes | fixed (init --force keeps freezes) |
| F3 failing evidence accepted, no chunk evidence command | fixed (CE007, record-evidence); wrong-contract evidence accepted, r6d-9 |
| F4 freeze-contract leaves source unchanged | fixed for base forms; macro calls refused, r6d-1 |
| F5 frozen signature edit not caught | fixed for base forms (CC008); not for macro contracts, r6d-1 |
| F6 AAR directory | fixed (.taskdagger/aar/HARNESS) |
| F7 AAR TODO validates, counts | TODO fixed (E006); chunk counts open, r6d-15 |
| F8 bridge drops edges, fixtures, kind | partly fixed; r6d-11 |
| F9 scaffold docs | brief format documented; run dir wrong, r6d-5 |
| F10 review syntax undocumented | fixed (orchestrator.md Freezing) |
| F11 multiedit input | fixed (s-expression edits, all-or-nothing, ME001/ME003 name the entry) |
| F12 --help lists no commands | fixed |
| F13 diagnostics `-:` | open, r6d-14 |
| F14 report in suite root breaks views | now M010 for model commands; lint misses it, r6d-7 |
| F15 commands print nothing | fixed (archive miss, no blocked tasks, no worker-phase washes) |
| F16 tdag undefined | open, r6d-23 |
| F17 prewash matches the AAR file | fixed |
| F18 lint prints JSON | fixed (s-expression with -v) |
| F19 chunks listing | fixed |
| F20 converted Dragonglass lint load | expected per SKILL.md; converted suite cannot init, r6d-3 |
| F21 multiedit console script | fixed |
| rerun: --dag in a suite dir | worse: wrong counts, r6d-12 |
| rerun: module/project contracts not freezable | documented (orchestrator.md Freezing) |
| rerun: aar chunk counts 0 | open, r6d-15 |
| rerun: no blocked after editing frozen c-add | `broken` lists it; completion-report ignores it, r6d-18 |

## Journey transcript (shortened; T = `taskdagger --suite design`, run from the project folder)

1. Scaffold: `taskdagger scaffold brief.tdg proj` wrote design/{suite,mission,spec,scenarios}.tdg. From proj, `lint`: 7 errors 6 warnings (L501 x6, L510, L512 x6); `contracts`: M003. From proj/design or with `--suite design`: lint 0 errors, 2 x L206 (r6d-5).
2. Authoring: macro `counter` plus two calls, one base contract, plan.tdg. `T expand` wrote expanded/modules/core.tdg and expanded/plan.tdg. A bytes literal fixture: lint and expand crash CL006 W003 (r6d-17). `term :cat domain`: lint 0 errors, contract-validate V005 (r6d-7).
3. `T contract-validate` x3 ok; `T freeze-check c-words --explain` ok. `T freeze-contract c-words`: CC010. With a maturity macro arg set to frozen by hand: lint 0, verify-hashes exit 0 with CC009 (r6d-1). `T freeze-contract i-stats` (base form): ok, source rewritten, record in design/.taskdagger/freezes.tdg.
4. `T plan` ok (one chunk c-core, i-stats after both counters); `T init`, `T ready` (c-lines, c-words); `T stub --all` wrote design/.taskdagger/stubs/*.py.
5. `T work-order c-words --out wo-words.md`: order written to design/wo-words.md and printed, exit 1 with O002 x2 (r6d-6, r6d-8, r6d-22).
6. Worker c-words: tests written, `T start`; `T report-done c-words --evidence ev/words-ok.tdg` CE004 (r6d-6); `--evidence ../ev/words-ok.tdg` ok; evidence under design/ gave M010 on state commands while lint stayed clean (r6d-7); `T complete` ok. A plist evidence record is CE006 (r6d-19).
7. Worker c-lines, failing then fixed: failing evidence CE007; `T fail c-lines "..."` returns it to ready (attempts 1); fixed code, report-done, complete ok. Evidence of c-words accepted for c-lines in a second run (r6d-9).
8. i-stats done; `T completion-report` exit 1, `T chunk-verify c-core` S006; `T record-evidence --chunk c-core --check 1..7`; `T chunk-verify` verified; `T expose-outputs` lists c-lines, c-words; completion-report exit 0.
9. Edit frozen contracts: a description edit leaves every hash unchanged (prose is not identity, as designed); a signature edit on i-stats gives CC008 from verify-hashes and verify-state, `broken` lists it; the same edit on hand-frozen c-words is invisible; completion-report still exit 0 complete (r6d-1, r6d-18).
10. Wash: default slot (preset v2-wash): `wash-start --phase design --about suite`, `wash-prompt` (Scope line plus the v2 text, r6d-16), `wash-collect` one reply with two numbered items then two empty replies: closed after two empty passes; a fourth collect is CL006 Y002 (r6d-17). Custom prompt via design/.taskdagger/manifest.tdg `(wash :slot (prompt "myprompt.txt"))`, found only in vocab (r6d-13): path is suite-root relative, prompt sent, never closes. `:slot none`: wash-prompt "the slot sent no prompt", one collect closes it.
11. AAR: `aar-scaffold milestone m1 --harness claude-code --file`, chunk counts 0 (r6d-15); validate E006 on TODO; filled with a detector finding: validate ok, aar-compile lists the check, wash-prewash 0 then 2 matches for a second finding not named in :findings (r6d-20).
12. Archive: archive-save c-words, i-stats; archive-list, archive-lookup hit; replay-report hit/hit/miss; from a second root with `--archive ../j/proj/design/.taskdagger/contract-archive` the same (cwd-relative, r6d-6).
13. Docs: render-docs wrote 8 files under design/docs; a second render, and a render after touching spec.tdg, are byte-identical (diff -r clean); render-docs --check and render-views --check clean; cite-verify --offline clean. A hand edit to design/docs/mission.md passes lint (r6d-4); a hand edit to expanded/plan.tdg is L601.
14. Pack: `T pack --out all.tdg` ok, `pack --check` warns P010 per file; `unpack` restores every source file relaid out, no records (r6d-10).
15. Legacy: from-sexpr on suite.tdg M008 x7, on the pack V001; on a hand-made one-file suite ok. to-sexpr back: M007 as suite.tdg; hand split: plan matches the original, lint L401 x3 L411, hash changed, init CL006 W002 (r6d-3, r6d-11). JSON to tdg to JSON byte-identical. tests/data/t5/legacy/dag.json: `--dag ... init` CL006 W002; in the suite dir `--dag ... status` counts the suite's tasks (r6d-12).
16. multiedit: read, edit --dry-run with the documented s-expression form, all-or-nothing on a failed marker (ME001 names entry 1): as documented.

## Dogfooding (taskdagger on its own design/, `--suite design` from WT/taskdagger)

- `lint`: 0 errors, 0 warnings, 24 s.
- `plan`: exit 0, 90 P211 infos (effort absent).
- `ready`: every unit, k-skeleton first (no run state).
- `work-order c-expand`: exit 0, 704 lines, 16 sections; differs from build/workorders/c-t1/c-expand.md only in the archive line and a trailing newline (r6d-22).
- `expand --check`: expansion up to date.
- No file in the worktree changed.

Note: the dogfood path passes because taskdagger's own macros hard-code `:maturity frozen` and its freeze record is written by the interim tools/record_hashes.py, so it never exercises freeze-contract on a macro call (r6d-1).

## Contracts reviewed and found correct

c-expand, c-lint-expansion, c-fixtures, c-plan, c-plan-check, c-readiness, c-graph, c-stubs, c-render, c-derive, c-views, c-cite, c-hashing, c-multiedit

## Verdict

Not ready. The plain-contract lifecycle works end to end and the generated docs regenerate byte-identical, but the redo's own model does not close: contracts written as macro calls cannot be frozen or drift-checked (r6d-1), the docs still teach hand-written contracts (r6d-2), a new project's lint does not guard its generated docs (r6d-4), and the legacy dag.json path cannot reach a build (r6d-3). Fix those four plus the run-dir and path-resolution pair (r6d-5, r6d-6), which every new user hits first.
