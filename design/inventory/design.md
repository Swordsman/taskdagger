# taskdagger feature inventory: design docs, references, top-level specs

Paths relative to /home/claude/cbtdag/. Status key: designed, proposed, deferred, open-question, superseded (by X), implemented (doc claims so).
Top-level specs (*_spec.md etc.) were read by section; design/03-13 read in full. design/rsos-sources/{bundle-graph,dsm,fhge} are empty (0 bytes).

| id | feature | status | source | notes |
|---|---|---|---|---|
| DS-001 | Contract s-expression form `(contract ID FIELD*)`, ID unique kebab-case symbol | designed | design/13 §2.1 Grammar | full grammar in digest below |
| DS-002 | Contract fields: :level :type :maturity :interface :hierarchy :ordering :references :provenance :fixtures :verification :meta, all optional keywords | designed | design/13 §2.1; design/12 §9 Resolved 4 | absent keyword = absent field |
| DS-003 | :level enum function/method/class/module/project; determines scope not shape; no further levels (service=project, package=module) | designed | design/13 §2.1, §8 Resolved | adding levels rejected (YAGNI) |
| DS-004 | :type enum interface/schema/behavioral (same semantics as JSON) | designed | design/13 §2.1; contracts_spec §2.3 | behavioral needs no signature |
| DS-005 | Maturity enum adds `observed` to provisional/frozen/broken | designed; JSON side implemented | design/13 §3; design/12 §5, §8 C | design/12 says contracts.md + `promote-contract` (rationale required) done 2026-08-31, 164 tests |
| DS-006 | Interface form: :signature SEXPR, :invariants list, :side-effects list, :row-var symbol, :description string | designed | design/13 §2.1 | |
| DS-007 | Hierarchy `(contains CONTRACT*)`: nested sub-contracts, may be empty | designed | design/13 §2.1; design/12 §2.2 | |
| DS-008 | Ordering `(sequence STEP*)` with STEP = symbol / (par ...) / (seq ...) / (gate COND STEP*), freely nesting | designed | design/13 §2.3 | seq non-commutative, par commutative |
| DS-009 | Gate conditions: (:maturity ID STATE), (:manifest KEY...), composed with (:all ...) and (:any ...); evaluated at DAG construction time, not runtime | designed | design/13 §8 Resolved "Gate conditions" | |
| DS-010 | References `(refs (bind (from ID :port) (to ID :port))*)`; ports are bundle field names; directed; rename when names differ | designed | design/13 §2.4 | |
| DS-011 | Fan-out allowed; fan-in to one input port is an error unless `(merge-into TARGET-PORT :strategy union|concat|pick-latest)` declared | designed | design/13 §2.4, §8 Resolved | placement of merge-into in grammar unspecified |
| DS-012 | Unbound fields pass through via row variable | designed | design/13 §2.4-2.5 | |
| DS-013 | Bundle type `(bundle :k Type ... | ρ)` and arrow `(-> IN OUT)` in signatures | designed | design/13 §2.2, §2.5 | |
| DS-014 | Row-variable unification across composition (A out {:x|ρ}, B in {:x :y|σ} requires ρ ⊇ :y) | designed | design/13 §2.5 | type inference engine needed |
| DS-015 | Brownfield stop criterion: extraction complete when every field touched by new work is typed; rest is ρ | designed | design/13 §2.5; design/12 §4 | |
| DS-016 | Frozen contract with row var = weaker guarantee; invariants only over named fields | designed | design/13 §2.5 | |
| DS-017 | Provenance form: :source-file :commit :extractor :extracted-at (ISO 8601) :confidence 0.0-1.0; all required when observed | designed | design/13 §2.1, §3.4 | design/12 §8 C: on all contracts, required for observed |
| DS-018 | Fixture form `(fixture LABEL :input :expected-output :expected-error :notes)` | designed | design/13 §2.1 | |
| DS-019 | External fixture reference `(fixture-file "path.json")` for large fixtures | designed | design/13 §8 Resolved | not in §2.1 grammar |
| DS-020 | Verification enum type-check/schema-validation/test-assertion/human-review | designed | design/13 §2.1 | JSON uses underscores |
| DS-021 | :meta fields :name :parties (parties :provider sym :consumers (sym*)) :scope internal/boundary/derived :blocking BOOL :hash :hash-recipe-version INT | designed | design/13 §2.1 | bool written t/nil in examples |
| DS-022 | Maturity transitions: observed->frozen (fixtures pass or human ratifies), observed->provisional (human), observed wrong->discard+re-extract, provisional->frozen, provisional->broken, frozen->broken, broken->provisional | designed | design/13 §3.2 | no broken->frozen |
| DS-023 | Observed contracts cannot gate parallel execution; consumers may start but inherit uncertainty | designed | design/13 §3.3 | |
| DS-024 | observed->frozen requires fixtures OR ratification, never neither; either alone suffices | designed | design/13 §3.3; design/12 §5 | |
| DS-025 | Confidence score is informational, never a gate | designed | design/13 §3.3 | |
| DS-026 | Staleness: re-extract at same commit+file and compare; different commit = possibly stale | designed | design/13 §3.4 | |
| DS-027 | Lossless bijection s-expr <-> JSON per mapping table | designed | design/13 §4.1 | see digest |
| DS-028 | Canonical hash recipe v2: hash interface (signature, invariants, side-effects) + fixtures (input, expected-output, expected-error); sorted; SHA-256; 16-hex display | designed | design/13 §4.2 | identical across encodings |
| DS-029 | Backward compat: JSON without sub_contracts/ordering/bindings/row_var round-trips to identical JSON | designed | design/13 §4.3 | |
| DS-030 | Chunk boundary/internal contracts become recursive: project chunks = module sub-contracts | designed | design/13 §5.1 | |
| DS-031 | Project contract top-level ordering IS the task DAG; derive from dag.json, or s-expr ordering replaces dag.json | designed | design/13 §5.2 | |
| DS-032 | state.json contracts entry gains maturity incl. observed, observed_at, provenance | designed | design/13 §5.3 | |
| DS-033 | CLI `contract-to-sexpr <id>` | designed | design/13 §5.4 | |
| DS-034 | CLI `contract-from-sexpr <file>` | designed | design/13 §5.4 | |
| DS-035 | CLI `contract-validate <file>` implementing the 8 rules | designed | design/13 §5.4, §7 | |
| DS-036 | CLI `contract-extract <source-file>` (brownfield observed contract) | designed | design/13 §5.4 | extractor method unspecified |
| DS-037 | CLI `contract-promote <id> --via fixtures|ratification` | designed | design/13 §5.4 | overlaps implemented `promote-contract` |
| DS-038 | Wash Phase 0 reads s-expr contracts with CHL-companion machinery | designed | design/13 §5.5 | |
| DS-039 | Four graph views as traversals of one structure: flat, nested, flow, data-flow | designed | design/13 §6; design/12 §3 | design/12 calls 4th "reference view" |
| DS-040 | Validation rule 1: symbol resolution (ordering/refs IDs defined in hierarchy or are the parent) | designed | design/13 §7 | design_suite_check.py already does for CHL |
| DS-041 | Rule 2: each sub-contract appears exactly once in non-empty ordering | designed | design/13 §7 | empty ordering = purely structural |
| DS-042 | Rule 3: binding ports exist in source output / target input signature | designed | design/13 §7 | |
| DS-043 | Rule 4: observed needs provenance; frozen needs >=1 happy + >=1 error fixture unless ratified (provenance records ratification) | designed | design/13 §7 | stricter than JSON (>=1 any) |
| DS-044 | Rule 5: level consistency, sub-contracts strictly finer (project>module>class>method/function) | designed | design/13 §7 | |
| DS-045 | Rule 6: parent row-var in scope for subs; subs may narrow never widen | designed | design/13 §7 | |
| DS-046 | Rule 7: no cycles in ordering | designed | design/13 §7 | |
| DS-047 | Rule 8: binding direction consistent with ordering (A before or parallel with B); backward refs error | designed | design/13 §7 | par-group binding allowed, odd |
| DS-048 | Terser function-level shorthand syntax | open-question | design/13 §8 Open 1 | pending experiment DS-050 |
| DS-049 | Module consolidation: merged boundary contract removed; design records it existed (negative space) | designed | design/12 §9 Resolved 3 | |
| DS-050 | Representation experiment JSON vs s-expr (retrieval accuracy, tokens) | deferred | design/12 §6.5, §8 B | not a gate |
| DS-051 | Brownfield extraction protocol, 6 steps (survey substrate, propose boundaries AI/user confirms, extract observed with 4 structures+provenance, validate, integrate Phase 0, completion criteria) | implemented (in skill/references/design_phase.md) | design/12 §8 D, §7 | |
| DS-052 | Brownfield three inputs: inventory/file index, observed contracts at seams, ordinary DAG whose leaf deps resolve to observed contracts | designed | design/12 §7.2 | |
| DS-053 | Brownfield Phase 0 output is delta (does vs wants) = task graph | designed | design/12 §7.3 | |
| DS-054 | Spectral clustering for module boundary discovery | deferred | design/12 §7.4, §8 Not yet | |
| DS-055 | Executable DAGs (macros, contracts as runnable predicates); sandboxing first | deferred | design/12 §8 Not yet | |
| DS-056 | CLI JSON backend vs normalising front end for s-expr | open-question | design/12 §6.4 | |
| DS-057 | Comments allowed in s-expr files (rationale next to content); stripped for hashing | designed | design/12 §6.1; design/13 §4.2 | comment syntax `;;` |
| DS-058 | Hypergranular rule: one operation on one data kind, one congruent interface; 4 litmus tests | designed | design/03 Hypergranular Rule | design-phase guidance |
| DS-059 | Abstract Transport interface start/stop/handle, six concrete transports, congruity | designed | design/03 Transport Congruity | |
| DS-060 | Universal library of 16 categories with abstract methods | designed | design/03 Universal Library | registry.json authoritative |
| DS-061 | Layered abstraction DAG L0-L5; module at layer N depends only on 0..N-1 | designed | design/03 Abstraction Dependency Graph | checkable rule |
| DS-062 | taskdagger itself should use configurable Serializer/Transport/DocumentStore/KVConfig/Renderer instead of hardcoded formats | proposed | design/03 Applying This | |
| DS-063 | Six litmus questions for new modules | designed | design/03 Litmus Tests | |
| DS-064 | Categories are SpeaksProtocol(ABC) subclasses | implemented (seed) | design/03 Implementation; design/04 status | |
| DS-065 | Negative attestation: reject(impl, reason), is_rejected(candidate), isinstance propagation, first match wins | implemented (seed) | design/04 Mechanism | |
| DS-066 | wiring_validator order: rejection, abstract-method conformance, validate() | implemented (seed) | design/04 Wiring Validator | bug fixed per design/10 §2 |
| DS-067 | Negative attestation activation threshold (prod failure, >50 impls, third-party report); else naming discipline | designed | design/04 Activation Threshold | conflicts with "implemented" |
| DS-068 | Cross-env congruity: same names, WiringError format (class, category, reason) | designed | design/04 Cross-Environment | |
| DS-069 | Interactive blueprint: versioned branchable BlueprintState DAG (content-hash id, parent, branch, components, annotations) | proposed (post-MVP) | design/05 Data Model | |
| DS-070 | Blueprint MCP tools: propose_blueprint_change, branch_blueprint, compare_blueprints, annotate_component, commit_blueprint, get_blueprint_state | proposed | design/05 MCP Tools | |
| DS-071 | Blueprint WebSocket events state_changed/branch_created/annotation_added/commit; no polling | proposed | design/05 WebSocket Events | |
| DS-072 | Renderer modes: layer-locked, side-by-side diff, animation, collapse/expand, proposal ghosting | proposed | design/05 Renderer Behavior | |
| DS-073 | Blueprint per phase: design surface, DAG generated from commit, live progress, drift diff, AAR replay | proposed | design/05 Integration | |
| DS-074 | Annotation persistence; multi-human ownership; blueprint as .canvas | open-question | design/05 Open Questions | 08 §3.7 says superset + lossy .canvas export resolved |
| DS-075 | MermaidBlueprintSerializer.serialize(state, mode) modes layered/category/contracts, GitHub-flavored common subset | designed | design/06 Serializer Interface | |
| DS-076 | Mermaid conventions: subgraph per layer, -.- category membership, --> typed data flow, ==> frozen contract, layer colours | designed | design/06 Output Format | |
| DS-077 | Auto-export Mermaid alongside every committed blueprint state | designed | design/06 Usage | |
| DS-078 | Future exporters (DOT, ASCII, adjacency) share Serializer interface, IDs, labels, grouping | proposed (not applied) | design/08 §3.8; design/10 §1 | |
| DS-079 | validate() structural at wiring, fatal; health_check() operational, periodic, publishes to EventBus | implemented (seed docs) | design/08 §1; design/10 §1 | |
| DS-080 | Stability tier governance stable/evolving/experimental | implemented (seed SKILL) | design/08 §2; design/10 §1 | |
| DS-081 | Universal library versioning policy as standalone doc | open-question | design/08 §3.5; design/10 §1 | not applied |
| DS-082 | Layer count configurable, not hardcoded | open-question | design/08 §3.6 | not applied |
| DS-083 | Companion registry query protocol: substring/FTS on descriptions, layer filter, 0/1/many handling, log consultation | implemented (seed SKILL) | design/09 §3; seed SKILL.md Lookup | |
| DS-084 | batch_wiring_validator collects all errors, raises once | implemented (seed) | design/09 §4; design/10 §1 | |
| DS-085 | Registry ops: add category (experimental, >=1 impl, bump version), merge rules (conflict->human, no auto-delete) | implemented (seed) | references/seed__evolution-by-contract/SKILL.md | |
| DS-086 | Seed regenerable, SEED_MANIFEST merge/recovery procedures; seed v1.1.0, registry 1.0.0 | implemented | design/10 §1; SEED_MANIFEST.md | |
| DS-087 | Assembly-time semantic validators S1-S5: value vanishes mid-chain, self-contradiction, ABC/contract mismatch, transient-as-invariant, two tasks claim one artifact | proposed (WO-01) | design/11 §4; aar defect-shapes.md | key lesson |
| DS-088 | Freeze-time probe for contracts asserting world facts (S6); worker rule "verify the library, report stuck, do not shim" | proposed (WO-02) | design/11 §4, catchability split | |
| DS-089 | Gate questions for S7 test cannot fail, S8 inert mechanism, S9 uncontracted inverse composition order | proposed | aar defect-shapes.md | |
| DS-090 | Validate fixtures satisfiable, not merely existing | proposed | design/11 catchability split | |
| DS-091 | Detectors key on invariants, not metadata tags; precedence conventions vs contracts vs org metadata | proposed (WO-03) | design/11 §4 | |
| DS-092 | Wash cycle interruption: detect stale cycle, resume, abandon; orphaned CURRENT pointer | proposed (WO-04) | design/11 §3.3 | |
| DS-093 | AAR emission at gates; consume wash records; run past findings as checks before wash, never inject into wash context | proposed (WO-05) | design/11 §4 | |
| DS-094 | Central knowledgebase of AARs/wash results; fallback `.after-action-reports/<harness>/<UTC-timestamp>/` | open-question | design/11 §3.4 | mechanism undecided |
| DS-095 | Worker loss durability; harness "failed" != task failed; dead worker leftovers must not break repo gates | proposed (WO-06) | design/11 §4 | |
| DS-096 | Test-path allocation; scaffold tests in own scope | proposed (WO-07) | design/11 §4 | |
| DS-097 | Environment provisioning ownership, Phase 1.5 | proposed (WO-08) | design/11 §4 | |
| DS-098 | Contract hash reproducibility | proposed (WO-09) | design/11 §4; design/12 §6.4 | must settle with DS-028 |
| DS-099 | Sanctioned executor intervention path | proposed (WO-10) | design/11 §4 | |
| DS-100 | Wash: machine-enforced token budget (not pass ceiling); yields did not decay (key finds at passes 31, 37) | proposed (WO-11, top priority) | design/11 §2.1 | |
| DS-101 | Wash pass records carry washer identity; closure (N trailing empty slot A) measured per washer | proposed (bug fix) | design/11 §2.2 | |
| DS-102 | Concurrent-safe pointer scope default for subagents sharing one cwd (TASKDAGGER_WASH_ID enforced per worker, not sha256(cwd)) | proposed (bug fix) | design/11 §2.2 | |
| DS-103 | compose_question receives scope (--phase/--about) every pass | proposed (bug fix) | design/11 §3.1 | |
| DS-104 | Importance qualifier never dropped (incl. pass 1, dwindling) | proposed (bug fix) | design/11 §3.1 | code contradicts doctrine |
| DS-105 | Fix phrasing pool period 18 repetition and catch-all layers that push beyond scope | proposed | design/11 §3.1 | |
| DS-106 | Separate artifact-review phrasing (coherence) from session-sweep phrasing (recall); minimal/fresh context for artifact review | proposed | design/11 §2.2, §3.1 | |
| DS-107 | Executor-visible worker wash cycles (observability) | proposed | design/11 §3.2 | |
| DS-108 | No mid-build washing; wash only at gate boundaries (phase start/end) | proposed (Type 0 directive) | design/11 §3.4 | |
| DS-109 | Adversarial verification: test author separate from implementer | proposed (WO-12) | design/11 §4 | found bugs in 4/7 tasks |
| DS-110 | Orchestration: dispatch batching, start/dispatch atomicity, review executor-authored logic, probes carry error risk | proposed (WO-13) | design/11 §4 | |
| DS-111 | Drone pattern (worker pilots external model API) as first-class taskdagger concept | proposed (WO-16) | design/11 §1.1 | |
| DS-112 | Vocabulary: Type 0, executor, worker, pilot, drone | designed | design/11 §1.1 | |
| DS-113 | Contract JSON schema: id, name, type, parties.provider/consumers, definition.{language,description,signature,invariants,side_effects}, contract_maturity, scope, fixtures, stub, verification_strategy, blocking | designed | contracts_spec §2.2 | |
| DS-114 | side_effects required, non-empty or ["none"] | designed | contracts_spec §2.2, Rule 9 | |
| DS-115 | Fixture JSON: label, input required; expected_output or expected_error; auto_generated flag | designed | contracts_spec §2.5, §10 | |
| DS-116 | Scope derived from chunk membership; never split; relative to chunk level | designed | contracts_spec §2.4; chunks_spec §5 | |
| DS-117 | Freeze preconditions (6): signature complete, description precise, side effects, >=1 fixture, consistency check, no objections; sign-off required in enforced, advisory in validated | designed | contracts_spec §3.4 | |
| DS-118 | Break cascade: block pending/ready consumers (blocked_by), interrupt in-progress if blocking, halt consuming chunks + invalidate stubs, notify | designed | contracts_spec §3.5 | |
| DS-119 | Contract validation rules 1-9 with per-mode severity and report format | designed | contracts_spec §4, §4.1 | |
| DS-120 | Operating modes spec-only / validated (default) / enforced, set in epic.mode, overridable | designed | contracts_spec §6 | |
| DS-121 | Chunk schema: id, name, members, boundary_contracts, internal_contracts, sub_chunks, verification_task, quality_metric | designed | chunks_spec §3.2 | |
| DS-122 | Chunk invariants: each task in exactly one chunk, connected members, verification task not member, contract sets complete, metric matches | designed | chunks_spec §3.3 | |
| DS-123 | Sub-chunk recursion (typically 2 levels); sub-chunks verify before parent | designed | chunks_spec §4; executor checklist | |
| DS-124 | chunk_verification task: internal composition test + boundary conformance test; ID `(queue).chunk_verification` | designed | chunks_spec §6 | |
| DS-125 | Chunk states pending/building/verifying/verified/failed and transitions; no verified->building in one run | designed | chunks_spec §7 | |
| DS-126 | Chunking: default semantic hierarchy (queue=chunk, subsystem=sub-chunk); min-cut override when metric <0.5; user override recorded | designed | chunks_spec §8 | |
| DS-127 | Quality metric internal/(internal+boundary), warn <0.5, aggregate metric; size warnings <3 or >10 members | designed | chunks_spec §8.6, §10, §11 | |
| DS-128 | Readiness: parallel_ready, sequential_ready, readiness_mode sequential/parallel/hybrid; chunk_gate | designed | taskdagger_executor_spec Critical Difference | |
| DS-129 | Task states pending/ready/in_progress/completed/failed/blocked/skipped/waiting_human/partial | designed | taskdagger_executor_spec Task State Machine | |
| DS-130 | taskdagger-cli.py commands: parallel-ready, sequential-ready, chunk-status, contract-status, contract, stub, task, task-contracts, task-stubs, chunk, chunk-members, chunk-boundary, start, complete, fail, freeze-contract [--stub-path], break-contract, verify-chunk, fail-chunk, expose-outputs; TASKDAGGER_FILE env | designed (partly implemented per design/12) | taskdagger_executor_spec CLI | never dump full DAG into agent |
| DS-131 | Executor structural + mode-dependent contract validation before execution | designed | taskdagger_executor_spec DAG Validation | field names differ, see conflicts |
| DS-132 | Retry: max 3, backoff 30/120/300s, partial detection, escalate on contract/clarification errors | designed | taskdagger_executor_spec Task Failure | |
| DS-133 | Checkpoint after every transition; resume resets in_progress to ready; log append-only | designed | taskdagger_executor_spec Resume | |
| DS-134 | Selection strategies sequential/parallel/resource-aware/chunk-first | designed | taskdagger_executor_spec Strategies | |
| DS-135 | Ops commands: dry run, skip, force retry, restart chunk; stall detection; completion report; tdag compat mode + migration | designed | taskdagger_executor_spec Dry Run, Backward Compat | |
| DS-136 | Resource manifest: enforcement (default/per-contract/per-chunk/maturity policy, drift policy), chunk concurrency caps + timeouts + stall cycles, stub generation, fixture runner, rate limits, human gates, secrets, external services, constraints, notifications, environment profiles | designed | resource_manifest_spec Schema | override order per-contract > per-chunk > default |
| DS-137 | AAR types session/milestone(chunk verified, 25/50/75%)/failure/abandonment/completion; naming `{type}_{subtype}_{id}_{date}.json`; .taskdagger/reports + index | designed | after_action_report_spec | aggregation is future |
| DS-138 | Dependency analysis phase: library recommendations with contract_role (contract_spec, fixture_runner, fixture_generation), contract_tooling block, dependency_hints | designed | dependency_analysis_phase.md | |
| DS-139 | Agent prompts include contract/chunk context by mode, stub usage, structured completion report with contract results | designed | claude_code_invocation_patterns.md | |
| DS-140 | Parallel file scheduler: one worker per file, readiness by imports, stub-hash rejection, blocked cascade, state file, --max-parallel 4 | designed | scheduler-design.md | v1.1 DAG with files[] |
| DS-141 | Tool-call batching discipline (multiedit.py); cost quadratic in turns | designed (process rule) | references/tool_call_discipline.md, tool_call_economics.md | agent-behavior guidance |
| DS-142 | littlewing session archival Stop hook (fail-open) + list/conversation CLI | designed (external tool) | references/littlewing.md | lives in flight-recorder repo |
| DS-143 | Handoff is indexing not trimming; winnow L2/L3 | designed (process) | references/handoff.md | out-of-core context |

## s-expression spec digest (design/13)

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

## Conflicts and vague items

- Hash scope excludes hierarchy/ordering/references though design/13 §1 says all four structures are part of the contract: default, keep v2 as written, and add an optional structure hash later.
- design/12 §9 cites "Design 13 §6" for hashing and "§7" for views; actual sections are §4.2 and §6: default, treat as stale cross-refs.
- Verification enum hyphen (s-expr `type-check`) vs underscore (JSON `type_check`); mapping table only strips colons: default, map hyphen<->underscore for enum values and field names (`expected-output`<->`expected_output`, `side-effects`<->`side_effects`).
- s-expr :maturity/:interface/:meta vs JSON contract_maturity/definition.*/top-level name,parties,blocking: default, JSON writer emits legacy contracts_spec field names; reader accepts both.
- Executor spec validator uses provider_task_id, consumer_task_ids, member_task_ids, boundary_contract_ids, maturity, fixtures_passed, stub_path; contracts/chunks specs use parties.provider, members, boundary_contracts, contract_maturity, stub.path: default, canonical = contracts/chunks spec names; accept executor aliases on read.
- Frozen fixture minimum: JSON >=1 any fixture (rule 7) vs s-expr >=1 happy + >=1 error (rule 4): default, enforce s-expr rule as error in enforced mode, warning otherwise.
- Validated mode fixture execution: contracts_spec says only human_review verified; resource manifest says fixtures run in chunk_verification as warnings: default, manifest wins (newer runtime config), run fixtures non-blocking.
- Executor contract validation requires fixtures for boundary contracts in all modes, contracts spec allows empty fixtures on provisional: default, warn not error for provisional.
- merge-into: grammar position unspecified: default, allow as a BINDING alternative inside `(refs ...)`.
- fixture-file: not in §2.1 grammar: default, accept as FIXTURE alternative; hash its loaded contents.
- :fixtures/:meta are variadic without list wrappers, making parsing context-dependent: default, reader collects items until next known contract-level keyword.
- Boolean literal: t/nil in examples, BOOL undefined: default, accept t/nil/true/false, write t/nil.
- :scope adds `derived` in s-expr while JSON scope is internal/boundary and scope itself is derived: default, treat `derived` as "not yet computed".
- Ratification record: rule 4 says provenance records ratification but provenance has no field for it: default, add optional `:ratified-by STR :ratified-at ISO8601`.
- Rule 5 method vs function rank and class->method only: default, method and function equal rank, both leaves.
- Rule 8 allows bindings inside a par group (data dependency between parallel steps): default, flag as warning.
- Gate conditions evaluated at construction time, but executor states change at runtime: default, evaluate once when DAG/ordering is built; re-evaluate on rebuild.
- Quality metric with zero contracts divides by zero: default, metric = 1.0 when no contracts.
- design/04 says activation threshold before building negative attestation, but seed already implements it: default, keep implemented.
- design/05 open question on .canvas vs design/08 §3.7 resolved (superset with lossy export): default, follow 08.
- Observed and gating: consumers may start against observed contracts but parallel_ready = all frozen; default, observed counts as not-frozen for parallel_ready, with an explicit opt-in flag to start.
- contract-promote (design/13) vs implemented promote-contract (rationale required): default, one command, `--via` plus required rationale.
- Wash pass-count vs token cost (design/11 §2.1 says linear, then superlinear): default, budget in cumulative billed tokens.
- design/11 WO-15 is not listed in routing table (WO-14 then WO-16): unknown item; flag.
