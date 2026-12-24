# v2 behavioural prose traced into v3

Scope: every behavioural rule in the v2 skill (SKILL.md and references/*.md; .py sources only noted) traced to the v3 skill (skill/), design tree (design/, FEATURES.md) and code (src/taskdagger/). Written by a type 2 worker, 2026-12-22. Not committed.

Statuses: CARRIED same meaning in v3 skill prose; CHANGED carried but altered; CODE-ONLY enforced or implemented by the tool but not told to agents; MISSING in none of skill, tree or code; DROPPED-BY-DECISION an out-of-scope row or FEATURES decision drops it.

Where column: v3 skill file and heading (skill/references/ omitted), or the code/decision that holds it. v2 top-level README.md, contributing.md and resilience.md were not in scope; their one behavioural rule (report failures as issues, flag spec gaps) is carried in SKILL Core rules.

## Summary

| v2 file | CARRIED | CHANGED | CODE-ONLY | MISSING | DROPPED-BY-DECISION | total |
|---|---|---|---|---|---|---|
| SKILL | 32 | 4 | 4 | 0 | 2 | 42 |
| design_phase | 50 | 15 | 6 | 11 | 1 | 83 |
| design_suite_companion | 1 | 2 | 4 | 0 | 6 | 13 |
| orchestrator | 19 | 8 | 11 | 2 | 0 | 40 |
| dependency_analysis | 11 | 0 | 0 | 2 | 0 | 13 |
| build_briefing | 10 | 1 | 0 | 0 | 0 | 11 |
| executor | 43 | 5 | 5 | 3 | 0 | 56 |
| worker_autonomy | 9 | 1 | 0 | 0 | 0 | 10 |
| work_order_template | 7 | 5 | 13 | 5 | 0 | 30 |
| wash | 3 | 5 | 7 | 4 | 0 | 19 |
| aar | 6 | 4 | 1 | 0 | 0 | 11 |
| distributed_execution | 6 | 3 | 1 | 6 | 0 | 16 |
| drone_execution | 10 | 0 | 0 | 0 | 0 | 10 |
| parallelism | 4 | 1 | 2 | 4 | 0 | 11 |
| contracts | 8 | 2 | 6 | 3 | 1 | 20 |
| chunks | 7 | 3 | 3 | 0 | 2 | 15 |
| state | 3 | 1 | 7 | 0 | 0 | 11 |
| manifest | 0 | 2 | 6 | 2 | 0 | 10 |
| executor_impl | 0 | 0 | 1 | 0 | 1 | 2 |
| all | 229 | 62 | 77 | 42 | 13 | 423 |

## Full list

### SKILL

- V2-SKILL-1 [CARRIED] Detect the phase and load only that phase's reference. Where: SKILL Phase router.
- V2-SKILL-2 [CARRIED] Ambiguous phase: ask one question (suite? dag.json? scratch?). Where: SKILL Phase router.
- V2-SKILL-3 [CARRIED] Phase 0 must run in type 1 because it needs type 0. Where: SKILL Harness placement.
- V2-SKILL-4 [CARRIED] DAG assembly in a fresh type 2 or dedicated session; do not carry its context forward. Where: SKILL Harness placement; orchestrator Plan assembly.
- V2-SKILL-5 [CARRIED] Phase 1.5 skippable only for planning or review; never before dispatch. Where: SKILL Pipeline.
- V2-SKILL-6 [CARRIED] Brief type 0 on the gameplan before execution. Where: workers Build briefing.
- V2-SKILL-7 [CHANGED] Suite is mandatory, always six documents, no lightweight path, refuse to proceed without it. Where: design-phase Suite contents: still mandatory and full, but companions replaced by the tree plus lint (FEATURES Decision 1, F-vocab-17, F-docs-04).
- V2-SKILL-8 [CARRIED] Never load the full DAG into a worker; use CLI queries or a work order. Where: SKILL Core rules.
- V2-SKILL-9 [CARRIED] Frozen contracts are immutable; change only via broken, fix, refreeze. Where: SKILL Core rules.
- V2-SKILL-10 [CARRIED] Fixtures before freezing: at least one happy path and one error case. Where: orchestrator Executable fixtures.
- V2-SKILL-11 [CARRIED] Chunk verification gates output exposure to consumers. Where: executor Phase 2 loop step 7 (expose-outputs).
- V2-SKILL-12 [CARRIED] Blast radius is chunk-bounded; only boundary contract failure propagates. Where: decomposition Recursive chunks; executor step 7.
- V2-SKILL-13 [CARRIED] Let black boxes be black; intervention needs type 0 permission; prefer talk, reset, retry elsewhere. Where: SKILL Core rules; workers Autonomy ladder; executor Intervention.
- V2-SKILL-14 [CHANGED] Granularity follows cut structure; a split is justified only if both halves keep the metric above threshold and the boundary costs less than the smaller half. Where: decomposition Granularity: every nontrivial unit gets a contract, metric is a warning only (FEATURES Decision 53, F-dag-12).
- V2-SKILL-15 [DROPPED-BY-DECISION] Relax the split threshold as the replay cache matures. Where: superseded by FEATURES Decision 53 (decompose by default, metric is a warning).
- V2-SKILL-16 [CARRIED] Tests are part of implementation, never a separate task; fixtures and unit tests are distinct and both needed. Where: verification intro; decomposition Primitive tasks 4.
- V2-SKILL-17 [CARRIED] Test authorship is a dispatch decision; adversarial author works from the contract alone. Where: verification Adversarial verification.
- V2-SKILL-18 [CARRIED] Replay never bypasses chunk verification or integration. Where: executor Phase 2 loop step 2.
- V2-SKILL-19 [CARRIED] Declare semantic conventions explicitly. Where: design-phase Decisions; orchestrator Plan assembly 2.
- V2-SKILL-20 [CHANGED] Every phase ends with a wash that runs clean (design, assembly, executor on; worker off); sort items into slots A/B/C; address findings before the gate. Where: skill names only the design and blueprint washes, as commands; slot discipline, executor gates and defaults live only in code (c-wash allowed, wash-prompt).
- V2-SKILL-21 [CARRIED] Wash is highest-leverage just before freezing. Where: orchestrator Plan assembly 8.
- V2-SKILL-22 [CARRIED] Save fulfilled contracts to disk after the build for replay. Where: SKILL Core rules (archive-save).
- V2-SKILL-23 [CARRIED] Every message re-bills the context; assembly belongs in a disposable context. Where: SKILL Core rules (batch); orchestrator Plan assembly.
- V2-SKILL-24 [CARRIED] Before dispatch, check the archive; on an exact hit run the old implementation against current fixtures and skip the worker if they pass. Where: executor Phase 2 loop step 2.
- V2-SKILL-25 [CODE-ONLY] Hierarchical lookup: composite hash first, then child hashes for a partial warm start. Where: archive verdict partial_warm_start (F-archive-02); not explained to agents.
- V2-SKILL-26 [CARRIED] Near miss: dispatch with the previous implementation as a warm start; worker patches. Where: executor Phase 2 loop step 2.
- V2-SKILL-27 [DROPPED-BY-DECISION] Fulfilled contracts language-portable via a universal IR. Where: F-out-28.
- V2-SKILL-28 [CARRIED] Work order holds task, acceptance, provides/requires contracts, chunk context, mode and nothing else. Where: executor step 3; c-workorder.
- V2-SKILL-29 [CARRIED] Workers report done or stuck. Where: workers Roles; executor step 5.
- V2-SKILL-30 [CARRIED] With only type 1, use a separate conversation per large task. Where: SKILL Harness placement.
- V2-SKILL-31 [CARRIED] Load only the reference needed for the phase. Where: SKILL Phase router.
- V2-SKILL-32 [CARRIED] Run tools, never load their source into context. Where: SKILL Core rules.
- V2-SKILL-33 [CARRIED] Use multiedit for edits across more than one or two files. Where: tools Multiedit.
- V2-SKILL-34 [CODE-ONLY] Operating modes spec-only, validated, enforced and what each enforces. Where: manifest enforcement.mode, init --mode; never explained in skill.
- V2-SKILL-35 [CARRIED] Explain taskdagger to type 0 in plain words. Where: SKILL For users.
- V2-SKILL-36 [CARRIED] New users go to the design phase; do not skip it. Where: SKILL For users.
- V2-SKILL-37 [CARRIED] "I have a spec" is one part of the suite: verify it and write the rest. Where: SKILL For users.
- V2-SKILL-38 [CHANGED] "I have a dag.json": verify, then go to execution. Where: SKILL For users: to-sexpr, validate, freeze first (dc-reneg-review).
- V2-SKILL-39 [CODE-ONLY] Stubs: runnable stand-ins generated from signature plus fixtures so builders test against deps. Where: stub command, c-stubs; skill mentions only the command.
- V2-SKILL-40 [CODE-ONLY] Readiness predicates parallel, sequential, hybrid. Where: readiness.hy; skill says only that readiness is contract-gated.
- V2-SKILL-41 [CARRIED] Chunks nest; a sub-executor's type 0 is the parent executor. Where: decomposition Recursive chunks; workers Roles.
- V2-SKILL-42 [CARRIED] Conventions are carried in the plan and injected into every applicable work order. Where: executor step 3; c-workorder sec-conventions.

### design_phase

- V2-design_phase-1 [CARRIED] Record negative space: rejected alternatives and the journey, so ideas are not re-derived. Where: design-phase Mission (why-nots), Decisions (decision forms with rejected options).
- V2-design_phase-2 [CARRIED] Design phase is mandatory; skipping guarantees failure. Where: design-phase intro.
- V2-design_phase-3 [CARRIED] Design needs type 1; output on disk is portable. Where: SKILL Harness placement.
- V2-design_phase-4 [CHANGED] Six documents; Phase 1 reads mission and spec; scenarios, walkthrough, companions never introduce mechanism. Where: design-phase Suite contents (companions dropped, Decision 1).
- V2-design_phase-5 [MISSING] Suite size is a different axis from operating modes; no mode shrinks the suite. Where: not stated.
- V2-design_phase-6 [CARRIED] Accept any level of detail; refine vague input, never refuse. Where: design-phase Elicitation.
- V2-design_phase-7 [CARRIED] Ask which sources are allowed; mixed answers are valid. Where: design-phase Elicitation (sourcing conversation).
- V2-design_phase-8 [CARRIED] Calibrate jargon to type 0; informed consent, not its appearance. Where: design-phase Elicitation.
- V2-design_phase-9 [CARRIED] Search prior art as components appear, not in a batch at the end. Where: design-phase Elicitation.
- V2-design_phase-10 [CHANGED] design.sources is the fallback when type 0 is unavailable or indifferent; interpret it in context. Where: design-phase: "record the answer as a project setting"; fallback semantics only in manifest code (F-manifest-04).
- V2-design_phase-11 [CARRIED] Exhaust decisions: surface overlooked ones, give options, trade-offs, recommendation; type 0 decides; skip nothing minor. Where: design-phase Decisions.
- V2-design_phase-12 [CARRIED] Decision category list. Where: design-phase Decisions.
- V2-design_phase-13 [CARRIED] A public repo with clear interfaces is effectively a contract. Where: design-phase Elicitation.
- V2-design_phase-14 [CARRIED] Stack choices are assumptions until checked against the installed library; record library and version. Where: design-phase Decisions.
- V2-design_phase-15 [CARRIED] Semantic conventions list; when in doubt, declare. Where: design-phase Decisions.
- V2-design_phase-16 [CARRIED] Every contract has interface, hierarchy, ordering, references by end of design. Where: design-phase Decisions; decomposition.
- V2-design_phase-17 [CHANGED] Work token-efficiently: summary, confirm, execute; ask before large outputs; regenerate when edits cascade. Where: design-phase Decisions keeps summary/confirm/batch; large-output ask and regenerate rule missing.
- V2-design_phase-18 [MISSING] Write the suite in order, each document constrained by the ones before. Where: only "write the mission first" in Validating a suite.
- V2-design_phase-19 [CHANGED] Mission contents: what, problem, capabilities, why this architecture, competitive and cooperative position, invariants. Where: design-phase Mission: intent brief, whys, why-nots, position, invariants.
- V2-design_phase-20 [CARRIED] Mission excludes implementation, mechanism, examples. Where: design-phase Mission.
- V2-design_phase-21 [CHANGED] Scope capability claims honestly; label aspirational items. Where: design-phase Mission: "state facts, not aspirations"; labelling aspirations dropped.
- V2-design_phase-22 [CHANGED] If mission and spec conflict, question the mission first (it may overclaim), then fix the spec. Where: design-phase Mission: higher part wins, never edit mission to match code; the "suspect the mission" step is gone.
- V2-design_phase-23 [MISSING] Write the mission as direct, confident prose. Where: not stated.
- V2-design_phase-24 [CODE-ONLY] Spec must carry: key terms first, normative deps, prior art, architecture, per-component mechanism, operations, protocols, schemas, config defaults, versions, conventions, IS/IS NOT, phases, open questions. Where: lint F-lint-22; not listed for the author.
- V2-design_phase-25 [CODE-ONLY] Open questions must be in the honest form; "no open questions" is not acceptable. Where: lint (non-empty open questions); exit gate item.
- V2-design_phase-26 [CARRIED] Spec is self-contained for a cold reader. Where: design-phase Mission (standalone reconstructability).
- V2-design_phase-27 [CARRIED] Every decision names options, the choice, rejected options and why. Where: design-phase Decisions.
- V2-design_phase-28 [CHANGED] No stale text: grep after every architectural change. Where: replaced by render-docs --check and lint (F-gloss-04).
- V2-design_phase-29 [MISSING] Mechanisms precise enough that two independent implementers build compatible systems. Where: not stated.
- V2-design_phase-30 [CODE-ONLY] Terms defined before use and used consistently. Where: lint_terms.
- V2-design_phase-31 [CODE-ONLY] Scenarios cover common, failure, novel, performance, self-modification, unanticipated cases with step traces. Where: lint F-lint-19; scaffold stubs one per kind.
- V2-design_phase-32 [CARRIED] Scenarios introduce no mechanism and use the current model. Where: design-phase Suite contents ("check it and add nothing").
- V2-design_phase-33 [MISSING] Scenarios are concrete narratives; each shows something alternatives cannot handle. Where: not stated.
- V2-design_phase-34 [CHANGED] Walkthrough is a full-depth plain-language parallel blueprint with reasoning and decision provenance. Where: design-phase: "one end-to-end pass", depth requirement and provenance gone.
- V2-design_phase-35 [MISSING] If the walkthrough cannot explain something clearly, flag the spec instead of smoothing it over. Where: not stated.
- V2-design_phase-36 [MISSING] Walkthrough defines jargon inline, uses analogies, targets a programmer outside the domain. Where: not stated.
- V2-design_phase-37 [DROPPED-BY-DECISION] Write one structural companion per prose document. Where: Decision 1, F-out-22, F-lint-20.
- V2-design_phase-38 [CHANGED] A claim the companion cannot represent is a source defect; fix the source. Where: design-phase Validating a suite 4: each lint diagnostic is a finding.
- V2-design_phase-39 [CHANGED] Package as aimpack, .aimpack.txt, same version in every filename, minor/major bump rule. Where: design-phase Suite contents names one aimpack file; naming and versioning rules gone.
- V2-design_phase-40 [MISSING] Suite versioning is scoped to the project, not taskdagger's own packaging. Where: not stated.
- V2-design_phase-41 [CARRIED] The project is the first contract, with all four structures. Where: decomposition Recursive decomposition.
- V2-design_phase-42 [CARRIED] Per contract: prior art? simple enough? otherwise decompose. Where: decomposition Recursive decomposition.
- V2-design_phase-43 [CHANGED] Sub-decomposition writes an abbreviated suite; scenarios and walkthrough only when internally complex. Where: decomposition: sub-spec and child contracts only.
- V2-design_phase-44 [CARRIED] Terminal when axiomatic (single responsibility, bounded scope) or approved prior art. Where: decomposition.
- V2-design_phase-45 [CARRIED] Depth limit 3 is diagnostic; flag for review; operator may halt anytime. Where: decomposition.
- V2-design_phase-46 [CARRIED] Each level emits sub-spec, sub-contracts, axiom and prior-art inventories. Where: decomposition.
- V2-design_phase-47 [CODE-ONLY] Inventories map into the DAG: sub-contracts to tasks, axioms to leaves, prior art to integration tasks. Where: plan derivation in code.
- V2-design_phase-48 [CARRIED] Parent must be covered by the union of child interfaces. Where: decomposition.
- V2-design_phase-49 [CHANGED] Inline vs delegated decomposition, recorded in the manifest. Where: decomposition: recorded as a decision form.
- V2-design_phase-50 [CARRIED] Shape parts for reuse only where it costs nothing. Where: decomposition.
- V2-design_phase-51 [CARRIED] AI acts as a competent colleague exercising judgment, not a procedure. Where: decomposition.
- V2-design_phase-52 [CARRIED] When type 0 is unavailable, make the call a competent colleague would. Where: decomposition.
- V2-design_phase-53 [CODE-ONLY] After any change check every other document for staleness; spec rules mechanism, mission rules intent. Where: conflict order carried; staleness checks are lint and render-docs --check.
- V2-design_phase-54 [MISSING] Stale sweep needs multiple passes, and every fix round includes one. Where: lint has no --stale option (F-lint-21 promised it).
- V2-design_phase-55 [CARRIED] Mechanical checks run before the wash, never inside it. Where: design-phase Exit gate order; brownfield Defect kinds.
- V2-design_phase-56 [CARRIED] Fix everything the checker finds, then wash. Where: design-phase Exit gate.
- V2-design_phase-57 [CARRIED] Multi-model QA strictly optional; ordinary importance is not the bar. Where: design-phase Decisions.
- V2-design_phase-58 [CHANGED] QA uses two reviewers (internal consistency, physical feasibility) until findings converge. Where: design-phase: "a second model reviews".
- V2-design_phase-59 [MISSING] External review is cheaper and sees more than self-review in a long context. Where: not stated.
- V2-design_phase-60 [CARRIED] At the exit gate do not take your own word or hand the job to type 0; wash first. Where: design-phase Exit gate.
- V2-design_phase-61 [CARRIED] Bring type 0 specific decisions; ask the open question once; continue until confirmed. Where: design-phase Exit gate.
- V2-design_phase-62 [CARRIED] Where the design wash is on, it runs clean before Phase 1. Where: design-phase Exit gate.
- V2-design_phase-63 [CARRIED] The suite lives on disk, not in conversation. Where: design-phase Suite contents.
- V2-design_phase-64 [CHANGED] Split the spec across files when large; move superseded versions to design/archive before overwriting. Where: contracts split under design/contracts; archive rule missing.
- V2-design_phase-65 [CARRIED] Validating an existing suite: read fully, find missing parts, mission first, look for gaps, write the rest. Where: design-phase Validating a suite.
- V2-design_phase-66 [CARRIED] Never proceed to assembly on a flawed suite. Where: design-phase intro.
- V2-design_phase-67 [CARRIED] Brownfield: the delta is the most valuable output. Where: brownfield intro.
- V2-design_phase-68 [CARRIED] Extract observed contracts only at confirmed boundaries; row variable bounds extraction. Where: brownfield 2-3.
- V2-design_phase-69 [CARRIED] Extraction must capture ordering, not a bag of operations. Where: brownfield 3.
- V2-design_phase-70 [CARRIED] The brownfield DAG is for new work, not reconstruction. Where: brownfield Extraction protocol.
- V2-design_phase-71 [CARRIED] Survey only enough to see boundaries. Where: brownfield 1 (file index hint dropped).
- V2-design_phase-72 [CARRIED] Propose boundaries with both sides, what crosses, why; type 0 confirms. Where: brownfield 2.
- V2-design_phase-73 [CARRIED] Observed contracts carry interface, hierarchy, ordering, references. Where: brownfield 3.
- V2-design_phase-74 [CARRIED] Provenance is mandatory on observed contracts. Where: brownfield 4.
- V2-design_phase-75 [CARRIED] Validate completeness; a contract contradicting code is wrong. Where: brownfield 5.
- V2-design_phase-76 [CARRIED] Code contradicting type 0's expectation is a documented finding. Where: brownfield Delta output.
- V2-design_phase-77 [CARRIED] Observed contracts enter the spec as prior art and are terminal in decomposition. Where: brownfield.
- V2-design_phase-78 [CARRIED] Extraction completion criteria. Where: brownfield 6.
- V2-design_phase-79 [CARRIED] Observed contracts promote later via promote-contract. Where: brownfield.
- V2-design_phase-80 [CARRIED] Rule 1, zero semantic loss. Where: design-phase Mission.
- V2-design_phase-81 [CARRIED] Rule 2, standalone reconstructability from mission plus spec. Where: design-phase Mission.
- V2-design_phase-82 [CHANGED] Completion: six documents versioned and packaged, checks clean, QA converged, decomposition done, prior art with versions, wash clean, type 0 confirms. Where: design-phase Exit gate: no packaging or prior-art-version item; adds cite-verify.
- V2-design_phase-83 [MISSING] Transition signal "The design suite is complete. Ready to move to DAG assembly?". Where: not stated.

### design_suite_companion

- V2-design_suite_companion-1 [DROPPED-BY-DECISION] One companion per prose document, written after it, revalidated on change. Where: Decision 1, F-out-22, F-lint-20.
- V2-design_suite_companion-2 [CODE-ONLY] No unsafe references and no orphaned definitions. Where: lint over the tree (F-lint-20).
- V2-design_suite_companion-3 [CODE-ONLY] Order matters; forward references marked; no cycles. Where: lint over the tree.
- V2-design_suite_companion-4 [CHANGED] If a claim cannot be represented, fix the source, never formalise around it. Where: design-phase Validating a suite 4.
- V2-design_suite_companion-5 [DROPPED-BY-DECISION] Node model :cat :term :gloss :tags. Where: Decision 1; tree forms replace nodes.
- V2-design_suite_companion-6 [DROPPED-BY-DECISION] Node ids match section numbers. Where: Decision 52.
- V2-design_suite_companion-7 [DROPPED-BY-DECISION] One root only; several roots is a finding about the document. Where: Decision 1.
- V2-design_suite_companion-8 [DROPPED-BY-DECISION] Each dependency edge stated once in an adjacency matrix. Where: Decision 1.
- V2-design_suite_companion-9 [DROPPED-BY-DECISION] Glosses follow the fixed verb grammar; an ungrammatical claim is a signal. Where: Decision 1 (gloss.hy is a different controlled-English renderer).
- V2-design_suite_companion-10 [CODE-ONLY] Compute the integrity report, never estimate it. Where: lint.
- V2-design_suite_companion-11 [CODE-ONLY] Walkthrough nodes carry corresponds-to and validates; spec nodes without one are countable gaps. Where: lint F-lint-19.
- V2-design_suite_companion-12 [CHANGED] Companions are non-normative. Where: folded into the normative tree (Decision 1).
- V2-design_suite_companion-13 [CARRIED] Integrity checks run before the wash. Where: design-phase Exit gate order.

### orchestrator

- V2-orchestrator-1 [CARRIED] Do not assemble without a validated, consistent mission and spec. Where: orchestrator Init routing.
- V2-orchestrator-2 [CHANGED] Only mission and spec are normative; consult others for ambiguity; a gap is a finding to raise, not to fill from a companion. Where: orchestrator routes on lint; the "raise, do not fill" rule is gone.
- V2-orchestrator-3 [CARRIED] Run assembly in a fresh type 2; do not carry the context on. Where: orchestrator Plan assembly.
- V2-orchestrator-4 [CARRIED] Init routing: suite, legacy DAG (ask to migrate), or nothing. Where: orchestrator Init routing.
- V2-orchestrator-5 [CODE-ONLY] Migration mode: provisional contract per edge, auto fixtures, chunk per queue, freeze clear matches, report. Where: migrate command (F-bridge-06).
- V2-orchestrator-6 [CARRIED] Clarification: 2 or 3 questions per round, at most 3 rounds, then record assumptions. Where: orchestrator Clarification rounds.
- V2-orchestrator-7 [CARRIED] Clarification topics: team boundaries, fixed interfaces, external APIs, renegotiation tolerance. Where: orchestrator Clarification rounds.
- V2-orchestrator-8 [CODE-ONLY] Normalise into epic and 3 to 8 queues. Where: lint size bands (F-lint-26), warnings.
- V2-orchestrator-9 [CARRIED] Conventions recorded with explicit applies_to; derive candidates and ask, never guess. Where: orchestrator Plan assembly 2; Clarification rounds.
- V2-orchestrator-10 [CODE-ONLY] Check conventions against the contracts they touch before freezing. Where: F-contracts-17 freeze check.
- V2-orchestrator-11 [CODE-ONLY] Decompose queue to subsystems to components to tasks within size bands. Where: lint size bands.
- V2-orchestrator-12 [CODE-ONLY] Task id format (queue).(subsystem).(component), unique and immutable. Where: lint F-lint-26.
- V2-orchestrator-13 [CARRIED] Primitive task criteria. Where: decomposition Primitive tasks.
- V2-orchestrator-14 [CHANGED] Each task lists inputs, outputs, artifacts, dependencies, acceptance criteria, effort, provides/requires. Where: task form holds :test-path and :artifacts; the rest is derived from the tree.
- V2-orchestrator-15 [CARRIED] Token estimate table, adjusted for verbosity. Where: decomposition Primitive tasks.
- V2-orchestrator-16 [CARRIED] Every implementation task includes its unit tests. Where: decomposition 4; SKILL Core rules.
- V2-orchestrator-17 [CHANGED] Prefer tests with one provably correct outcome that need every aspect right at once. Where: stated for fixtures and integration; absent from work-order test guidance.
- V2-orchestrator-18 [MISSING] Unit tests cover what contracts miss: state transitions, internal side effects, semantic alignment (polarity). Where: work order Testing Requirements gives only path and scope.
- V2-orchestrator-19 [MISSING] Fixtures belong in the suite but the suite must go beyond them. Where: not stated.
- V2-orchestrator-20 [CARRIED] Allocate an explicit test path per task; path collisions are a static decomposition error. Where: decomposition 5; plan refuses collisions.
- V2-orchestrator-21 [CHANGED] Tests assert only over own artifacts; a repo-wide invariant is asserted as a superset or boundary. Where: work order says never assert over shared directories; superset exception gone.
- V2-orchestrator-22 [CHANGED] One contract per edge, id contract:(A)->(B). Where: contracts per unit; edges derived from ordering and bindings.
- V2-orchestrator-23 [CARRIED] Specify signature, invariants, side effects per contract. Where: orchestrator Plan assembly 1.
- V2-orchestrator-24 [CARRIED] Fixtures per contract: happy path and error case. Where: orchestrator Executable fixtures.
- V2-orchestrator-25 [CODE-ONLY] All new contracts provisional; cross-contract consistency check. Where: freeze-check.
- V2-orchestrator-26 [CHANGED] Freeze when fully specified, consistent, fixtured and reviewed by both parties. Where: orchestrator Freezing: review form by a non-author (C280).
- V2-orchestrator-27 [CARRIED] Non-stdlib symbols record library and version; unverifiable ones go provisional and the first consumer reports stuck, never shims. Where: design-phase Decisions; workers Dispatch rules.
- V2-orchestrator-28 [CODE-ONLY] Classify contracts internal or boundary. Where: plan derivation.
- V2-orchestrator-29 [CARRIED] The scaffold contract owns the enumerated runtime dependency closure. Where: decomposition Dependency analysis.
- V2-orchestrator-30 [CHANGED] Default one chunk per queue; split over 5 subsystems after asking. Where: chunks are module contracts; suggest-chunks, type 0 confirms.
- V2-orchestrator-31 [CODE-ONLY] Every task in exactly one chunk. Where: plan check.
- V2-orchestrator-32 [CARRIED] Quality metric target 0.5; on low values offer options, never rechunk alone. Where: orchestrator Plan assembly 6.
- V2-orchestrator-33 [CARRIED] Boundary contracts must be frozen before build; blocking depends on mode. Where: orchestrator Plan assembly 4; readiness code.
- V2-orchestrator-34 [CARRIED] Every tier has a task that composes its outputs. Where: orchestrator Plan assembly; plan refuses.
- V2-orchestrator-35 [CARRIED] A UI tier needs a render-and-look task. Where: orchestrator Plan assembly.
- V2-orchestrator-36 [CODE-ONLY] Validation table: graph integrity, artifact flow, coverage, missing work, collisions, effort, contract completeness. Where: plan, lint.
- V2-orchestrator-37 [CODE-ONLY] Operating mode table; enforced emits stubs and chunk verification specs. Where: manifest, stub command.
- V2-orchestrator-38 [CHANGED] Output a validation report then the DAG JSON. Where: plan command output; hand back result plus proving output.
- V2-orchestrator-39 [CODE-ONLY] Field alias normalisation; conflicting spellings exit unless the env override is set. Where: F-bridge-03.
- V2-orchestrator-40 [CARRIED] Wash over graph, contracts, cuts and conventions before any boundary freeze. Where: orchestrator Plan assembly 8.

### dependency_analysis

- V2-dependency_analysis-1 [CARRIED] Run before the first execution of a new DAG. Where: decomposition Dependency analysis.
- V2-dependency_analysis-2 [CARRIED] Find candidate libraries per task. Where: decomposition Dependency analysis 1.
- V2-dependency_analysis-3 [CARRIED] Check whether library types can serve as contracts. Where: decomposition 2.
- V2-dependency_analysis-4 [CARRIED] Check stub generation support. Where: decomposition 3.
- V2-dependency_analysis-5 [CARRIED] Check fixture/testing support. Where: decomposition 3.
- V2-dependency_analysis-6 [CARRIED] Record suggestions against the task. Where: decomposition 4; hints command.
- V2-dependency_analysis-7 [MISSING] Look-for table: contract-native types, stub generators, enforcement tools. Where: not stated.
- V2-dependency_analysis-8 [CARRIED] Recommendations are advisory; never change the DAG or contracts. Where: decomposition.
- V2-dependency_analysis-9 [CARRIED] Runtime closure per pool with a named owning task. Where: decomposition.
- V2-dependency_analysis-10 [CARRIED] Do not dictate tooling. Where: decomposition.
- V2-dependency_analysis-11 [CARRIED] The executor checks the closure before dispatch. Where: executor Smoke check.
- V2-dependency_analysis-12 [MISSING] The DAG stays environment-agnostic; libraries are late-bound. Where: not stated.
- V2-dependency_analysis-13 [CARRIED] Mechanical chunk proposals are advisory and need confirmation. Where: decomposition Granularity (suggest-chunks).

### build_briefing

- V2-build_briefing-1 [CARRIED] Brief before first dispatch and on every resume. Where: workers Build briefing.
- V2-build_briefing-2 [CARRIED] Type 0 never learns the build shape by watching. Where: workers Build briefing.
- V2-build_briefing-3 [CARRIED] Present worker count and waves. Where: workers Build briefing.
- V2-build_briefing-4 [CARRIED] Flag cost plainly when high. Where: workers Build briefing.
- V2-build_briefing-5 [CARRIED] Call out noteworthy jobs by category, including skippable ones. Where: workers Build briefing.
- V2-build_briefing-6 [CARRIED] No human time estimates. Where: workers Build briefing.
- V2-build_briefing-7 [CARRIED] Collect pause points. Where: workers Build briefing.
- V2-build_briefing-8 [CARRIED] Collect constraints: approval gates, budgets, ordering. Where: workers Build briefing.
- V2-build_briefing-9 [CARRIED] Ask about external environments; load the distributed guidance first. Where: workers Build briefing.
- V2-build_briefing-10 [CHANGED] Fold a comm channel into the plan, assume type 0 wants one, ask for the endpoints. Where: workers: "a channel to remote workers" only.
- V2-build_briefing-11 [CARRIED] Then dispatch. Where: workers Build briefing.

### executor

- V2-executor-1 [CARRIED] The executor coordinates; it neither plans nor builds. Where: executor intro.
- V2-executor-2 [CARRIED] Prerequisites: validated DAG, initialised state, manifest, CLI, work-order directory. Where: executor Phase 2 loop (init).
- V2-executor-3 [CARRIED] Smoke check per pool before the first wave. Where: executor Smoke check.
- V2-executor-4 [CARRIED] Watch for the silent skip: zero tests, exit zero. Where: executor Smoke check.
- V2-executor-5 [CARRIED] Never load the full DAG into worker context. Where: executor Discipline.
- V2-executor-6 [CARRIED] Never do a worker's job; load the autonomy doctrine when tempted. Where: executor Intervention.
- V2-executor-7 [CARRIED] Read the sanctioned-intervention rule before using it. Where: executor Intervention.
- V2-executor-8 [CARRIED] Brief before first dispatch and resume; load distributed guidance if external. Where: executor Phase 2 loop; workers.
- V2-executor-9 [CARRIED] Nested chunk runs under a sub-executor; parent is its type 0. Where: decomposition Recursive chunks.
- V2-executor-10 [CARRIED] Parent verifies only its own boundary; nested contracts verify once at their level. Where: decomposition Recursive chunks.
- V2-executor-11 [CARRIED] Parent cannot enter verifying until every child is verified. Where: decomposition Recursive chunks.
- V2-executor-12 [CHANGED] Phase 1 contract verification before build: boundaries frozen, fixtures pass, consistency, stubs; halt on provisional boundary. Where: moved to orchestrator Freezing; executor has no pre-build verification step; readiness code gates it.
- V2-executor-13 [CARRIED] Loop: query ready tasks and chunk status. Where: executor Phase 2 loop 1.
- V2-executor-14 [CARRIED] Replay hit: run fixtures, skip worker, still verify. Where: executor step 2.
- V2-executor-15 [CODE-ONLY] Replay from a project with different or absent conventions is a warm start. Where: archive verdict hit_convention_mismatch; skill silent.
- V2-executor-16 [CARRIED] Generate the work order and dispatch to a type 2. Where: executor step 3-4.
- V2-executor-17 [CARRIED] Collect done/stuck and update state. Where: executor step 5-6.
- V2-executor-18 [CARRIED] Members complete: verify chunk; pass exposes outputs; fail assesses blast radius. Where: executor step 7.
- V2-executor-19 [CODE-ONLY] Detect drift and apply notify/halt/continue. Where: state policy (drift-policy); skill only says break-contract.
- V2-executor-20 [CARRIED] Phase 3: integration against real implementations. Where: executor Phase 3 integration 1.
- V2-executor-21 [CARRIED] Cross-chunk interaction tests on realistic paths. Where: executor Phase 3 2.
- V2-executor-22 [CARRIED] Cross-chunk semantic alignment tests. Where: executor Phase 3 3.
- V2-executor-23 [CARRIED] Write an AAR after integration. Where: executor Phase 3 6.
- V2-executor-24 [CARRIED] Reality is the final reviewer; one provably correct outcome. Where: executor Phase 3.
- V2-executor-25 [CARRIED] A tier without a composing task is reported "unverified". Where: executor Phase 3.
- V2-executor-26 [CARRIED] State which pools were exercised; never call an untouched pool verified. Where: executor Phase 3 4.
- V2-executor-27 [CARRIED] UI needs a screenshot looked at once before it can be called verified. Where: executor Phase 3 5.
- V2-executor-28 [CHANGED] Dispatch via task, task-contracts, task-stubs, hash, archive check, then generate. Where: one work-order command does all of it.
- V2-executor-29 [CARRIED] Adversarial verification is an available dispatch pattern. Where: verification Adversarial verification.
- V2-executor-30 [CARRIED] No-peeking is the whole point. Where: verification.
- V2-executor-31 [CARRIED] Apply it to inert-able mechanisms, security/ordering, subtle contracts. Where: verification.
- V2-executor-32 [CARRIED] Cheap substitute: ask what would break each test. Where: verification.
- V2-executor-33 [CARRIED] An independent verifier's failing probe is a claim to check. Where: verification Probes.
- V2-executor-34 [CARRIED] A brief naming files says how to read them. Where: executor Discipline.
- V2-executor-35 [CARRIED] Bind start to dispatch, or reconcile before each wave. Where: executor Discipline.
- V2-executor-36 [CARRIED] The executor's own scheduling logic is build-critical; check it. Where: executor Discipline; verification Probes.
- V2-executor-37 [CARRIED] Harness status is not task status; test before redispatch; resume from transcript. Where: verification Harness failures.
- V2-executor-38 [CARRIED] Quarantine a dead worker's partial artifacts. Where: verification Harness failures.
- V2-executor-39 [CARRIED] A probe is not privileged. Where: verification Probes.
- V2-executor-40 [CARRIED] Checkpoint commits state they are not completion reports, list in-flight tasks and artifact status. Where: executor Discipline.
- V2-executor-41 [CARRIED] Unreported worker: redispatch; or verify and record as executor-verified. Where: executor Discipline.
- V2-executor-42 [CARRIED] Never mark complete what was not reported. Where: verification Harness failures.
- V2-executor-43 [CARRIED] After compaction re-read state from disk. Where: executor After compaction.
- V2-executor-44 [CHANGED] Task failure: ask the worker, check retry budget, redispatch maybe elsewhere, re-dispatch partial with context, on exhaustion fail, check downstream, assess contract. Where: ladder and break-contract carried; retry budget and partial handling not in skill (code has max-retries, force-retry).
- V2-executor-45 [CHANGED] Chunk failure: internal composition reworks inside; boundary conformance may break the contract. Where: chunk-fail and restart-chunk; the diagnosis split is gone.
- V2-executor-46 [CODE-ONLY] Drift policy table. Where: manifest enforcement.drift-policy.
- V2-executor-47 [CODE-ONLY] Chunk gate contract/stub/verified; completion report records the gate and the limit on claims. Where: readiness code (F-dag-07); skill silent.
- V2-executor-48 [MISSING] Wash before chunk verification, before integration, before escalation; a wash that will not converge may be escalated as is. Where: skill tells agents none of this; code only permits these boundaries.
- V2-executor-49 [CODE-ONLY] Workers wash only when enabled; never wash a worker's work on its behalf. Where: work order Wash section toggled by manifest; prohibition not stated.
- V2-executor-50 [CHANGED] One live-state location per project; directory-as-state recommended. Where: state.json is the live record (dir-as-state out, F-out-01).
- V2-executor-51 [CARRIED] README is not a status document. Where: handoff Session handoff.
- V2-executor-52 [CARRIED] A handoff declares its date, state and assumptions. Where: handoff Session handoff.
- V2-executor-53 [CARRIED] Mark a finished handoff retired. Where: handoff.
- V2-executor-54 [CARRIED] A superseding document names what it overrides. Where: handoff.
- V2-executor-55 [MISSING] Artifacts must be reachable: link AARs and wash records from the live-state document. Where: not stated.
- V2-executor-56 [MISSING] Cross-session references record session id and transcript location. Where: not stated.

### worker_autonomy

- V2-worker_autonomy-1 [CARRIED] Never step into a worker's job: isolation, record-keeping and token harms. Where: executor Intervention; workers Autonomy ladder.
- V2-worker_autonomy-2 [CARRIED] Intervention needs type 0 permission first. Where: workers Autonomy ladder.
- V2-worker_autonomy-3 [CARRIED] Ladder: talk, reset, different model, different environment. Where: workers Autonomy ladder.
- V2-worker_autonomy-4 [CHANGED] Environment examples; ask type 0 which others exist. Where: examples and the ask dropped.
- V2-worker_autonomy-5 [CARRIED] Sanctioned edit needs all four conditions. Where: executor Intervention.
- V2-worker_autonomy-6 [CARRIED] Condition 3 is load-bearing. Where: executor Intervention.
- V2-worker_autonomy-7 [CARRIED] Record the edit; artifact is partly executor-authored and not a clean cache entry. Where: executor Intervention (note).
- V2-worker_autonomy-8 [CARRIED] Ask the worker what went wrong before redispatch. Where: workers Autonomy ladder 1.
- V2-worker_autonomy-9 [CARRIED] An unexplained failure means suspect the contract. Where: workers Autonomy ladder.
- V2-worker_autonomy-10 [CARRIED] Fix the contract by renegotiation, redispatch, file a failure AAR. Where: workers Autonomy ladder.

### work_order_template

- V2-work_order_template-1 [CARRIED] A work order is self-contained: nothing of the DAG or system state. Where: executor step 3; workers Dispatch rules.
- V2-work_order_template-2 [CARRIED] Workers receive only their work order. Where: workers Dispatch rules.
- V2-work_order_template-3 [CODE-ONLY] Contract Hash section with the replay instruction. Where: c-workorder.
- V2-work_order_template-4 [CODE-ONLY] Fixed sections: task, acceptance, mode, provides, requires with status and path. Where: c-workorder.
- V2-work_order_template-5 [CODE-ONLY] Conventions section from applies_to, with an explicit "none apply" sentence. Where: c-workorder sec-conventions.
- V2-work_order_template-6 [CHANGED] Convention vs contract: contract governs, the disagreement is a defect, report stuck rather than resolve it. Where: work order says only "the contract governs"; the report-stuck instruction is gone.
- V2-work_order_template-7 [CODE-ONLY] Test artifact path allocated by the executor. Where: c-workorder sec-testing.
- V2-work_order_template-8 [CARRIED] Tests are part of the task; done only when they pass. Where: verification intro.
- V2-work_order_template-9 [CHANGED] Test scope: own artifacts; repo-wide invariant as superset. Where: superset exception gone.
- V2-work_order_template-10 [MISSING] Fixtures are the floor; add unit tests for state, side effects, sub-component interaction, semantic alignment. Where: work order Testing Requirements lacks it.
- V2-work_order_template-11 [MISSING] Prefer one-correct-outcome tests over tests for one specific failure. Where: work order lacks it.
- V2-work_order_template-12 [CODE-ONLY] Write Safety: atomic writes for existing files. Where: c-workorder sec-write-safety.
- V2-work_order_template-13 [MISSING] Weigh atomic writes against tool-call cost when the swap needs a separate call. Where: not stated.
- V2-work_order_template-14 [MISSING] Split very large writes into parts so interruption loses one part. Where: not stated.
- V2-work_order_template-15 [CODE-ONLY] Wash section only when enabled, omitted otherwise. Where: c-workorder wash-on?.
- V2-work_order_template-16 [CHANGED] Worker wash text: passing tests is not finished; A/B/C meanings; stay in your own patch; a hunch is a C. Where: work order says "run one worker-phase wash with the taskdagger wash commands".
- V2-work_order_template-17 [CODE-ONLY] Chunk context section. Where: c-workorder sec-chunk.
- V2-work_order_template-18 [CODE-ONLY] Warm start section with delta and patch suggestion. Where: c-workorder sec-warm (verdict and entry, no delta).
- V2-work_order_template-19 [CODE-ONLY] Generation steps; a task needing tests without a test path is malformed. Where: c-workorder, plan check.
- V2-work_order_template-20 [CHANGED] Embed the wash prompt so a worker needs no skill. Where: work order points at CLI commands a skill-less remote worker lacks.
- V2-work_order_template-21 [CARRIED] When the order names files, say how to read them. Where: executor Discipline.
- V2-work_order_template-22 [CODE-ONLY] Replay caution: different conventions means warm start. Where: archive verdict.
- V2-work_order_template-23 [MISSING] Write convention-sensitive fixtures so the hash is convention-aware. Where: not stated.
- V2-work_order_template-24 [CARRIED] Worker protocol: read, implement honouring conventions, test, report done with results or stuck. Where: workers Roles; executor step 5-6.
- V2-work_order_template-25 [CODE-ONLY] A stuck report is washed too. Where: c-wash boundary stuck-report; not told to workers.
- V2-work_order_template-26 [CARRIED] The worker need not understand DAGs or phases. Where: workers Dispatch rules.
- V2-work_order_template-27 [CHANGED] Adversarial split: implementation brief without tests, test brief without implementation; executor runs both suites and reports the intersection. Where: verification: copy without implementation paths; "run both suites" gone.
- V2-work_order_template-28 [CODE-ONLY] Drone section: provider, timeout, max rounds. Where: c-workorder sec-drone (timeout is the fixture-runner timeout).
- V2-work_order_template-29 [CODE-ONLY] Store work orders under .taskdagger/work-orders. Where: c-workorder.
- V2-work_order_template-30 [CARRIED] After verification archive contract, work order and implementation ref. Where: SKILL Core rules (archive-save).

### wash

- V2-wash-1 [CHANGED] Method: read the prompt, run it, let one generation go. Where: v3 is a multi-call record protocol (wash-start, wash-prompt, wash-collect).
- V2-wash-2 [CHANGED] The prompt suppresses convergence attractors: no formatting, structure or goal. Where: v3 prompt imposes structure (one "A:/B:/C:" line per item) with rotating phrasing.
- V2-wash-3 [MISSING] The verbatim wash prompt text. Where: absent from the v3 skill, code and design.
- V2-wash-4 [CHANGED] Number every item, name once, continue until exhausted, never seek the end. Where: code closes on a dry rule (24 items, under 2 novel in last 12); one-shot closes after one output.
- V2-wash-5 [CHANGED] After generation, sort items into A/B/C and act before the gate. Where: sorting happens inline per item.
- V2-wash-6 [CODE-ONLY] A: real findings only; if you cannot name what breaks and where, it is not an A. Where: wash-prompt slot rules.
- V2-wash-7 [CODE-ONLY] B: considered and rejected, an actual decision. Where: wash-prompt slot rules.
- V2-wash-8 [CODE-ONLY] C: could not settle; unsure goes in C, never on the floor. Where: wash-prompt tail lines.
- V2-wash-9 [MISSING] Watch for padding A: empty B and C mean the bar collapsed. Where: not stated or checked.
- V2-wash-10 [CODE-ONLY] Restating is not a new finding. Where: restatement detection (Jaccard).
- V2-wash-11 [CODE-ONLY] Per-phase defaults: design, blueprint, executor on; worker off. Where: manifest wash.*, c-wash allowed.
- V2-wash-12 [CARRIED] Address findings before the gate opens. Where: design-phase Exit gate.
- V2-wash-13 [CARRIED] Phase 0 mechanical checks run clean before the wash. Where: design-phase Exit gate.
- V2-wash-14 [MISSING] Worker sweep is narrow; anything beyond your wall is a C. Where: not stated.
- V2-wash-15 [CODE-ONLY] Artifact review vs session sweep. Where: c-wash kind (CLI wash-start has no --kind).
- V2-wash-16 [MISSING] A nested chunk washes at its own boundaries and never re-washes the parent boundary. Where: not stated.
- V2-wash-17 [CODE-ONLY] Systemic findings escalate to type 0. Where: c-wash escalate flag.
- V2-wash-18 [CARRIED] Sweep inward first, then bring type 0 specifics. Where: design-phase Exit gate.
- V2-wash-19 [CHANGED] Multi-pass machine is cold storage; one-shot is the default. Where: skill documents only the pass loop (contradicts F-wash-01 and Decision 5).

### aar

- V2-aar-1 [CARRIED] Write reports incrementally; failed and abandoned work teaches most. Where: aar intro.
- V2-aar-2 [CARRIED] Session report at session boundaries. Where: aar When.
- V2-aar-3 [CHANGED] Milestone report at chunk verified, queue complete, 25/50/75 percent. Where: aar When: percentage triggers dropped.
- V2-aar-4 [CARRIED] Failure report triggers and fields, including the convention involved. Where: aar Format.
- V2-aar-5 [CARRIED] Completion report when everything verifies and integrates. Where: aar When.
- V2-aar-6 [CARRIED] Completion coverage separates composed pools, test-only pools, visually accepted pools. Where: aar Format.
- V2-aar-7 [CHANGED] Record conventions that should have been declared and feed them to future design. Where: replaced by finding shapes and detectors.
- V2-aar-8 [CHANGED] Metrics: contract accuracy score, chunk quality retrospective, parallelism achieved, compile cost ROI, stub accuracy. Where: aar Format: "never grade with scores or pass rates"; no decision row cited.
- V2-aar-9 [CARRIED] Capture early, non-interfering, structured, context-preserving. Where: aar When.
- V2-aar-10 [CODE-ONLY] Wash records hold yields, A/B/C items and rationale per cycle. Where: c-wash store.
- V2-aar-11 [CHANGED] Mine wash records for pass counts, A:B:C ratios, restatement rates, slot C carry-over, recurring categories turned into checks. Where: finding-to-detector loop carried; ratio and C-drain only in the worked example.

### distributed_execution

- V2-distributed_execution-1 [CARRIED] Load before any worker runs outside the executor's environment. Where: handoff intro.
- V2-distributed_execution-2 [CARRIED] Settle completion signalling before dispatch. Where: handoff Distributed execution.
- V2-distributed_execution-3 [CARRIED] Settle deliverable transfer before dispatch. Where: handoff Distributed execution.
- V2-distributed_execution-4 [CHANGED] Set up a comm channel proactively; assume type 0 wants one. Where: handoff names the channel; the proactive default is gone.
- V2-distributed_execution-5 [CARRIED] Ask what environments workers will run in. Where: handoff Distributed execution.
- V2-distributed_execution-6 [MISSING] Network options; manual copy-paste always works as a fallback. Where: not stated.
- V2-distributed_execution-7 [CHANGED] Verify work orders really are self-contained (conventions, write safety, no skill references) before dispatch to a skill-less environment. Where: handoff asserts the order "is built to" stand alone; no verification step (r2-2 found it is not).
- V2-distributed_execution-8 [MISSING] Upload limits: .txt everywhere, rename .md to .md.txt, zip usually refused. Where: not stated.
- V2-distributed_execution-9 [CARRIED] Pack many files as one MIME text (aimpack). Where: handoff Distributed execution.
- V2-distributed_execution-10 [MISSING] No base64 unless content is binary. Where: not stated (only a package scan in code).
- V2-distributed_execution-11 [MISSING] Never compress. Where: not stated.
- V2-distributed_execution-12 [MISSING] With no upload, paste the container into chat. Where: not stated.
- V2-distributed_execution-13 [CHANGED] Dispatch record: timestamp, expected window, last signal. Where: stalled --minutes N; no record or window (F-state-16).
- V2-distributed_execution-14 [CARRIED] Past its window with no signal: redispatch, never adopt the output. Where: handoff Lost-worker detection.
- V2-distributed_execution-15 [MISSING] The dispatch record separates a lost worker from a never-dispatched task. Where: not stated.
- V2-distributed_execution-16 [CODE-ONLY] Remote wash: send the tool, set TASKDAGGER_WASH_DIR and TASKDAGGER_WASH_ID, return the record with the work. Where: c-wash env vars; not told to agents.

### drone_execution

- V2-drone_execution-1 [CARRIED] Roles worker, pilot, drone. Where: workers Roles.
- V2-drone_execution-2 [CARRIED] A pilot is a worker. Where: workers Roles.
- V2-drone_execution-3 [CARRIED] Foreground drone calls with an explicit client timeout. Where: workers Dispatch rules.
- V2-drone_execution-4 [CARRIED] Heredoc request bodies. Where: workers Dispatch rules.
- V2-drone_execution-5 [CARRIED] Send work order, contract, fixtures; withhold tests. Where: workers Dispatch rules.
- V2-drone_execution-6 [CARRIED] Bound the gap between tokens; retry with backoff. Where: workers Dispatch rules.
- V2-drone_execution-7 [CARRIED] The pilot owns a bounded retry and reports stuck at the bound. Where: workers Dispatch rules.
- V2-drone_execution-8 [CARRIED] Record mode drone and round trips per task. Where: workers Dispatch rules.
- V2-drone_execution-9 [CARRIED] When to use a pilot, and the subtle-judgment trade-off. Where: workers Dispatch rules.
- V2-drone_execution-10 [CARRIED] Drone execution is one form of adversarial verification. Where: verification Adversarial verification.

### parallelism

- V2-parallelism-1 [MISSING] Do not re-derive: stubs let everyone write and test in parallel; only integration waits. Where: no parallelism doc; stubs appear only as a command.
- V2-parallelism-2 [CARRIED] A writable interface can be frozen, so its consumer starts at once. Where: executor step 1 (contract-gated readiness).
- V2-parallelism-3 [CARRIED] Discovery spike first when an interface depends on findings. Where: workers Autonomy ladder (Discovery spikes).
- V2-parallelism-4 [CARRIED] Spike for golden values, or freeze with minimal fixtures and enrich internally. Where: workers Discovery spikes (golden values).
- V2-parallelism-5 [MISSING] Integration is the irreducible sequential tail. Where: not stated.
- V2-parallelism-6 [MISSING] Tasks whose side effects touch one resource cannot run together; partition or order them. Where: not stated; no code check.
- V2-parallelism-7 [CARRIED] Conventions must be declared before dispatch. Where: design-phase Decisions.
- V2-parallelism-8 [CODE-ONLY] Human gates wait on a person; type 0 places them in the briefing. Where: manifest human-gate, state S008; briefing does not mention placing them.
- V2-parallelism-9 [CODE-ONLY] Concurrency limits are config. Where: manifest chunk concurrency (rate limits absent).
- V2-parallelism-10 [CHANGED] Do not fight dense cores: merge and parallelise at the next boundary out. Where: decomposition: a dense cut means look for a narrower waist.
- V2-parallelism-11 [MISSING] Serial work is moved to its cheapest place (writing interfaces); Amdahl still applies. Where: not stated.

### contracts

- V2-contracts-1 [CHANGED] Every edge carries exactly one contract. Where: contracts per unit; edges derived.
- V2-contracts-2 [CODE-ONLY] Schema fields: type, parties, language, description, side effects (explicit none), verification strategy, blocking. Where: vocab.
- V2-contracts-3 [CARRIED] A contract must be implementable without inspecting other tasks. Where: SKILL Core rules (composability is structural).
- V2-contracts-4 [CODE-ONLY] Side effects are required for parallelism analysis. Where: vocab requires :side-effects; no analysis uses it.
- V2-contracts-5 [CARRIED] Internal contracts may stay provisional until chunk verification. Where: orchestrator Plan assembly 4.
- V2-contracts-6 [CARRIED] Boundary contracts freeze before any consumer builds. Where: orchestrator Plan assembly 4.
- V2-contracts-7 [CODE-ONLY] Maturity lifecycle table. Where: maturity.hy.
- V2-contracts-8 [CARRIED] Observed promotes by fixtures or ratification; rationale required. Where: brownfield.
- V2-contracts-9 [MISSING] For critical boundaries neither fixtures nor ratification alone suffices. Where: not stated.
- V2-contracts-10 [DROPPED-BY-DECISION] Observed contracts satisfy parallel_ready like provisional ones. Where: Decision 29 (they do not, unless opted in).
- V2-contracts-11 [CARRIED] Provenance required on observed contracts. Where: brownfield 4.
- V2-contracts-12 [CARRIED] Fixtures executable, happy plus error before freezing. Where: orchestrator Executable fixtures.
- V2-contracts-13 [CARRIED] Freeze gate consistency checks, with --explain. Where: orchestrator Plan assembly 4; brownfield Defect kinds.
- V2-contracts-14 [CODE-ONLY] ABC check degrades to a skip without a registry. Where: freeze code.
- V2-contracts-15 [CODE-ONLY] Generate stubs after freezing. Where: stub command.
- V2-contracts-16 [CHANGED] Hash recipe version 1. Where: recipe v2 for new contracts, v1 resolvable (Decision 2).
- V2-contracts-17 [CARRIED] verify-hashes recomputes and compares. Where: orchestrator Freezing.
- V2-contracts-18 [CODE-ONLY] Precedence: frozen contract > convention > organisational label. Where: F-contracts-16; work order line.
- V2-contracts-19 [MISSING] A genuine convention-contract conflict is an escalation, never an interpretation. Where: not stated to workers or executor.
- V2-contracts-20 [MISSING] A category label files a task; it never specifies it. Where: not stated.

### chunks

- V2-chunks-1 [CODE-ONLY] Every task in exactly one connected chunk; verification task is not a member. Where: plan check.
- V2-chunks-2 [CHANGED] The quality metric is the local decision function for whether a cut pays. Where: warning only (Decisions 51, 53).
- V2-chunks-3 [DROPPED-BY-DECISION] Split justification is normative. Where: Decision 53.
- V2-chunks-4 [DROPPED-BY-DECISION] Cache maturity relaxes the threshold. Where: Decision 53.
- V2-chunks-5 [CODE-ONLY] Chunk state transitions. Where: state.hy.
- V2-chunks-6 [CARRIED] Chunk verification's seven checks. Where: executor step 7.
- V2-chunks-7 [CARRIED] A member whose tests fail is not complete. Where: executor step 7 (check 1).
- V2-chunks-8 [CARRIED] Verification states pools exercised; unexercised is unverified. Where: executor Phase 3 4.
- V2-chunks-9 [CODE-ONLY] Chunk readiness gate levels and their recorded claim limits. Where: readiness code.
- V2-chunks-10 [CHANGED] A broken boundary makes consumers respond per drift policy; their work is not necessarily wasted. Where: break-contract blocks dependants by cascade; policy in code.
- V2-chunks-11 [CARRIED] Rechunking needs type 0 confirmation. Where: orchestrator Plan assembly 6.
- V2-chunks-12 [CHANGED] Structural recursion: split until the local metric stops improving. Where: decomposition: nest chunks, freeze wide, subdivide freely.
- V2-chunks-13 [CARRIED] A sub-executor never talks to the human. Where: decomposition Recursive chunks.
- V2-chunks-14 [CARRIED] Upward immutability at the frozen boundary. Where: decomposition Recursive chunks.
- V2-chunks-15 [CARRIED] Freeze wide at the parent, subdivide freely inside. Where: decomposition Recursive chunks.

### state

- V2-state-1 [CARRIED] The plan describes work; state tracks execution. Where: handoff Session handoff.
- V2-state-2 [CODE-ONLY] Task states and transitions. Where: state.hy.
- V2-state-3 [CODE-ONLY] Contract states and transitions. Where: maturity.hy.
- V2-state-4 [CODE-ONLY] Chunk states including blocked for nested chunks. Where: state.hy.
- V2-state-5 [CARRIED] Parent verification waits for every child. Where: decomposition Recursive chunks.
- V2-state-6 [CODE-ONLY] Parent blocked when a child boundary breaks. Where: state.hy.
- V2-state-7 [CARRIED] Child internal changes never roll up. Where: decomposition Recursive chunks.
- V2-state-8 [CODE-ONLY] readiness_mode parallel/sequential/hybrid. Where: readiness.hy.
- V2-state-9 [CODE-ONLY] Three execution gates. Where: readiness.hy, state.hy.
- V2-state-10 [CHANGED] Pick one durability strategy (commit at session boundaries, or reconstruct) and keep it. Where: Decision 10 chose reconstruct; skill handoff tells agents to commit state plus a note, never states the strategy.
- V2-state-11 [CODE-ONLY] A DAG without contracts degrades to sequential tdag behaviour. Where: F-bridge-05.

### manifest

- V2-manifest-1 [CODE-ONLY] Override order: task hints < manifest < CLI. Where: manifest.hy.
- V2-manifest-2 [CODE-ONLY] Environment profiles development/production/ci. Where: manifest.hy.
- V2-manifest-3 [CODE-ONLY] Validate manifest against the DAG before execution. Where: manifest-check.
- V2-manifest-4 [CODE-ONLY] chunk_gate stub requires stub generation. Where: manifest-check.
- V2-manifest-5 [MISSING] Turn worker wash on per task for conventions-heavy, unfamiliar or previously burned tasks. Where: not stated.
- V2-manifest-6 [CODE-ONLY] The wash closure criterion is never shown to agents. Where: c-wash build-prompt.
- V2-manifest-7 [CHANGED] design.sources: ask blocks when type 0 is unavailable. Where: design-phase records a setting; behaviour when unavailable not stated.
- V2-manifest-8 [CHANGED] decomposition_mode inline by default. Where: decision form.
- V2-manifest-9 [CODE-ONLY] Drone provider config is vendor-neutral. Where: manifest drone settings.
- V2-manifest-10 [MISSING] Rate limits, secrets resolution, external service health checks, notifications. Where: absent from v3 skill, FEATURES and code.

### executor_impl

- V2-executor_impl-1 [DROPPED-BY-DECISION] Read only when writing executor software. Where: Decision 39; v3 is that software.
- V2-executor_impl-2 [CODE-ONLY] Readiness and hash reference implementation. Where: readiness.hy, hashing.hy.
## Did any review check prose against behaviour?

- r1, r2, r4: no. They review code against contracts (reader, writer, hashing, state, workorder, lint). r2-2 touches behaviour indirectly: work orders are not self-contained, which undercuts the v3 handoff claim that an order stands alone.
- r3: partly. Its scope includes the skill docs (d-* contracts). It read them as a type 1 would and checked that the documented commands work end to end (findings r3-4, r3-9, r3-12, r3-13, r3-14, r3-19, r3-23; "Docs as a reader"). It never compared the v3 prose with v2's behavioural rules. Its verdict on d-decomposition, d-brownfield, d-workers, d-verification, d-handoff is "no defect found", meaning consistent with the CLI, not complete against v2.
- The d-* docs contracts themselves only fix headings, a word budget (1500 for SKILL.md, 1800 for design-phase.md) and a short invariant list drawn from the F-docs rows; doclint checks headings, budget and reserved terms. No F-docs row covers the wash protocol, work-order testing guidance, transfer rules or parallelism, so nothing in the design required that prose, and nothing checks for it.
- Conclusion: no review measured the behavioural half. This trace is the first.

## Biggest gaps

Grouped by theme. Each group lists the MISSING and important CHANGED rules, then a one-line proposal.

### 1. The wash doctrine has no prose and a different mechanism
V2-wash-1 to 5, V2-wash-3 (verbatim prompt absent everywhere), V2-wash-9 (padding A), V2-wash-14 (narrow worker sweep), V2-wash-16 (nested chunks), V2-wash-19 (multi-pass documented as the default, against F-wash-01 and Decision 5), V2-executor-48 (wash before chunk verification, integration and escalation, plus the non-converging escape), V2-executor-49, V2-work_order_template-16 and 20 (worker gets no slot rules or prompt; a skill-less remote worker cannot run the CLI commands it is told to), V2-manifest-5, V2-SKILL-20. The v3 prompt also imposes line structure, the attractor the v2 prompt was built to suppress.
Proposal: add skill/references/wash.md (prompt, slots, padding and restating, scope, where required, escalation) with a d-wash docs contract covering F-wash-13/14/16, decide explicitly whether v3's structured multi-pass prompt replaces v2's one-shot prompt, and embed the prompt and slot rules in the work order Wash section.

### 2. Worker test guidance stripped from the work order
V2-orchestrator-17, 18, 19, 21; V2-work_order_template-9, 10, 11, 23. The work order now says only "test path" and "own artifacts". Lost: fixtures are the floor, unit tests for state, side effects and semantic alignment, one-correct-outcome tests, the superset exception, convention-aware fixtures.
Proposal: restore the v2 Testing Requirements text in c-workorder sec-testing and add F-workorder rows for it.

### 3. Conflict handling softened to "the contract governs"
V2-work_order_template-6, V2-contracts-19, 20, V2-design_phase-22. v2 said a convention/contract clash is a defect to report stuck; v3 tells the worker to resolve it in the contract's favour silently. v2 also said to suspect the mission first when mission and spec clash; v3 says the mission always wins.
Proposal: add "the disagreement is a defect; report stuck" to the work order and workers.md, and restore "question the mission first" in design-phase.md Mission.

### 4. Suite authoring standards reduced to a table
V2-design_phase-18, 21, 23, 29, 33, 34, 35, 36, 39, 40, 54, 59, 64, 82, 83. The walkthrough lost its full-depth, plain-language, flag-the-spec role; scenarios lost the narrative and "beats alternatives" rule; packaging lost versioning; the stale sweep has no tool (no lint --stale despite F-lint-21); the spec carry list exists only in lint.
Proposal: add a Spec, Scenarios and Walkthrough authoring section to design-phase.md (or a references/suite-authoring.md) restating v2 Documents 2 to 4 and 6 in tree terms, and implement lint --stale.

### 5. Distributed transfer craft
V2-distributed_execution-6, 7, 8, 10, 11, 12, 13, 15; V2-build_briefing-10. File-type limits, no base64, no compression, paste fallback, proactive comm channel, the self-containment check before skill-less dispatch, and the dispatch record are gone.
Proposal: add a Transfer section to handoff.md with these rules and a check step, and record dispatch time and expected window in state at `start`.

### 6. Executor protocol detail moved into code without telling agents
V2-executor-12, 15, 19, 44, 45, 46, 47; V2-SKILL-34, 39, 40; V2-chunks-9, 10; V2-parallelism-8. Drift policy, chunk gate and its claim limits, operating modes, readiness modes, retry budget, partial retry, convention-mismatch replay, human gate placement: the code implements them, the executor is never told they exist or what to say in the completion report.
Proposal: add a short Policies section to executor.md naming each manifest setting, what it does to the loop, and what the completion report must state.

### 7. Parallelism reasoning lost
V2-parallelism-1, 5, 6, 11, V2-dependency_analysis-12. Nothing explains why stubs already solve live dataflow, and the shared-mutable-resource constraint (side effects overlapping) is neither told nor checked.
Proposal: add a Parallelism section to decomposition.md and a plan check that warns when two parallel tasks declare the same side effect.

### 8. Handoff reachability
V2-executor-55, 56. AARs and wash records need a pointer from the live state; cross-session references need a session id and transcript path.
Proposal: add both rules to handoff.md Session handoff.

### 9. AAR measurement stance changed without a decision
V2-aar-3, 7, 8, 11. Percentage milestones, accuracy and ROI metrics, and wash-record mining were replaced by "never grade with scores"; no FEATURES decision records it.
Proposal: either add a decision row ratifying the change or restore the counts (not scores) v2 asked for.

### 10. Smaller items
V2-manifest-10 (rate limits, secrets, external services, notifications vanished from FEATURES with no out row), V2-contracts-9, V2-design_phase-5, V2-dependency_analysis-7.
Proposal: add out rows or features for each so the inventory accounts for them.

## Bottom line
The box is not empty: 229 of 423 rules (54 percent) are carried with the same meaning, concentrated in the executor loop, brownfield, decomposition, drones, autonomy and briefing. 77 live only in code, 62 changed, 42 are missing and 13 were dropped by recorded decision. The losses cluster where v2 prose was craft rather than mechanism: the wash, worker test guidance, suite authoring standards and transfer rules. The word budgets on the d-* contracts and the absence of F-docs rows for those topics explain why.
