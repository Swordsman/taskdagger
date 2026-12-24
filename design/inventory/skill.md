# taskdagger skill documentation: feature inventory

Scope: /home/claude/swordsman/sync_swords_plugin/skills/taskdagger/ (SKILL.md, README.md, resilience.md, contributing.md, references/*.md). Paths below are relative to that folder. Kind: M = mechanical (a tool can check or do it), P = procedural (agent instruction, docs-enforced only).

Older copy diff (/home/claude/cbtdag/skill/): only references/orchestrator.md differs. The newer copy adds one subsection, "Field names: canonical and accepted aliases", between "Top-level keys" and the epic schema: a table of alias normalization done by the CLI on load (task contract_ids <- metadata.contracts.provides+requires order-preserving union; task chunk_id <- metadata.chunk_id; chunk members <- member_task_ids, task_ids; chunk boundary_contracts <- boundary_contract_ids; contract contract_maturity <- maturity; parties.provider <- from; parties.consumers <- to scalar or list), and the rule that conflicting non-empty spellings make the CLI exit unless TASKDAGGER_ALLOW_SCHEMA_CONFLICT=1. Nothing removed.

| id | requirement (one line, concrete) | kind | source | notes |
|---|---|---|---|---|
| SK-001 | Pipeline: design suite on disk -> dag.json (contracts+chunks) -> per-task work order .md -> implementations | P | SKILL.md / Core architecture | |
| SK-002 | Preservation priority: design suite > fulfilled contracts > dag.json (dag.json regenerable from suite) | P | SKILL.md / Core architecture | |
| SK-003 | Phase router: 0 Design, 1 DAG assembly, 1.5 Dependency analysis, 2 Execution, 3 Verification, 4 Retrospective; detect phase, load only that phase's references | P | SKILL.md / Phases and role routing | |
| SK-004 | Ambiguous phase: ask "Do you have a design suite? A dag.json? Or are we starting from scratch?" | P | SKILL.md / Phases and role routing | |
| SK-005 | Phase 0 must run on Type 1 (user-facing); Phase 1 on Type 2 or a fresh dedicated Type 1 session; workers Type 2 per task | P | SKILL.md / Harness awareness | |
| SK-006 | Phase 1.5 skippable for planning-only DAGs, not skippable before real dispatch (runtime dependency closure must be owned) | P | SKILL.md / Phases; dependency_analysis.md / Output | |
| SK-007 | Design suite is mandatory: six documents always (mission, spec, scenarios, walkthrough, structural companions, aimpack package); no lightweight path; refuse to proceed without it | P | SKILL.md / Critical rules; design_phase.md / The suite | |
| SK-008 | Never load full dag.json into worker context; use CLI surgical queries or work orders | P | SKILL.md / Critical rules; executor.md / Critical rules | |
| SK-009 | Frozen contracts are immutable; change only via renegotiation: frozen -> broken -> provisional -> re-freeze | M | SKILL.md / Critical rules; contracts.md / Maturity lifecycle | CLI must refuse edits to frozen contracts |
| SK-010 | Freeze requires fixtures: >=1 happy-path (expected_output) and >=1 error-case (expected_error) | M | SKILL.md / Critical rules; contracts.md / Fixture schema | |
| SK-011 | Fixtures must be executable, not pseudocode | P | contracts.md / Fixture schema | hard to check mechanically |
| SK-012 | Chunk outputs invisible to consumers until chunk verification passes (expose-outputs only after verified) | M | SKILL.md / Critical rules; chunks.md / Chunk verification | |
| SK-013 | Blast radius chunk-bounded: only boundary contract failure propagates outward | M | SKILL.md / Critical rules; chunks.md / Blast radius | |
| SK-014 | Executor never does a worker's job; intervention needs user permission first | P | SKILL.md / Critical rules; worker_autonomy.md / The doctrine | |
| SK-015 | Split justification: both halves keep quality_metric >= threshold AND new boundary contract+fixtures cost < smaller half's implementation cost | M | SKILL.md / Critical rules; chunks.md / Split justification | cost = token estimate |
| SK-016 | Threshold relaxes as replay cache matures (coarser ~0.5-0.7 early) | P | chunks.md / Cache maturity relaxes the threshold | |
| SK-017 | Tests are part of implementation; never separate "write tests" tasks; task done only when full suite (fixtures+unit tests) passes | M | SKILL.md / Critical rules; orchestrator.md / Phase 3.5 | check: no task whose name/description is test-only |
| SK-018 | Replay never bypasses chunk verification or integration testing | P | SKILL.md / Critical rules; work_order_template.md / Replay caution | |
| SK-019 | Declare semantic conventions explicitly (units, signs, orientation, coordinates, index base, tz, encoding, null/empty, ordering, terms of art) | P | SKILL.md / Critical rules; design_phase.md / 2 | |
| SK-020 | Phases end with a wash that runs clean; default on for design/blueprint/executor, off for worker; address findings before gate opens | P | SKILL.md / Critical rules; wash.md / Where a wash is required | |
| SK-021 | Save fulfilled contracts to disk post-build (contract archive) | M | SKILL.md / Critical rules; work_order_template.md / Contract archive integration | |
| SK-022 | DAG assembly runs in a disposable context, not carried forward | P | SKILL.md / Critical rules; orchestrator.md token note | |
| SK-023 | Replay: before dispatch, look up contract hash in archive; on hit run old implementation against new fixtures; pass -> skip worker | M | SKILL.md / Contract replay; executor.md / Phase 2 | |
| SK-024 | Hierarchical lookup: composite (parent boundary) hash first, then child contract hashes -> partial warm start | M | SKILL.md / Contract replay | verdict partial_warm_start:n/m |
| SK-025 | Near-miss (same signature, different invariants/fixtures) -> dispatch with previous implementation as warm start | M | SKILL.md / Contract replay; contracts.md / Signature-only hash | |
| SK-026 | Cross-language replay via universal semantic IR | P | SKILL.md / Contract replay | aspirational, not buildable now |
| SK-027 | Work order contents: description+acceptance, provides contracts, requires contracts (stub/real path), chunk context, mode, nothing else (no DAG, other tasks, state) | M | SKILL.md / Work orders; work_order_template.md | |
| SK-028 | Workers report done (summary + test results) or stuck (blocker) | P | work_order_template.md / Worker protocol | |
| SK-029 | Readiness predicates parallel_ready (all incoming edge contracts frozen), sequential_ready (all deps completed), hybrid (both); selected by task readiness_mode | M | SKILL.md / Key concepts; state.md / Readiness predicates | |
| SK-030 | Operating modes spec-only / validated / enforced with distinct behaviors; default validated | M | SKILL.md / Operating modes; orchestrator.md / Operating modes | |
| SK-031 | enforced mode emits stub spec per frozen contract (input type, hardcoded happy return, error raise, file path) and a chunk verification task per chunk | M | orchestrator.md / Operating modes | |
| SK-032 | Stub: runnable implementation of frozen contract generated from signature+fixtures; returns happy fixture value, raises contracted error on error inputs, placed at configured path | M | contracts.md / Stub generation; executor_impl.md / Stub generation | path {output_base_path}/{contract_id}/stub.{ext} per language target |
| SK-033 | User-facing explanations: what taskdagger is; new user -> Phase 0; "I have a spec" = doc 2 of 6, write rest; "I have dag.json" -> verify then Phase 2 | P | SKILL.md / Communicating with users | |
| SK-034 | Reference file table lists design_suite_check.py, taskdagger-cli.py, washing_machine.py, multiedit.py as tools; agent must not load their source into context | P | SKILL.md / Reference files | multiedit: block-addressed batch reads, marker spans, all-or-nothing writes |
| SK-035 | Failures should be reported as GitHub issues (tags resilience, spec-gap, edge-case); AI helps draft: phase, file, what spec said, what happened, proposed fix; mention spec gaps proactively | P | resilience.md | |
| SK-036 | Fulfilled contracts shareable to public archive; wanted-contract issues are self-contained work orders | P | contributing.md | |
| SK-037 | Agents must not fetch operator docs (wash thresholds) unless a human asks | P | README.md / For operators | |
| SK-038 | Design: elicit project, accept any detail level; ask sourcing policy (packages, public repos, own work, prior-art search, greenfield; nuanced answers allowed) | P | design_phase.md / 1 | |
| SK-039 | Calibrate jargon to user; define terms inline; informed consent | P | design_phase.md / 1 | |
| SK-040 | Proactive prior-art search during design if user wants, surfaced per component | P | design_phase.md / 1 | |
| SK-041 | Exhaust decisions across categories: architecture, data model, APIs, deps/prior art, errors, security, config, testing, deployment, scope, conventions, contract hierarchy | P | design_phase.md / 2 | |
| SK-042 | Every contract at every level has four structures: interface, hierarchy, ordering (DAG of sub-contracts), references (state-transfer bindings) | P | design_phase.md / 2 Contract hierarchy | grammar in design/13-contract-sexpr-spec.md (not in skill) |
| SK-043 | Stack/library choices are assumptions until verified against installed library; record library+version in contract | M | design_phase.md / 2; orchestrator.md / 4.6a | |
| SK-044 | Mission contains: what, problem, capabilities (aspirational labeled), why architecture, competitive pos, cooperative pos, flat invariants list; excludes implementation, mechanisms, examples, scenarios, section numbers, schemas, CLI commands | P | design_phase.md / Document 1 | partial mech check: no § numbers, no code blocks |
| SK-045 | Mission/spec conflict: question mission first, then fix spec | P | design_phase.md / Document 1 | |
| SK-046 | Spec structure: key terms first, normative deps, prior art, architecture+diagram, per-component sections, operations, protocols, schemas, config w/ defaults, deps w/ versions, conventions section, scope IS/IS NOT, implementation phases, open questions | M | design_phase.md / Document 2 | checkable as required headings |
| SK-047 | Spec open-questions section must exist; "No open questions" is not acceptable | M | design_phase.md / Document 2 | |
| SK-048 | Spec rules: self-contained, § cross-refs, forward refs marked, decisions state chosen + rejected + why, no stale text, numbering consistent, terms consistent | P | design_phase.md / Document 2 | numbering/forward refs mech-checkable |
| SK-049 | Scenarios: one section each; situation -> trace -> mechanisms exercised; coverage of common, failure, novel, performance, self-modification, unanticipated cases; introduce no mechanism | M | design_phase.md / Document 3 | design_suite_check flags mechanisms not in spec |
| SK-050 | Walkthrough: covers every spec mechanism, plain language, no spec § numbers in prose, section order mirrors spec, decision provenance | M | design_phase.md / Document 4 | coverage via CORRESPONDS-TO |
| SK-051 | Four structural companions (one per prose doc) | M | design_phase.md / Document 5; design_suite_companion.md | |
| SK-052 | Package suite with `aimpack pack --timestamps --checksum sha256 --author ... -o design/<project>_vX.Y.Z.aimpack.txt design/*_vX.Y.Z.md`; ext .aimpack.txt; all docs same version in filename; prose + companions included | M | design_phase.md / Document 6 | |
| SK-053 | Version bump: minor for fixes/additions, major for architectural changes; scoped to project suite only, not taskdagger's own packaging | P | design_phase.md / Document 6 | |
| SK-054 | On-disk layout design/{mission,spec,scenarios,walkthrough}_vX.md + *_companion_vX.md + <project>_vX.aimpack.txt + archive/; spec may be split across files; superseded versions moved to archive/ before overwrite | M | design_phase.md / On disk | |
| SK-055 | Recursive decomposition: per component ask prior art exists? simple enough? if neither, sub-decompose with abbreviated suite (at least sub-spec + sub-contracts) | P | design_phase.md / 4 | |
| SK-056 | Termination: axiomatic (single responsibility, bounded scope) or satisfied by approved prior art; depth bound design.recursion_depth_limit default 3 flags for review; operator may halt | M | design_phase.md / 4 Termination | depth counter checkable |
| SK-057 | Each decomposition level emits sub-spec, sub-contracts, axiom inventory (with why terminal), prior-art inventory (dependency + what it provides) | M | design_phase.md / 4 What it emits | |
| SK-058 | Decomposition verification: union of sub-contract interfaces covers every parent capability | P | design_phase.md / 4 Verification | |
| SK-059 | Decomposition mode inline or delegated, recorded in manifest design.decomposition_mode | M | design_phase.md / 4; manifest.md / Design configuration | |
| SK-060 | Cross-document consistency after any change; companions re-validated; multi-pass stale-text grep; every fix round includes stale sweep | P | design_phase.md / 5 | |
| SK-061 | Mechanical validation before wash: `python3 design_suite_check.py design/ --version vX`, optional `--stale "<term>"`; reports unsafe refs, orphans, cycles, unmarked forward refs, duplicate edges, gloss violations, sections w/o node, nodes w/o section, walkthrough coverage gaps, scenarios introducing mechanism | M | design_phase.md / 6 | |
| SK-062 | Multi-model QA optional, only for high-priority/complex; internal-consistency + physical-feasibility reviewers; iterate to convergence | P | design_phase.md / 7 | |
| SK-063 | Design exit gate: wash clean (if wash.design), then ask user only specific decisions, then one final "anything else?" question | P | design_phase.md / 8 | |
| SK-064 | Validating an existing suite: read fully, identify missing docs, check against rules, write missing (mission first), run steps 4-8 | P | design_phase.md / Validating an existing suite | |
| SK-065 | Brownfield: propose boundaries, user confirms, extract observed contracts only there, row polymorphism (rho) bounds fields | P | design_phase.md / Brownfield | |
| SK-066 | Extraction protocol steps 1-6: survey, propose boundaries (sides, needs, why), extract (interface, hierarchy, ordering seq/par, references bind from/to), validate, integrate into suite, completion criteria | P | design_phase.md / Extraction protocol | |
| SK-067 | Observed contracts carry mandatory provenance (source_file, source_commit, extracted_by, extracted_at, method) | M | design_phase.md / Step 3; contracts.md / Provenance schema | |
| SK-068 | Brownfield DAG leaf dependencies resolve to observed contracts instead of tasks | M | design_phase.md / Brownfield | schema needs a way to express this |
| SK-069 | Rule 1 zero semantic loss; Rule 2 standalone reconstructability from mission+spec alone | P | design_phase.md / The two rules | |
| SK-070 | Design completion checklist (6 docs versioned+packaged, rules, checks clean, QA converged if used, decomposition done, prior art w/ versions, wash clean, user confirms); transition message "The design suite is complete. Ready to move to DAG assembly?" | P | design_phase.md / Completion | |
| SK-071 | Companion node `(node ID :cat :term :gloss :tags)`; ID equals source section number | M | design_suite_companion.md / The node model | |
| SK-072 | :cat enum of 13 values; :tags enum of 12 values | M | design_suite_companion.md / The node model | see Schemas |
| SK-073 | No unsafe references: every required term defined by a prior node or a marked forward ref (↗) that resolves | M | design_suite_companion.md / Constraint 1 | |
| SK-074 | No orphaned definitions except nodes tagged root; multiple roots is a finding | M | design_suite_companion.md / DEFINES... | |
| SK-075 | No circular dependencies | M | design_suite_companion.md / Constraint 2 | |
| SK-076 | Dependencies in adjacency matrices (● structural, ○ reference, . none, ↗ forward) or sparse edge lists `X ← A, B`; section-level matrix; each edge stated exactly once | M | design_suite_companion.md / Dependencies live in matrices | duplicate edges are a defect |
| SK-077 | Gloss grammar: VERB OBJECT [QUALIFIER]*, 20 verbs, 8 qualifier prefixes, SYMBOL = lowercase-hyphenated | M | design_suite_companion.md / The gloss grammar | |
| SK-078 | Integrity report footer with unsafe refs, orphans, cycles, grammar violations (all must be 0), forward refs listed with resolving node, category coverage x/13, tag coverage x/12; computed not estimated | M | design_suite_companion.md / Integrity report | |
| SK-079 | Walkthrough companion nodes add CORRESPONDS-TO (spec section) and VALIDATES; spec node with no corresponding walkthrough node = coverage gap | M | design_suite_companion.md / Walkthrough companions | |
| SK-080 | Companions non-normative; Phase 1 reads only mission+spec; other docs consulted only for ambiguity; gaps are findings | P | orchestrator.md intro; design_suite_companion.md | |
| SK-081 | Orchestrator init: suite present -> decompose; tdag DAG present -> offer migration; neither -> ask | P | orchestrator.md / Initialization | |
| SK-082 | Migration tdag->taskdagger: verify integrity, synthesize provisional contracts per edge, auto_generated fixtures (1 happy+1 error), chunk per queue (sub-chunk if >5 subsystems), compute quality metric, freeze clear matches, output migration report + JSON | M | orchestrator.md / Migration mode | |
| SK-083 | Clarification: max 3 rounds of 2-3 questions, then assume; record in metadata.assumptions | P | orchestrator.md / Phase 1 | |
| SK-084 | Normalization: epic (kebab id, title, 1-3 sentence description); 3-8 queues; conventions {id, statement, applies_to explicit} | M | orchestrator.md / Phase 2 | counts checkable |
| SK-085 | Check declared conventions against contracts they touch before freezing | P | orchestrator.md / Phase 2 | |
| SK-086 | Decomposition sizes: 3-7 subsystems/queue, 2-6 components/subsystem, 3-10 primitive tasks | M | orchestrator.md / Phase 3 | warn-level |
| SK-087 | Task ID format (queue).(subsystem).(component), kebab-case, unique, immutable | M | orchestrator.md / Phase 3 | |
| SK-088 | Primitive task criteria: single unit, unambiguous, >=1 artifact, testable acceptance criteria | P | orchestrator.md / Phase 3 | ">=1 output_artifact" mechanical |
| SK-089 | Token estimate guide (simple 500-800, CRUD 900-1400, complex 1400-2200, API 1200-1800, config 300-500) incl. tests | P | orchestrator.md / Phase 3 | |
| SK-090 | Every task's output_artifacts includes an explicit test file path | M | orchestrator.md / Phase 3.5 | |
| SK-091 | No two tasks claim the same artifact path (tests included) | M | orchestrator.md / Phase 3.5 and Phase 6 | |
| SK-092 | Test scoping: tests assert over own artifacts; repo-wide invariants as superset/boundary checks | P | orchestrator.md / Phase 3.5; work_order_template.md / Testing Requirements | |
| SK-093 | Contract per edge with ID `contract:(A.id)→(B.id)`; type_signature output/input in domain language; invariants; side_effects or ["none"] | M | orchestrator.md / 4.1-4.2 | |
| SK-094 | All contracts start provisional; consistency check (adjacent types match, shared artifacts agree); inconsistencies are blocking issues | M | orchestrator.md / 4.4-4.5 | |
| SK-095 | Freeze candidate: full signature, consistent, fixtures, both parties reviewed | M | orchestrator.md / 4.6 | "reviewed" procedural |
| SK-096 | Non-stdlib symbol in signature needs library name + verified version before freezing; else provisional-pending-verification and first consumer told to report stuck on API divergence | M | orchestrator.md / 4.6a | |
| SK-097 | Scaffold contract enumerates the runtime dependency closure as a deliverable | M | orchestrator.md / 4.8 | |
| SK-098 | Chunking default queue = chunk; split if >5 subsystems after asking user | P | orchestrator.md / 5.1; chunks.md / Chunking defaults | |
| SK-099 | Every task in exactly one chunk; no unassigned task; members connected subgraph | M | orchestrator.md / 5.2; chunks.md / Invariants | |
| SK-100 | Contract scope derived: internal if provider and all consumers in same chunk, else boundary | M | contracts.md / Scope rules; orchestrator.md / 5.3 | |
| SK-101 | quality_metric = internal/(internal+boundary), target >=0.5; below -> warn and offer merge/re-chunk/override, never unilateral | M | orchestrator.md / 5.4-5.5; chunks.md / Quality metric | status ok/warn/override |
| SK-102 | Provisional boundary contract: enforced blocks output; validated flags as blocking; spec-only noted | M | orchestrator.md / 5.6 and Operating modes | 5.6 text contradicts table, see below |
| SK-103 | Every tier has >=1 composing/integration task; UI tiers have a render+visual-verify task | M | orchestrator.md / Phase 5.5; executor.md / Integration gate | "tier" undefined |
| SK-104 | Validation checks: graph integrity (no cycles task+chunk graphs, valid IDs, >=1 root, >=1 terminal), artifact flow (inputs sourced, orphan outputs warn), coverage, missing work, collisions, effort (nothing > L), contract completeness (edge has contract, contract has fixtures, no TBD in frozen), boundary freeze, consistency, requirement coverage_map | M | orchestrator.md / Phase 6 | |
| SK-105 | Orchestrator output = markdown validation report then DAG JSON code block | M | orchestrator.md / Output format | |
| SK-106 | CLI normalizes field aliases on load; conflicting non-empty spellings exit unless TASKDAGGER_ALLOW_SCHEMA_CONFLICT=1 | M | orchestrator.md / Field names (new copy only) | |
| SK-107 | Blueprint wash over graph, contracts, chunk cuts, conventions before any boundary freeze (wash.blueprint) | P | orchestrator.md / Exit gate | |
| SK-108 | Task states: pending, ready, in_progress, completed, failed, blocked, skipped, waiting_human, partial, with the transition table | M | state.md / Task states, Task transitions | |
| SK-109 | Contract states provisional/frozen/broken (+observed per contracts.md) and transitions | M | state.md / Contract states; contracts.md | |
| SK-110 | Chunk states pending, building, verifying, verified, failed, blocked (nested only) and transitions | M | state.md / Chunk states | |
| SK-111 | Nested rollup: parent building->verifying needs all children verified; parent blocked when child boundary broken, back to building on re-freeze; child internals never roll up | M | state.md / Nested chunk state rollup | |
| SK-112 | Three gates: contract_gate (all validated+frozen), parallel_ready + chunk_gate, sequential_ready for integration | M | state.md / Three execution gates | |
| SK-113 | DAG JSON immutable, state JSON mutable | M | state.md intro | |
| SK-114 | State durability: commit on session boundaries only OR reconstruct on resume (init + freeze loop + commit history); pick one | P | state.md / Ephemeral environments | CLI init needed |
| SK-115 | Backward compat: DAG without contracts/chunks degrades to tdag; readiness_mode defaults sequential | M | state.md / Backward compatibility | conflicts with executor_impl default parallel |
| SK-116 | Manifest override hierarchy: task/chunk metadata < manifest < CLI overrides | M | manifest.md intro | |
| SK-117 | Environment profiles development/production/ci with listed defaults | M | manifest.md / Environment profiles | |
| SK-118 | Manifest validation: stubs enabled if boundary contracts exist; fixture runner if not spec-only; external services defined; human gates cover requires_human_input tasks; drift policy set when frozen contracts exist; chunk_gate stub needs stub_generation.enabled; wash.machine_path resolves in multi-pass; wash.blueprint enabled when freezable contracts | M | manifest.md / Validation | |
| SK-119 | chunk_gate contract (default)/stub/verified determines when consumer chunk may start; all require frozen boundaries; completion report records gate per consuming chunk and its claim limit | M | manifest.md / Chunk gate; executor.md / Chunk gate; chunks.md / Chunk readiness gate | |
| SK-120 | Wash per_task_overrides enables/disables worker wash per task | M | manifest.md / Wash configuration | |
| SK-121 | Multi-pass tuning keys (skepticism 20, emphasis 10, stalled 8, closure_confidence 2, token_budget) passed as CLI flags to washing_machine.py | M | manifest.md / Multi-pass tuning | |
| SK-122 | design.sources ask (default; block if unavailable)/greenfield/packages-only/any | M | manifest.md / Design configuration | |
| SK-123 | Drone config: default_provider, providers{endpoint, model, timeout_seconds, max_rounds_per_task}, eligible_tiers, per_task_overrides; provider-agnostic chat-completion | M | manifest.md / Drone configuration | |
| SK-124 | Human gates by task_pattern regex, approval_required, approvers, timeout_minutes | M | manifest.md / Schema | |
| SK-125 | Contract schema fields per contracts.md table (id, name, type, parties, definition.*, contract_maturity, scope, fixtures, stub, provenance, verification_strategy, blocking) | M | contracts.md / Schema | differs from orchestrator schema |
| SK-126 | blocking always true for boundary contracts in enforced mode | M | contracts.md / Schema | |
| SK-127 | side_effects required, ["none"] explicit; shared resource writes block parallel execution | M | contracts.md / Schema; parallelism.md | parallel conflict detection possible |
| SK-128 | Internal contracts may stay provisional during build, resolved before chunk_verification; boundary frozen before consuming chunk builds | M | contracts.md / Scope rules | |
| SK-129 | observed -> frozen via fixtures pass or human ratification, both need rationale via `promote-contract <id> <rationale>` recorded in verification_history; observed -> broken on contradiction | M | contracts.md / Observed contracts | verification_history field not in schema |
| SK-130 | Freeze gate consistency checks: self-contradiction, ABC/signature agreement (needs registry else skip), invariant field backing (backtick fields), fixture well-formedness, filter subset; blocking errors naming contract+defect; `freeze-contract --explain <id>` | M | contracts.md / Freeze gate consistency checks | run without executing project code |
| SK-131 | Hash recipe v1: canonical {signature, invariants sorted str, side_effects sorted str, fixtures (input/expected_output/expected_error only, None omitted, sorted by json dumps sort_keys)}; json.dumps sort_keys ensure_ascii default separators; sha256 utf-8; 16 hex display, full_hash stored | M | contracts.md / Hash recipe | fallbacks definition.* -> top-level -> default |
| SK-132 | Signature-only hash for near-miss detection | M | contracts.md / Hash recipe | |
| SK-133 | Archive entries record hash_recipe_version: 1 | M | contracts.md / Recipe versioning | |
| SK-134 | `verify-hashes` recomputes, compares to stored contract_hash, exits nonzero on mismatch | M | contracts.md / Verification | |
| SK-135 | Conventions vs contracts precedence: frozen contract > convention > labels (not constraints); genuine conflict = escalation (worker reports stuck) | P | contracts.md / Conventions vs contracts | |
| SK-136 | Chunk schema per chunks.md (members, boundary/internal contracts, sub_chunks recursive, verification_task not a member, quality_metric) | M | chunks.md / Schema | |
| SK-137 | Chunk verification checks 1-7: member suites, internal composition with real impls, boundary fixtures vs real, interaction tests, semantic alignment, quality metric not degraded, no undeclared boundaries | M | chunks.md / Chunk verification | |
| SK-138 | Verification records per-pool coverage; unexercised pool reported "unverified" | M | chunks.md / Chunk verification; executor.md / Integration gate | |
| SK-139 | Drift policy notify (log, continue, flag) / halt (pause consumers) / continue (log) | M | executor.md / Contract drift; chunks.md / Blast radius | |
| SK-140 | Recursive chunks executed by a sub-executor whose Type 0 is the parent; parent verification checks own boundaries only; nested internals never re-verified | P | chunks.md / Recursive chunks; executor.md / Recursive execution | |
| SK-141 | Executor prerequisites: validated dag, state initialized (tasks pending, contracts DAG maturity, chunks pending), manifest or defaults, CLI, work order dir | M | executor.md / Prerequisites | |
| SK-142 | Pre-dispatch smoke check per pool: worker can import deps and run test command; detect zero-test silent pass | M | executor.md / Prerequisites | |
| SK-143 | Phase 1 contract verification: boundaries frozen, frozen have passing fixtures, consistency, stubs (enforced); provisional boundary -> halt | M | executor.md / Phase 1 | |
| SK-144 | Phase 2 loop: parallel-ready, chunk-status, replay check, work order, dispatch, collect, update state, chunk transitions, drift check | M | executor.md / Phase 2 | |
| SK-145 | Phase 3 integration: switch to sequential_ready, cross-chunk composition, boundaries vs real, interaction and semantic alignment tests, generate AAR | M | executor.md / Phase 3 | |
| SK-146 | Visual acceptance: UI task carries rendered screenshot artifact; UI pool cannot be claimed verified without it | M | executor.md / Integration gate | |
| SK-147 | Adversarial verification option: separate test author sees only contract/fixtures/acceptance; executor runs both suites, reports intersection; targets: inert mechanisms, security/ordering-critical, subtle contracts; cheap substitute question per test | P | executor.md / Adversarial verification; work_order_template.md / Test-authoring brief | |
| SK-148 | Validate a failing probe against contract fixtures before believing it | P | executor.md / Orchestration discipline | |
| SK-149 | Orchestration discipline: brief says how to read files; bind start to dispatch (or reconcile in_progress vs live workers per wave); check own selection logic vs DAG; harness status != task status; quarantine dead worker output | P | executor.md / Orchestration discipline | reconcile is mechanizable |
| SK-150 | Checkpoint commits state not-a-completion, in-flight tasks, per-artifact status; nothing marked complete on checkpoint | P | executor.md / Durability | |
| SK-151 | Unreported worker: re-dispatch same order; if adopted, record executor-verified; never mark complete what was not reported | M | executor.md / Durability | needs a provenance field on completion |
| SK-152 | After compaction re-read state from disk | P | executor.md / Durability | |
| SK-153 | Task failure: ask worker, check retry budget, reset to ready, partial re-dispatch with context, exhausted -> failed + assess contract | P | executor.md / Failure handling | |
| SK-154 | CLI queries: parallel-ready, sequential-ready, chunk-status, contract-status, task, task-contracts, task-stubs, contract, stub, chunk, chunk-members, chunk-boundary | M | executor.md / CLI commands reference | |
| SK-155 | CLI mutations: start, complete "summary", fail "error", freeze-contract [--stub-path], break-contract "reason", verify-chunk, fail-chunk "reason", expose-outputs (+ promote-contract, freeze-contract --explain from contracts.md) | M | executor.md / CLI; contracts.md | |
| SK-156 | CLI archive: contract-hash [id], verify-hashes, archive-save (--impl-ref, --work-order), archive-lookup, replay-report, archive-list, archive-info <hash>, archive-reindex (rebuild index.json) | M | executor.md / Contract archive / replay | |
| SK-157 | All CLI commands accept --json; --archive PATH; default archive {dag_dir}/.taskdagger/contract-archive; $TASKDAGGER_ARCHIVE extra read location; TASKDAGGER_FILE default dag; --dag flag | M | executor.md / CLI; executor_impl.md / CLI integration | |
| SK-158 | Lookup verdicts: hit, hit_convention_mismatch (warm start), partial_warm_start:n/m, warm_start_candidate, miss | M | executor.md / Contract archive / replay | conventions must be stored in archive entry |
| SK-159 | Executor wash before chunk verification passes, before integration, before escalation; non-converging wash may escalate as-is | P | executor.md / Wash gates | |
| SK-160 | Session handoff: one live-state location (state directories todo/doing/done/blocked, claims with who/when, stale reclaimable); README not status; handoff declares date/commit/assumptions; retire completed handoffs; Precedence footers; artifacts linked from live-state; cross-session refs with session id + transcript path (.after-action-reports/<harness>/<UTC-timestamp>/) | P | executor.md / Session handoff | |
| SK-161 | Work order sections in order: Contract Hash, Task, Acceptance Criteria, Mode, Provides Contracts, Requires Contracts, Semantic Conventions, Testing Requirements, Write Safety (cond), Wash (cond), Chunk Context, Warm Start (cond) | M | work_order_template.md / Work order schema | |
| SK-162 | Semantic Conventions section includes conventions whose applies_to matches task or "*"; if none, explicit "No project-wide conventions apply to this task." | M | work_order_template.md | |
| SK-163 | Test artifact path allocated; task with tests but no test path is malformed | M | work_order_template.md / Generation 4a | |
| SK-164 | Write Safety section when task modifies existing files or large outputs (atomic temp+swap, chunked appends) | M | work_order_template.md / Write Safety | trigger heuristic needed |
| SK-165 | Wash section only when wash.worker true or task in per_task_overrides; embeds wash prompt text; omitted otherwise | M | work_order_template.md / Wash; Generation 11 | |
| SK-166 | Generation steps 1-12 incl. hash, archive check, replay skip, warm start, write .md | M | work_order_template.md / Generation process | |
| SK-167 | Replay candidate from project with different/absent conventions -> warm start not hit | M | work_order_template.md / Replay caution | |
| SK-168 | Adversarial split: implementation brief (no Testing Requirements) and test-authoring brief (contract, acceptance, conventions, testing reqs, no implementation) | M | work_order_template.md / Test-authoring brief | |
| SK-169 | Drone work orders add Drone Execution section: Provider, Timeout, Max rounds; completion summary reports mode: drone and round-trip count | M | work_order_template.md / Drone-piloted task; drone_execution.md / Accounting | |
| SK-170 | Storage `.taskdagger/work-orders/{task_id}.md`, `.result.md`, `.artifacts/` | M | work_order_template.md / Storage convention | |
| SK-171 | Archive `.taskdagger/contract-archive/{hash}/contract.json, work_order.md, implementation_ref`; index.json; shared cross-project location same structure | M | work_order_template.md / Contract archive integration; executor.md | |
| SK-172 | Stuck reports are also washed (when wash enabled) | P | work_order_template.md / Worker protocol | |
| SK-173 | Wash prompt text verbatim; numbered items; then slots A (real findings), B (considered and rejected), C (unsettled); unsure goes to C | P | wash.md / The prompt; Slot discipline | prompt has a typo "su v" |
| SK-174 | Wash scope: artifact review vs session sweep; recursion does not re-wash frozen parent boundary; escalate systemic findings to Type 0; present specific findings to user | P | wash.md / Scope, Recursion, Escalating | |
| SK-175 | washing_machine.py `start --phase <p> --about "<s>" --multi-pass`; records in .taskdagger/wash/ (gitignored) | M | wash.md / The multi-pass machine | |
| SK-176 | Wash record contents: phase, subject, per-pass yield sequence, A findings w/ rationale, B w/ why, C unresolved, clean pass number | M | aar.md / Wash records | restatement flags also mentioned |
| SK-177 | Remote wash: send stdlib-only washing_machine.py, set TASKDAGGER_WASH_DIR and TASKDAGGER_WASH_ID, return the record with work product | M | distributed_execution.md / Washing across environments | machine walks up for .taskdagger/ |
| SK-178 | AAR session/milestone/failure/completion reports with triggers (session boundary; chunk verified, queue done, 25/50/75%; failures; all verified+integration) | M | aar.md / Report types | |
| SK-179 | AAR pointer added to live-state doc in same step | P | executor.md / Session handoff | |
| SK-180 | Distributed: resolve completion signaling, deliverable transfer, comm channel before dispatch; environment intake table | P | distributed_execution.md | |
| SK-181 | Self-containment check before skill-less dispatch: conventions present, write safety where applicable, zero references to skill reference files | M | distributed_execution.md / Skill availability | lint work orders for "references/" or ".md" refs |
| SK-182 | Transfer: MIME multipart in .txt (mimepack/aimpack/.mime.txt); no base64 unless binary; never compress; paste if no upload; rename .md -> .md.txt | P | distributed_execution.md / Transfer mechanics | |
| SK-183 | Dispatch record: dispatch timestamp, expected completion window (from effort), last known signal; past window w/o signal = lost -> re-dispatch | M | distributed_execution.md / Lost-worker detection | |
| SK-184 | Worker autonomy ladder: talk, reset, different model, different environment | P | worker_autonomy.md / The ladder | |
| SK-185 | Sanctioned intervention: 4 conditions (complete+worker gone, blocks others, mechanical no contract implementation, re-dispatch disproportionate); recorded; artifact marked partly executor-authored and excluded as clean cache entry | M | worker_autonomy.md / Sanctioned intervention | archive must refuse such entries |
| SK-186 | Unexplained failure -> suspect contract, renegotiate, log failure AAR | P | worker_autonomy.md / Failure diagnosis | |
| SK-187 | Discovery spike tasks for interfaces not yet specifiable | P | parallelism.md / The real constraints | |
| SK-188 | Build briefing before first dispatch/resume: workers count, waves, cost profile, noteworthy jobs (milestone, large, unusual, bottleneck, skippable); no human time estimates; collect pause points, constraints, external envs, comm channel | P | build_briefing.md | replay-report used here; waves computable |
| SK-189 | Drone: foreground calls with explicit client timeout, stall timeout between tokens (DRONE_STALL_TIMEOUT_S default 300), heredoc bodies, withhold pilot's tests, bounded retries with backoff (max_rounds_per_task) | P | drone_execution.md / Dispatch mechanics | |
| SK-190 | Dependency analysis: candidate libs, contract alignment, stub support, fixture support, record dependency_hints in task metadata; advisory | M | dependency_analysis.md / Process | dependency_hints field |
| SK-191 | Runtime closure per pool: list deps and name owning task; executor checks before dispatch; no tooling prescribed | M | dependency_analysis.md / Output | |
| SK-192 | Optional community detection / min-cut chunk proposal using quality metric + split cost check, for user confirmation | M | dependency_analysis.md / Optional | |
| SK-193 | executor_impl data structures: enums TaskStatus, ContractMaturity, ChunkStatus, ReadinessMode; is_parallel_ready / is_sequential_ready / is_ready | M | executor_impl.md | enums omit observed and chunk blocked |
| SK-194 | File layout .taskdagger/{dag.json, state.json, stubs/, work-orders/, contract-archive/, fixture-reports/, manifests/{development,production,ci}.json} | M | executor_impl.md / File layout | |
| SK-195 | Fixture runner: configured runner + args, timeout, failure_behavior fail_chunk/warn_only/retry, max_retries, JSON report to report_output_path | M | manifest.md / Schema; executor_impl.md / Fixture runner | |
| SK-196 | Resume/state commands must reconstruct completion from commit history (init) | M | state.md / Ephemeral environments | requires `init` CLI command not in CLI list |

## Schemas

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

## Contradictions and vague items

1. Contract maturity enum: orchestrator schema says provisional|frozen|renegotiating|violated; contracts.md/state.md say observed|provisional|frozen|broken. Default: observed|provisional|frozen|broken; map renegotiating->broken, violated->broken on load.
2. Contract shape: orchestrator uses from/to/type_signature/top-level invariants; contracts.md uses parties/definition.*. Default: accept both via alias normalization, canonical = contracts.md form, hash recipe already falls back.
3. Contract consumers: orchestrator `to` is one task per edge contract (contract:(A)→(B)); contracts.md has consumers[] list. Default: consumers list; one contract per edge still enforced, list length 1 from orchestrator.
4. Chunk members field: orchestrator task_ids vs chunks.md members. Default: members canonical (as new alias table says).
5. orchestrator.md 5.6 says enforced "blocks output", spec-only/validated "flag and proceed"; mode table says validated flags as blocking, spec-only noted not blocking. Default: enforced blocks; validated reports blocking error but still emits; spec-only warns.
6. readiness_mode default: state.md says DAGs without contracts/chunks default sequential; executor_impl defaults parallel and reads metadata.readiness_mode, state.md calls it a task field. Default: task.readiness_mode (alias metadata.readiness_mode), default parallel when contracts exist, sequential when the DAG has no contracts.
7. executor_impl enums omit observed and chunk blocked; executor_impl contract_hash differs from recipe v1 (no fixture field stripping, no definition.* fallback). Default: recipe v1 in contracts.md is authoritative.
8. Observed contracts "participate in parallel_ready the same way provisional ones do", but parallel_ready requires frozen. Default: observed and provisional both do NOT satisfy parallel_ready; observed edges from existing code (no provider task) count as satisfied.
9. Brownfield leaf dependencies "resolve to observed contracts instead of tasks", but edges need from task. Default: allow contract with parties.provider null/"external" and an edge-less requires entry.
10. contracts.md fixture requirements contain a truncated sentence "When a contract's signature" (source defect). Default: complete as "names a non-stdlib symbol, record library and version" per orchestrator 4.6a.
11. state.md/contracts.md provisional->frozen needs "stub generated", but stubs are only emitted in enforced mode and chunk_gate contract needs none. Default: stub required only when stub_generation.enabled.
12. "tier" (integration placement, drone eligible_tiers) is undefined vs queue/chunk/wave. Default: tier = queue.
13. verification_history, contract_hash, dependency_hints, registry_path, per-pool coverage, chunk entry gate, dispatch record fields referenced but not in schemas. Default: add as optional fields.
14. `init`, `promote-contract`, `freeze-contract --explain` are referenced but absent from executor.md CLI list. Default: implement them.
15. CLI flag naming: executor_impl calls `taskdagger-cli.py --dag`, executor.md uses TASKDAGGER_FILE env. Default: support both, flag wins.
16. manifest.md wash.machine_path default is skill-relative while the validation line says workers cannot resolve skill-relative paths; validation bullet line duplicated in manifest.md and SKILL.md reference table has a duplicated `wash.md` row fragment and a stray blank line. Default: resolve path relative to project root, fix doc duplication.
17. chunk_gate stub "requires stub_generation.enabled" while ci profile disables stubs with chunk_gate contract: consistent; but production profile chunk_gate stub with default_mode enforced: fine. No action.
18. Wash prompt contains garbage token "su v" before example; drone_execution.md references manifest Wash configuration for token budget backstop (wash budget, not drone). Default: strip "su v"; add a drone token budget or reference wash.token_budget explicitly.
19. Grammar for contract s-expressions and modularity-and-file-index.md are referenced (design/13-contract-sexpr-spec.md) but not shipped with the skill. Default: ship a minimal grammar reference or drop the dependency.
20. Split threshold "threshold" vs fixed 0.5 target. Default: configurable `chunking.quality_threshold` default 0.5.
21. Design suite mission "does NOT contain section numbers" vs companions need node IDs matching section numbering for mission. Default: mission companion uses heading ordinals as IDs.
