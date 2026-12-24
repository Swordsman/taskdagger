# taskdagger feature inventory: agenda/

Scope: /home/claude/cbtdag/agenda/ (README.md, done/, todo/, to-consider/). done = current skill has it, rebuild must keep. todo = specified, not built. proposed = to-consider. Paths relative to agenda/.

| id | feature | status | source | notes |
|---|---|---|---|---|
| AG-001 | Agenda directory-as-state: todo/, doing/, done/, blocked/, to-consider/; moving the file (git mv) is the state change, no status field | done | README.md, How it works | Also recommended by the skill to user projects (AG-079) |
| AG-002 | Priority P1/P2/P3 lives inside each item file, orthogonal to directory state | done | README.md, How it works | |
| AG-003 | doing/ item names claimant and date at top; stale claim is reclaimable back to todo/ with a note | done | README.md, Rules 2-3 | |
| AG-004 | done/ records outcome (what changed, what verified); cancelled work goes to done/ marked cancelled; nothing deleted | done | README.md, Rules 4,6 | |
| AG-005 | blocked/ item states blocker concretely: what is missing, who has it, what unblocks | done | README.md, Rule 5 | |
| AG-006 | `scripts/agenda_report.py` prints counts and open items on demand (`--all` lists done); README holds no hand-written current state | done | README.md, Current state; done/agenda-dynamic-indexing.md | Report prints each doing/ claim line, flags missing claim; staleness judgement left to reader; tests/test_agenda_report.py |
| AG-007 | Rejected: stale-claim test "claim older than last commit touching the item" | rejected | done/agenda-dynamic-indexing.md, Outcome | Replaced by printing claim line (AG-006) |
| AG-008 | Organising split: documentary contract defects -> assembly/freeze-time validators; empirical defects -> freeze-time probes + worker stuck instruction; wash owns neither | done | README.md, The organising split; done/WO-11 | Basis for WO-01/02/11 |
| AG-009 | Constraint: never inject past findings into a wash context; run accumulated knowledge as checks before the wash | done | README.md, Two constraints | Binds AG-142 knowledgebase |
| AG-010 | Constraint: harvest shapes and detectors, not findings | done | README.md, Two constraints | |
| AG-011 | `scripts/package_skill.py --check` validates skill/; skill/ edits ship only after `dist/taskdagger.skill` rebuild | done | README.md, Housekeeping | Packager verifies routing table vs reference set agree |
| AG-012 | freeze-contract gate: requires >=1 happy-path and >=1 error-case fixture | done | done/WO-01, Outcome | |
| AG-013 | Freeze gate check: self-contradiction / cross-reference (invariant "identical to X minus Y" resolved, output field sets diffed, unaccounted fields reported) | done | done/WO-01, Change | Defect S2 |
| AG-014 | Freeze gate check: ABC/signature agreement (contract mandating isinstance attestation to category ABC must list every abstract method in signature) | done | done/WO-01, Change | Degrades to skip-with-notice if no category registry |
| AG-015 | Freeze gate check: invariant field backing (field an invariant requires must exist in signature of the storing/transporting contract) | done | done/WO-01, Change | "about ten lines" scale |
| AG-016 | Freeze gate check: fixture well-formedness (stream, exit code, path assertions structurally valid); flag, never execute | done | done/WO-01, Change | No project code execution in gate |
| AG-017 | Freeze gate check: filter subset (producer's emitted attributes/fields subset of consumer filter's declared accept-set; filter allowlist part of frozen surface) | done | done/WO-01, Change (dg-005) | |
| AG-018 | `freeze-contract --explain` prints remediation detail, each failure blocking with contract id and specific inconsistency | done | done/WO-01, Outcome | |
| AG-019 | Freeze gate checks documented in skill/references/contracts.md "Freeze gate consistency checks"; must not reject valid contracts (regression vs 29 Dragonglass contracts) | done | done/WO-01, Acceptance | tests/test_freeze_gate.py 17 cases |
| AG-020 | Contracts referencing a third-party API record library name, exact version verified, and date/session; unverified freeze is a defect | done | done/WO-02, Outcome | |
| AG-021 | Orchestrator flags contracts with non-stdlib symbols: verify now, or freeze provisional and route verification to first consumer with "report stuck, never shim" instruction | done | done/WO-02, Change | orchestrator.md 4.6a; not a hard freeze block |
| AG-022 | design_phase.md notes stack choices are assumptions until checked | done | done/WO-02, Change | |
| AG-023 | Optional `contract-libs` CLI query / freeze-gate warn listing external-reference contracts and verification status | todo | done/WO-02, Outcome | Deferred; acceptance allowed warn-level |
| AG-024 | Precedence: frozen contract > convention (where no contract speaks) > organisational metadata (constrains nothing); genuine conflict escalates, not interpreted | done | done/WO-03, Outcome | Stated once in contracts.md, cross-referenced |
| AG-025 | Conventions declare explicit `applies_to`; checked against frozen contracts before freezing | done | done/WO-03, Change | orchestrator.md Phase 2 |
| AG-026 | Work order template lists applicable conventions and says "contract governs, conflict escalates (report stuck)" | done | done/WO-03, Outcome | |
| AG-027 | Wash staleness detection, `abandoned` terminal state, resume restoring accumulator | superseded | done/WO-04, Status | Shelved: one-shot wash (AG-121) replaces multi-pass; multi-pass kept under --multi-pass |
| AG-028 | Wash termination criterion never leaked to washed agent; abandonment is operator-only like TASKDAGGER_WASH_OVERRIDE | done | done/WO-04, Notes; WO-11 Notes | Applies to any multi-pass surface |
| AG-029 | Wash record reader script (pass counts, yield shapes, A:B:C ratios, restatements, open slot C across cycles) | superseded | done/WO-05, Status | Shelved with multi-pass machine; do not surface aggregates to washing agent |
| AG-030 | AAR trigger as a gate in executor.md: emit AAR at each chunk verification boundary and at whole-DAG integration | todo | done/WO-05, Status (survives shelving) | Explicitly separate future item |
| AG-031 | Record Dragonglass numbers in aar.md as first worked example (37 passes, A/B/C 43/21/33, defects at 26-36) | todo | done/WO-05, Status (survives shelving) | |
| AG-032 | AAR fallback layout `.after-action-reports/<harness>/<UTC-timestamp>/`, complete, schema loose | done | done/WO-05, Type 0's stated intent | Joe: "not picky about schema... as long as it's complete" |
| AG-033 | Slot B (rejected findings with rationale) treated as first-class in any KB/reader, not slot A only | proposed | done/WO-05, Slot B | |
| AG-034 | Executor checkpoint commits: message states not a completion report, lists in-flight work, per-artifact status; nothing marked complete | done | done/WO-06, Change | executor.md durability section |
| AG-035 | Unreported worker: re-dispatch against same work order (preferred) or executor verifies and records executor-verified | done | done/WO-06, Change | |
| AG-036 | Never mark complete what was not reported | done | done/WO-06, Change | |
| AG-037 | state.md: dag-progress.json regenerable, not committed; single stated strategy for ephemeral containers | done | done/WO-06, Change | Which option was chosen not recorded here |
| AG-038 | distributed_execution.md: dispatch record contents making a lost external worker detectable | done | done/WO-06, Change | |
| AG-039 | After compaction executor re-reads state from disk; compaction summary claims treated as unverified | done | done/WO-06, Compaction | |
| AG-040 | Work order carries executor-allocated `{test_artifact_path}`; a test-delivering task without one is malformed | done | done/WO-07, Outcome | |
| AG-041 | Test scoping rule: tests assert over own artifacts; repo-wide invariant uses superset/boundary check, never exact manifest | done | done/WO-07, Change | |
| AG-042 | Orchestrator allocates test paths with collision checking; Phase 6 validation artifact-collision check | done | done/WO-07, Outcome | |
| AG-043 | CLI artifact-collision check at `init` (two tasks claiming one path) | todo | done/WO-07, Change (optional) | Outcome lists orchestrator check only; CLI check unconfirmed |
| AG-044 | Phase 1.5 dependency analysis skippable for planning-only, mandatory pre-build | done | done/WO-08, Outcome | |
| AG-045 | dependency_analysis.md emits runtime dependency closure per pool and names owning task | done | done/WO-08, Outcome | |
| AG-046 | Scaffold contracts own the dependency closure as a deliverable (orchestrator 4.8) | done | done/WO-08, Outcome | |
| AG-047 | Executor pre-dispatch check: a worker in each pool can import deps and run test command; flag silent zero-test pass | done | done/WO-08, Outcome | Tooling left unspecified deliberately |
| AG-048 | Contract hash recipe v1 pinned in contracts.md: field set (signature, invariants, side_effects, fixtures), canonical JSON sorted keys explicit separators, encoding, sha256, truncation | done | done/WO-09, Outcome | Truncation to 16 hex should be a recorded deliberate choice |
| AG-049 | `contract-hash` CLI is reference implementation of recipe | done | done/WO-09, Change | |
| AG-050 | `verify-hashes --dag dag.json` recomputes all hashes, reports per-contract mismatch, nonzero exit | done | done/WO-09, Outcome | |
| AG-051 | `archive-save` records `hash_recipe_version: 1`; old recipe hashes stay resolvable | done | done/WO-09, Outcome | Conflict: AG-160 says hash must be over canonical form if s-expr adopted |
| AG-052 | Sanctioned executor intervention: edit completed task artifact without permission only if all 4 hold (task complete + worker gone; blocks dispatch/verification; mechanical fix implementing no part of contract; re-dispatch disproportionate) | done | done/WO-10, Outcome | Condition 3 load-bearing |
| AG-053 | Intervention recording mandatory: what, why, artifact now partly executor-authored (replay consequence) | done | done/WO-10, Change | |
| AG-054 | Wash phrasing: importance qualifier on every pass; `_assert_well_formed` requires importance, attention and tail conjuncts | done | done/WO-11, What happened | Guard must never be relaxed |
| AG-055 | `compose_question` takes phase and about, prepends scope; catch-all layers expand within declared scope only | done | done/WO-11, What happened | Warn/reject empty --about required by Change |
| AG-056 | Pass records carry washer identity; trailing_empty per washer; contamination warning on mixed-washer cycles | done | done/WO-11, What happened | Default discriminator should derive from task id or refuse 2nd concurrent cycle |
| AG-057 | `--token-budget` on wash start; agent reports tokens_used; `budget_exhausted` terminal state distinct from clean; phase defaults (0 design/blueprint/executor, 50k workers) | done | done/WO-11, What happened | Accounting must measure cumulative billed tokens |
| AG-058 | wash.md distinguishes artifact review (minimal context, maybe fresh agent) from session sweep (needs accumulated context) | done | done/WO-11, What happened | Artifact-review vocabulary pool requested by 0c; not confirmed shipped |
| AG-059 | Phrasing pools ACTION 11, IMPORTANCE 7, TAILS 5, period 385, all signatures unique | done | done/WO-11, What happened | |
| AG-060 | Restatement detection skips findings from passes with same base question | done | done/WO-11, What happened | |
| AG-061 | Optional prewash pure-trace pass | superseded | done/WO-11, What happened; done/oneshot-wash-primary | Guarded off in one-shot mode (subsumed) |
| AG-062 | Wash only at gate boundaries (phase start or end), never mid-build | done | done/WO-11, Type 0's directive | Joe: "no more mid build washing" |
| AG-063 | Executor-visible worker wash pass/token counts while running | todo | done/WO-11, Change / Acceptance | Not listed in shipped table; unclear |
| AG-064 | Never shrink/summarise the wash accumulator to save tokens; end on budget instead | done | done/WO-11, Notes | |
| AG-065 | Adversarial verification dispatch pattern: test author must not see implementation; 4-of-7 result recorded | done | done/WO-12, Outcome | |
| AG-066 | Work order template supports test-authoring brief (contract, fixtures, acceptance, no implementation) | done | done/WO-12, Outcome | |
| AG-067 | SKILL.md tests rule: tests ship with task (scheduling); who writes them is a dispatch decision (authorship) | done | done/WO-12, Outcome | |
| AG-068 | Probes not privileged (dg-015): validate probe against contract fixtures first; failing probe on green task is a claim to check | done | done/WO-12; done/WO-13 | |
| AG-069 | Selection guidance for adversarial split: constructed-but-inert mechanisms, security/ordering-critical, semantically subtle contracts | done | done/WO-12, Change | |
| AG-070 | S7 gate question in template: "what would have to break for this test to fail, and is that reachable from the test's inputs?" | done | done/WO-12, Notes | Shipped status inferred; mutation testing out of scope |
| AG-071 | Orchestration discipline: dispatch briefs naming files say how to read them (concatenate via one shell call) | done | done/WO-13, Outcome | Joe: "could have concatenated... into a single call" |
| AG-072 | Bind start to dispatch or reconcile in-progress tasks vs live workers before each wave | done | done/WO-13, Outcome | |
| AG-073 | Executor's own scheduling/filter logic checked against DAG before driving dispatch | done | done/WO-13, Outcome | |
| AG-074 | Harness failed status != task status: test before re-dispatch, resume from transcript; sits with durability protocol | done | done/WO-13, Outcome | |
| AG-075 | Quarantine killed worker's partial artifacts from repo-wide gates | done | done/WO-13, Outcome | |
| AG-076 | Dragonglass AAR analytical layer kept at references/aar__dragonglass-poc-20260804/ with PROVENANCE.md, never packaged | done | done/WO-14, Status | Process rule: never reuse a merged PR's branch |
| AG-077 | freeze-contract reverses break-contract: walks blocked consumers, clears blocked_by/reason if no other broken contract, update_ready_status, logs unblock | done | done/WO-15, What happened | |
| AG-078 | `init` cross-references chunk membership onto task state so completion rolls up into chunk members_completed | done | done/WO-15, What happened | |
| AG-079 | `ready --tier` filter (case-insensitive) and tier tag always shown | done | done/WO-15, What happened | Change suggested default of only tasks with work orders; not adopted |
| AG-080 | `verify-state` reports: tasks blocked on frozen contracts, chunk rollup mismatch, orphan chunk members, in-progress with no start record | done | done/WO-15, What happened | |
| AG-081 | drone_execution.md: roles worker / pilot (worker driving external model) / drone (external model) | done | done/WO-16, Outcome | Wired into SKILL.md routing + phase table |
| AG-082 | Drone dispatch: foreground calls, explicit timeout, heredoc request bodies; pilot withholds own tests from drone | done | done/WO-16, Change | Requirements, not tips |
| AG-083 | Pilot owns bounded retry and reports stuck; record mode and round-trip counts per task | done | done/WO-16, Change | |
| AG-084 | Manifest drone provider config (model, endpoint, per-task/per-tier eligibility), provider-pluggable | done | done/WO-16, Outcome | |
| AG-085 | Work order can express drone-piloted task with separate test-authoring brief | done | done/WO-16, Outcome | |
| AG-086 | Drone hang note: likely provider call without timeout; client timeout, inter-token stall timeout when streaming, retry with backoff | done | done/drone-hang-cause-note.md | |
| AG-087 | Rewrite drone hang diagnosis once cause confirmed | todo | done/drone-hang-cause-note.md, Still open | Never reproduced |
| AG-088 | Design phase sourcing conversation: ask what sources allowed (registries, GitHub, local projects, web, greenfield); answer is project setting | done | done/WO-17, The sourcing conversation | |
| AG-089 | Manifest `design.sources` default sourcing policy (guidance, not a cage) | done | done/WO-17, Outcome | |
| AG-090 | Recursive black-box decomposition: project is first contract; each contract checked for prior-art match, then axiomatic, else sub-decompose (mini suite) and recurse | done | done/WO-17, The method | |
| AG-091 | Prior art as contracts; user approval makes match terminal ("use this dependency") | done | done/WO-17, Prior art as contracts | |
| AG-092 | Parent verify: union of sub-contract interfaces covers every parent capability | done | done/WO-17, How decomposition works | |
| AG-093 | Termination: axiomatic (single responsibility, bounded scope) or prior-art; `design.recursion_depth_limit` default 3 (hit = diagnostic); operator can halt | done | done/WO-17, Termination | |
| AG-094 | `design.decomposition_mode` inline or delegated (subagents, main thread checks consistency) | done | done/WO-17, Two modes | |
| AG-095 | Each level emits sub-spec, sub-contracts, axiom inventory, prior-art inventory; feeds DAG (axioms leaf tasks, prior-art integration tasks) | done | done/WO-17, What it emits | |
| AG-096 | Reuse shaping is a side-goal, never distorting design | done | done/WO-17, Prior art | |
| AG-097 | Tier with no composing integration task cannot report complete: generate one or report "unverified" | done | done/WO-18, Outcome | |
| AG-098 | Orchestrator: deferring all QA tasks out of a tier is a decomposition error (Phase 5.5) | done | done/WO-18, Outcome | |
| AG-099 | Integration verification records pools exercised; per-pool verification coverage required | done | done/WO-18, Outcome | |
| AG-100 | Completion report `verification_coverage` separates tests-pass from verified-in-composition | done | done/WO-18, Outcome | |
| AG-101 | UI tasks require rendered-screenshot visual acceptance artifact; UI pool cannot be claimed verified without | done | done/WO-18, Outcome | Keep narrow, no visual regression |
| AG-102 | Cross-pool mocks derived from contract fixtures (shared), not hand-rolled per worker | todo | done/WO-18, Change | Not in Outcome |
| AG-103 | Locate Kimi frontend work and diff vs bc4ee36 | todo | done/WO-18, OPEN | Type 0's to do; not a skill feature |
| AG-104 | Session handoff conventions in executor.md: single live-state location (directory-as-state recommended), README not status, declared assumptions, retirement on completion, precedence footers, artifacts reachable, cross-session refs resolvable | done | done/WO-19, Outcome | |
| AG-105 | AAR emission includes linking it from live-state document | done | done/WO-19, Outcome | |
| AG-106 | spec-only mode: frozen boundary contracts satisfy chunk readiness gate (third branch); completion report records chunks that entered Phase 2 on contract alone | done | done/WO-20, Outcome | chunks.md and executor.md agree |
| AG-107 | Six-document design suite: Mission, Design Spec, Scenarios, Walkthrough, structural companions, aimpack packaging | done | done/WO-21, Shipped | |
| AG-108 | Mission: contents (what, problem, facts not aspirations, why architecture, competitive/cooperative position, invariants flat list); excludes impl/mechanism/examples | done | done/WO-21, 2.1 | |
| AG-109 | Design Spec: terms before use, normative deps, prior art, architecture+diagram, per-component mechanism, field-level schemas, config defaults, versions, semantic conventions, IS/IS NOT, phases, honest open questions; section-number cross refs; no stale text | done | done/WO-21, 2.2 | Restore lost clause "if two options existed... says which and ideally why" (10) |
| AG-110 | Scenarios: one per section, common/failure/novel/performance/self-modification/unanticipated; no new mechanisms | done | done/WO-21, 2.3 | |
| AG-111 | Walkthrough: plain-language, full mechanism depth, mirrors spec order without section numbers, decision provenance | done | done/WO-21, 2.4 | |
| AG-112 | Structural companion per prose doc: grammar header, nodes `:cat :term :gloss :tags`, adjacency matrices (each edge once), integrity report (0 unsafe refs, orphans, cycles, grammar violations); walkthrough companion adds CORRESPONDS-TO/VALIDATES | done | done/WO-21, 2.5 + Decisions | DEFINES = :term; REQUIRES row, REFERENCED-BY column; `root` tag exempt from orphan check; gloss OBJECT = hyphenated lowercase symbol |
| AG-113 | Aimpack packaging of suite: `.aimpack.txt`, `--timestamps --checksum sha256 --author`, uniform `_vX.Y.Z.md` version, project-suite only | done | done/WO-21, 2.6 | Never conflate with skill bundle |
| AG-114 | `design_suite_check.py` deterministic cross-document validator run before wash; wash Phase-0 target is whole suite | done | done/WO-21, Shipped | 35 tests, 16 defect classes |
| AG-115 | Orchestrator prerequisite: Mission+Spec pair normative; scenarios/walkthrough/companions non-normative | done | done/WO-21, Shipped | Conflicts with AG-151 flip |
| AG-116 | Multi-model QA strictly optional, only for important/high-value/critical projects, never default | done | done/WO-21, Decisions | Joe: "the current phrasing is correct, the source was overreaching" |
| AG-117 | Suite always full, no tiering, no manifest key | done | done/WO-21, 3 | Distinct from spec-only/validated/enforced modes |
| AG-118 | Stale-text sweeps: multiple passes; every fix round includes sweep | done | done/WO-21, Judgement calls | |
| AG-119 | Suite-validation path for user arriving with spec already written; "I have a design spec" reply | done | done/WO-21, Shipped | |
| AG-120 | Recover remaining ~4 lost practices of second description | todo | done/WO-21, Still open | Likely unrecoverable; vague |
| AG-121 | One-shot wash default (`compose_oneshot`, closes on first load); multi-pass under `--multi-pass`; prewash guarded off | done | done/oneshot-wash-primary.md | Supersedes AG-027/029/061 |
| AG-122 | multiedit: block-addressed batch read (granularity, idx:subidx headers), scoped string-match start/end boundaries, consume/preserve, cross-block spans, atomic validate-then-apply | done | done/batch-read-write-helper.md, Outcome | Ships in skill/references/multiedit.py |
| AG-123 | multiedit: non-unique boundary in block errors rather than first-match; delimiter collision handled | done | done/batch-read-write-helper.md, What has to be decided | Resolution not recorded; verify |
| AG-124 | multiedit dry-run diff and near-miss failure reporting | proposed | done/batch-read-write-helper.md, What is missing | Not confirmed shipped |
| AG-125 | multiedit consumes work-order Files table (recompute hashes, report drift, fall back to anchors) | proposed | done/batch-read-write-helper.md, Strong version | |
| AG-126 | multiedit `edit` from one Bash call with JSON on stdin | done | done/WO-22, Outcome | |
| AG-127 | multiedit `mv/cp/rm/mkdir`, `grep` with context, `hash` (12-char sha256), `wc` | done | done/WO-22, Outcome | |
| AG-128 | multiedit conditional edits `if_contains`/`if_not_contains` silently skip when unmet | done | done/WO-22, Outcome | regex `match` condition proposed, not shipped |
| AG-129 | multiedit internal types NamedTuples, importable without sys.modules hack | done | done/WO-22, Outcome | |
| AG-130 | Atomic mixed edit+file-op transactions | todo | done/WO-22, Not implemented | |
| AG-131 | multiedit piped to head: one-line stderr message naming misuse, exit 141, no traceback | done | done/tooling-fixes-2026-10-17.md | Fail loudly, not quietly |
| AG-132 | Packager skips non-text files in base64 check instead of crashing | done | done/tooling-fixes-2026-10-17.md | |
| AG-133 | Brownfield: build DAG for next work against observed contracts extracted only at boundaries new work touches | done | done/brownfield-adoption.md, Reframe/Outcome | Implementation items C-D in design/12 §8 remain |
| AG-134 | `observed` contract maturity state; promotion by fixtures-pass (auto) or human ratification; mandatory provenance (file, commit, extractor, time) | done | done/brownfield-adoption.md, Outcome | Specified in design/13; CLI support unconfirmed. Handoff says neither alone sufficient vs outcome "or": conflict |
| AG-135 | Brownfield Phase 0 output is delta; observed-vs-mission contradiction is a finding with provenance | done | done/brownfield-adoption.md; done/rsos-contract-hierarchy-handoff.md | |
| AG-136 | Contract hierarchy function/module/project, same object; row-polymorphic bundle types | done | done/rsos-contract-hierarchy-handoff.md | Specified (design/12-13), not implemented |
| AG-137 | Spectral clustering to discover module seams | proposed | done/rsos-contract-hierarchy-handoff.md, What was not resolved | Practicality doubted |
| AG-138 | Rename CHL companion to structural companion; `design_suite_companion.md`; `<doc>_companion_v<ver>.md` via COMPANION_SUFFIX; checker points at old-suffix files | done | done/rename-chl-companion.md | |
| AG-139 | Packager RESERVED_TERMS refuses build if term appears in text or filename (`chl` first) | done | done/rename-chl-companion.md, Safeguard | |
| AG-140 | `scripts/session_history.py` SQLite ingest of Claude Code JSONL + git, 8 queries (search, why, commit, sessions, replay, files, tools, stats); `session_log_format.md` | done | done/session-history-tooling.md | Never as UserPromptSubmit hook; FTS5 degrade; stamp CLI version |
| AG-141 | Dogfood: taskdagger brownfield Phase 0 design suite for its own next version | todo | todo/dogfood-v2-design-suite.md | Progress: survey done, boundaries B1-B9, contract extraction next |
| AG-142 | Context-cache/session-bootstrap artifact: single tool call, zero exploration, maintained for every managed project | todo | todo/dogfood-v2-design-suite.md, New feature | Joe: "single tool call delivery... requiring zero exploration"; mechanism undecided |
| AG-143 | `.tdagger/manifest/` executable Hy manifest, one `taskd_<b64>.hy` per tracked file (identity, purpose, structure, connections, invariants, conventions, tags); CLI status/fresh/stale/json/entry/version/help; skeleton generator | todo | todo/manifest-system.md | Infra built; 124 skeletons unpopulated |
| AG-144 | multiedit updates manifest on file ops; manifest shipped in skill bundle | todo | todo/manifest-system.md, Remaining | |
| AG-145 | Register rule for shipped docs: which content kind takes which form, applied to all skill/**/*.md | proposed | to-consider/ai-native-artifacts.md | Cheaper first step; Joe: "inconsistent suboptimal mix of both" |
| AG-146 | Separate human vs agent content per doc, possibly dual versions | proposed | to-consider/ai-native-artifacts.md | Premise untested; measure first |
| AG-147 | CLAUDE.md compression applying only safe changes section by section | proposed | to-consider/claude-md-selective-compression.md | Repo hygiene, not skill |
| AG-148 | Context window daemon tailing JSONL, executing fenced `pieces`/`hy` DSL actions, filtering, injecting via fail-open hook | proposed | to-consider/context-window-daemon.md | Injection open; hook safety prerequisite |
| AG-149 | Generic hook safety test (all settings.json hooks exit 0 on empty/malformed stdin, non-git cwd, 10s timeout); rule "control-plane code tested before it runs"; fail-open hook wrapper | proposed | to-consider/control-plane-safety.md | test_hook_safety.py appears to exist already (rename-chl Verified) |
| AG-150 | CW management architecture: winnow-fold semantic menu bootstrap, reactive cold clusters with s-expr trigger scripts, L0-L4 layers, aimpack container, flight-recorder centralization | proposed | to-consider/cw-management-architecture.md | Broad; mostly outside taskdagger |
| AG-151 | Flip companion polarity to normative | proposed | to-consider/ai-native-artifacts.md, What already exists | Conflicts AG-115 |
| AG-152 | Flight-recorder self-managing note in CLAUDE.md | proposed | to-consider/flight-recorder-self-managing.md | Not taskdagger |
| AG-153 | Intent-driven orchestration: orchestrator emits intent declarations, subagent proposes plan, greenlight/reject/escalate gate | proposed | to-consider/intent-driven-orchestration.md | Format, granularity open |
| AG-154 | Cross-session knowledgebase compiling findings -> shapes -> detectors/gate questions run before wash; survivorship back-channel; stores decisions | proposed | to-consider/knowledgebase-mechanism.md | Query surface undecided; subsumed by AG-142 per dogfood |
| AG-155 | Tracked file index: generated skeleton, required description, validator fails on unindexed file | proposed | to-consider/modularity-and-file-index.md | Partly AG-143 |
| AG-156 | Rule for what happens to seam contracts when modules consolidated after build | proposed | to-consider/modularity-and-file-index.md | Rejects "as modular as possible" restatement |
| AG-157 | multiedit session-local hash tracking, `read --check` unchanged skip, `stale` subcommand | proposed | to-consider/multiedit-hash-tracking.md | |
| AG-158 | nestsplit markdown tool: tree, ls, read, write, grep, check by header path | proposed | to-consider/nestsplit.md | Boundary/write semantics open |
| AG-159 | Prewash prompt redactions candidates for remerge | proposed | to-consider/prewash-redactions.md | Prewash subsumed by one-shot (AG-121) |
| AG-160 | Rename taskdagger-cli.py to importable name (or compat symlink) | proposed | to-consider/rename-cli-importable.md | Breaks shipped path |
| AG-161 | Fix stale repo items: build_digest ds guard, build_monitor path, dependency manifest (requirements) | proposed | to-consider/repo-exploration-2026-08-30.md | Most fixed; manifest and design/08 open |
| AG-162 | design/08 EBC seed action items keep-or-retire decision | proposed | to-consider/repo-exploration-2026-08-30.md, 3D | Type 0 decision |
| AG-163 | General repo-state convention skill + workspace setup check (bootstrap agenda from history into to-consider marked inferred, never done/) | proposed | to-consider/repo-state-convention.md | Not taskdagger; kind via tags not buckets |
| AG-164 | S-expression DAG/contract representation with lossless JSON bijection; hash over canonical form | proposed | to-consider/sexpr-dag.md | Spec in design/13; unbuilt; collides AG-048 |
| AG-165 | Spec-as-build-plan tree: why/what/how layers with `:for`, negatives and maybe stances, closed gloss vocabulary, interpreters (lint, verify citations, gloss, export dag.json, work orders) | proposed | to-consider/sexpr-dag.md, Direction 2026-10-17 | Source-of-truth stage decided |
| AG-166 | Hy vs in-house reader: one grammar both accept, section numbers written as text | proposed | to-consider/sexpr-dag.md, Decisions 1 | Hy now default dialect (2026-11-10) |
| AG-167 | Token economics tool: post-hoc JSONL analysis, real-time burn monitor, scenario projection | proposed | to-consider/token-economics-tooling.md | |
| AG-168 | Work orders cite spec sections (citation only / plus excerpt / plus suite access) | proposed | to-consider/work-order-spec-citations.md | Decide worker spec-access first; P3 |

## Conflicts and vague items

- AG-115 vs AG-151: companions non-normative (shipped) vs proposed flip. Default: keep non-normative.
- AG-048/051 vs AG-164: hash recipe v1 over JSON vs hash over canonical s-expr form. Default: keep v1, add recipe v2 only if s-expr ships, keep both resolvable.
- AG-134: outcome says fixtures OR ratification promotes; RSOS handoff says each alone insufficient. Default: either promotes, record which path in provenance.
- AG-027/029/061 superseded by AG-121, yet AG-054-060 multi-pass fixes are done. Default: keep multi-pass behind `--multi-pass` with all WO-11 fixes.
- AG-142 vs AG-154 vs AG-143/155: overlapping context-cache, KB, manifest, file index. Default: manifest is substrate, context cache is generated from it; KB stays as pre-wash checks.
- AG-063, AG-102, AG-043, AG-123, AG-124: requested but not confirmed shipped. Default: implement.
- AG-120: lost practices unrecoverable. Default: drop.
- AG-150, AG-148, AG-153: architecture-scale, outside a skill rebuild. Default: out of scope.
- AG-037: which dag-progress.json strategy chosen not stated here. Default: reconstruct from init plus commit history.
