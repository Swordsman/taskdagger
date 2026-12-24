# Inventory appendices (moved from FEATURES.md by dc-redo-tree)

Source digests the feature inventory cites. Not normative.

## Appendix A: s-expression spec digest (verbatim from design.md)


**Lexical.** Lists `( )`, symbols (kebab-case IDs, also enum values like `frozen`), keywords (`:name`), strings `"..."`, numbers (INT, FLOAT), booleans written `t` / `nil` in examples, `;;` line comments (stripped; not hash-bearing). `|` inside `bundle` separates the row variable. `ρ`, `σ` are ordinary (non-ASCII) symbols; allow any symbol as row var.

**Top form.** `(contract ID FIELD*)`; FIELD is `:keyword value`, all optional, each at most once (implied). Any field may be empty.

| Field | Value | Notes |
|---|---|---|
| :level | function, method, class, module, project | |
| :type | interface, schema, behavioral | |
| :maturity | observed, provisional, frozen, broken | |
| :interface | `(interface :signature SEXPR :invariants (SEXPR*) :side-effects (SEXPR*) :row-var sym :description STR)` | invariants usually strings; side-effects symbols, `(none)` for none |
| :hierarchy | `(contains CONTRACT*)` | nested full contract forms; examples use `...` placeholder bodies |
| :ordering | `(sequence STEP*)`, STEP = sym, `(par STEP*)`, `(seq STEP*)`, `(gate COND STEP*)` | |
| COND | `(:maturity ID STATE)`, `(:manifest KEY+)`, `(:all COND*)`, `(:any COND*)` | static, plan-time |
| :references | `(refs BINDING*)`, BINDING = `(bind (from ID :port) (to ID :port))`; also `(merge-into TARGET-PORT :strategy union\|concat\|pick-latest)` | merge-into location unspecified, see conflicts |
| :provenance | `(provenance :source-file STR :commit STR :extractor STR :extracted-at ISO8601 :confidence FLOAT[0,1])` | all required if observed |
| :fixtures | one or more `(fixture LABEL :input SEXPR :expected-output SEXPR :expected-error SEXPR :notes STR)` or `(fixture-file "path")`, spliced directly (not wrapped in a list) | LABEL is a string |
| :verification | type-check, schema-validation, test-assertion, human-review | |
| :meta | flat keyword run: `:name STR :parties (parties :provider sym :consumers (sym*)) :scope internal\|boundary\|derived :blocking BOOL :hash STR :hash-recipe-version INT` | |

Parsing note: :fixtures and :meta take a variable number of following items (fixtures until next top-level keyword; meta keyword pairs to the end or to the next contract-level keyword). Meta keys (:name, :scope...) do not collide with contract-level keys except none; a reader must know both key sets to split them.

**Signature types.** `(-> IN OUT)`; `(bundle :field Type ... | rowvar)`; Types are symbols (Int, String, Bytes, Bool, Keyword, Record, FileHandle, HTTPRequest...). Data in fixtures is a plist `(:x 5 :y "hello")`.

**Semantics.** Ordering: seq ordered, par unordered parallel, gate conditional; bare symbol = one sub-contract. Bindings: from = source output field, to = target input field; differing names = rename; parent ID allowed as target/source for upward/downward pass to parent boundary; fan-out ok; fan-in needs merge-into. Unbound fields pass through ρ; composition unifies rows (ρ must supply fields downstream needs).

**Maturity transitions.** observed->frozen (fixtures pass vs real impl, or human ratification); observed->provisional (human); observed found wrong->discard, re-extract; provisional->frozen (fixtures pass + stub + parties agree); provisional->broken; frozen->broken; broken->provisional. Observed cannot gate parallel execution; confidence never a gate.

**Validation (contract-validate).**
1. Every ID in ordering/references defined in hierarchy, or is the parent ID.
2. With non-empty ordering, each hierarchy sub-contract appears exactly once.
3. from-port exists in source output bundle; to-port exists in target input bundle.
4. observed requires provenance; frozen requires fixtures with >=1 happy (expected-output) and >=1 error (expected-error), unless ratified (then provenance records ratification).
5. Sub-contract level strictly finer: project > module > class > method/function (method and function same rank).
6. Parent :row-var in scope in subs; subs may add named fields, never drop parent's named fields.
7. Ordering acyclic.
8. Binding A->B requires A before B or in same par; backward binding is error.
Plus: fan-in without merge-into is error; observed-without-provenance is error.

**JSON mapping.**
| s-expr | JSON |
|---|---|
| `(contract id ...)` | `{"id": "id", ...}` |
| `:field value` | `"field": value` (keyword colon stripped) |
| `(contains ...)` | `"sub_contracts": [...]` |
| `(sequence ...)` | `"ordering": {"type":"seq","steps":[...]}` |
| `(par ...)` / `(seq ...)` | `{"type":"par"/"seq","steps":[...]}` |
| `(gate cond ...)` | `{"type":"gate","condition":cond,"steps":[...]}` |
| `(refs (bind ...))` | `"bindings": [{"from":{...},"to":{...}}]` |
| `(bundle :x Int \| ρ)` | `{"fields":{"x":"Int"},"row_var":"ρ"}` |
| symbol / keyword | string (keyword minus colon) |
Missing new fields map to empty/absent; legacy JSON must round-trip byte-identically (modulo canonical serialization). Unspecified details (field-name case, contract_maturity vs maturity, definition vs interface nesting, from/to object keys) are listed in conflicts with defaults.

**Hash (recipe v2).** Take hash-bearing subset only: interface.signature, interface.invariants, interface.side-effects, and each fixture's input, expected-output, expected-error (labels, notes, provenance, meta, hierarchy, ordering, references excluded). Sort invariants and side-effects lexicographically; sort fixtures by their canonical serialization; emit deterministic s-expression with sorted keyword args, single-space separation, no comments; SHA-256 over UTF-8; display first 16 hex chars; store :hash-recipe-version 2. Same contract must hash identically from JSON or s-expr.

## Appendix B: Schemas (verbatim from skill.md)


### dag.json (orchestrator.md / DAG JSON schema)
Top-level: epic, queues, chunks, contracts, tasks, edges, metadata.
- epic: id, title, description, mode (spec-only|validated|enforced)
- queues[]: id, name, purpose, inputs[], outputs[], success_criteria[], chunk_id
- chunks[]: id, name, description, queue_ids[], task_ids[] (canonical `members`), boundary_contracts[], internal_contracts[], internal_contract_count, boundary_contract_count, quality_metric (float), quality_metric_status (ok|warn|override), readiness_gate (string), boundary_contracts_frozen (bool). chunks.md adds: sub_chunks[] (recursive), verification_task (task_id, not a member).
- contracts[] (orchestrator form): id, from, to, maturity (provisional|frozen|renegotiating|violated), scope (internal|boundary), type_signature{output,input}, invariants[], side_effects[], fixtures[], notes.
- contracts[] (contracts.md form): id, name, type (interface|schema|behavioral), parties.provider, parties.consumers[], definition.language, definition.description, definition.signature?, definition.invariants?, definition.side_effects (req), contract_maturity (observed|provisional|frozen|broken), scope (derived), fixtures (req when frozen), stub{generated, path?, language?}, provenance (req when observed), verification_strategy (type_check|schema_validation|test_assertion|human_review), blocking (bool). Implied: contract_hash, verification_history.
- fixture: label, input{}, expected_output{} (happy), expected_error{} (error), notes, auto_generated (bool). Must have one of expected_output/expected_error.
- provenance: source_file, source_commit, extracted_by (agent|human), extracted_at (ISO), extraction_method (static_analysis|runtime_observation|manual), rationale?
- tasks[]: id ((queue).(subsystem).(component)), queue_id, subsystem, component, name, description, inputs[], input_artifacts[], outputs[], output_artifacts[] (must include test path), dependencies[], estimated_effort{relative_size S|M|L, token_estimate, notes}, acceptance_criteria[], metadata{requires_human_input, can_run_in_parallel, blocked_by_external_dependency, chunk_id, contracts{provides[],requires[]}, mode, notes}. Also readiness_mode (state.md: task field; executor_impl reads metadata.readiness_mode), metadata.dependency_hints (dependency_analysis.md), canonical contract_ids/chunk_id aliases.
- edges[]: from, to, contract_id, reason
- metadata: total_tasks, total_contracts, contracts_by_maturity{provisional,frozen}, contracts_by_scope{internal,boundary}, boundary_contracts_frozen, boundary_contracts_provisional, critical_path_task_ids[], critical_path_task_count, coverage_map[], assumptions[], conventions[{id, statement, applies_to[queue_id|task_id|*]}], mode, notes. Also metadata.registry_path (contracts.md, ABC check).

### state.json (state.md / State JSON schema)
- dag_id, updated_at
- tasks.{id}: status (9 states), readiness_mode, started_at, completed_at, attempts, error, output_summary, partial_artifacts[]
- contracts.{id}: maturity (provisional|frozen|broken), frozen_at, broken_at, broken_reason, stub_generated, stub_path, fixture_results{last_run, passed, failures[]}
- chunks.{id}: status (pending|building|verifying|verified|failed|blocked), child_chunk_ids[], started_at, verified_at, blocked_reason, verification_result{member_tests_passed, internal_composition_passed, boundary_conformance_passed, interaction_tests_passed, semantic_alignment_passed, failures[]}
- Needed but absent: per-pool coverage, chunk entry gate, dispatch record (dispatched_at, expected window, last signal), completion provenance (worker-reported|executor-verified|partly executor-authored), drone mode + round trips.

### manifest (manifest.md / Schema)
manifest_version, environment (development|production|ci), created_at; contract_enforcement{default_mode, chunk_gate contract|stub|verified, per_contract_overrides{id:{mode}}, contract_drift_policy notify|halt|continue}; chunk_concurrency{max_chunks_building 4, max_tasks_per_chunk 8, global_max_tasks_in_progress 16}; stub_generation{enabled, language_targets[], output_base_path .taskdagger/stubs, stub_style typed_placeholder, include_fixture_data, overwrite_policy if_contract_changed|always|never, per_contract_overrides}; fixture_runner{test_runner pytest|vitest|jest, runner_args[], timeout_seconds 120, failure_behavior fail_chunk|warn_only|retry, max_retries 2, working_directory, report_format json, report_output_path .taskdagger/fixture-reports, environment_vars, per_contract_overrides}; rate_limits{global{requests_per_minute, tokens_per_minute}, per_service{}}; human_gates[{task_pattern, gate_type approval_required, approvers[], timeout_minutes}]; secrets{resolution env_var|file|vault, env_prefix TASKDAGGER_SECRET_, vault_path}; external_services{id:{name, health_check, timeout_seconds, mock_available}}; wash{design true, blueprint true, executor true, worker false, machine_path, record_path .taskdagger/wash, closure_confidence 2, skepticism_after_passes 20, emphasis_after_passes 10, escalate_after_stalled_passes 8, token_budget{design 0, blueprint 0, executor 0, worker 50000}, per_task_overrides{task:bool}}; design{sources ask|greenfield|packages-only|any, recursion_depth_limit 3, decomposition_mode inline|delegated}; drone{default_provider, providers{key:{endpoint, model, timeout_seconds 120, max_rounds_per_task 5}}, eligible_tiers[], per_task_overrides{task:{provider, max_rounds}}}; execution_constraints{max_retries_per_task 3, checkpoint_interval_tasks 5, max_total_failures 10}; notifications{on_task_failure, on_chunk_verified, on_contract_broken: {channel slack|email|log, target}}.

### Work order (work_order_template.md)
Markdown, H1 `# Work Order: {task_id}`; H2 sections: Contract Hash (`{hash}` + replay instruction), Task (ID, Name, Description), Acceptance Criteria, Mode (+one-line meaning), Provides Contracts (per H3 contract_id: Type, Signature code block, Invariants, Side Effects, Fixtures `label: input -> expected`), Requires Contracts (per H3: Provider, Status complete|building, Path, Signature), Semantic Conventions (or explicit none sentence + precedence note), Testing Requirements (test artifact path + rules), Write Safety (conditional), Wash (conditional, A/B/C + prompt), Chunk Context (chunk id/name, exposed boundary contracts, cross-chunk stubs or none), Warm Start (conditional: previous fulfillment, delta, suggestion), Drone Execution (conditional: Provider, Timeout, Max rounds). Adversarial variant: implementation brief minus Testing Requirements; test brief without implementation.

### Contract archive entry
`{archive}/{hash16}/contract.json, work_order.md, implementation_ref`; metadata: full_hash, hash_recipe_version 1; index.json at archive root (rebuildable). Implied for hit_convention_mismatch: origin conventions stored; for sanctioned intervention: executor-authored flag.

### AAR (aar.md)
- session: report_type, session_id, project_id, generated_at, tasks_attempted/completed/failed[], chunks_verified_this_session[], contract_events{frozen[],broken[]}, observations{what_went_well, what_went_poorly, unexpected_issues, contract_notes}, carry_forward[]
- milestone: report_type, milestone_id, project_id, generated_at, progress{total_tasks, completed, percentage, chunks_total, chunks_verified}, contract_accuracy{contracts_frozen, contracts_broken, contracts_revised}, parallelism_snapshot{max_simultaneous_chunks, tasks_that_ran_in_parallel}, chunk_quality_vs_reality{chunk:{predicted_quality_metric, blast_radius_when_failed}}
- failure: report_type, failure_id, project_id, generated_at, failure_type task_failure|chunk_verification_failure|contract_drift|semantic_misalignment, convention_involved, subject_id, what_happened, root_cause_hypothesis, blast_radius{affected_tasks, affected_chunks}, recovery_path, prevention_suggestion
- completion: report_type, project_id, generated_at, summary{total_tasks, completed, failed_then_recovered, skipped, total_contracts, contracts_that_held, contracts_renegotiated}, contract_accuracy_score, chunk_quality_retrospective{chunk:{predicted_quality, actual_issues}}, parallelism_achieved{theoretical_max_parallel_chunks, actual_max_parallel_chunks, phase1_cost_vs_phase2_savings}, stub_accuracy{stubs_generated, stubs_that_matched_real, stubs_that_diverged}, verification_coverage{pools_verified_in_composition, pools_passing_tests_only, pools_with_visual_acceptance}, semantic_alignment_retrospective{conventions_declared, misalignments_caught_at_chunk_verification, misalignments_caught_at_integration, conventions_that_should_have_been_declared}, key_learnings, recommendations_for_next_project. Plus (chunks.md/executor.md) gate entered per consuming chunk.

### Design suite documents and checks
Files per SK-054. Companion node: (node ID :cat :term :gloss :tags); walkthrough adds CORRESPONDS-TO, VALIDATES. :cat ∈ notation, component, mechanism, invariant, form, protocol, record, strategy, thesis, constraint, metric, role, model. :tags ∈ root, frozen, evolvable, safety, primitive, derived, external, internal, durable, volatile, optional, aspirational. Gloss verbs: defines, enforces, provides, constrains, enables, gates, dispatches, serializes, journals, evolves, contains, maps, compresses, isolates, surfaces, mediates, bounds, tracks, imports, exports. Qualifiers: via, for, when, unless, from, to, within, at. Matrix symbols ● ○ . ↗; edge list `;; X ← A, B`. Integrity footer lines per SK-078. Checker: SK-061 list.

### Wash record
Per SK-176, in record_path; env TASKDAGGER_WASH_DIR, TASKDAGGER_WASH_ID; current-cycle pointer.
