# taskdagger feature inventory: history, issues, siblings (HX)

Sources scanned: Swordsman/cbtdag issues/PRs #1-#32 (all PRs, no plain issues), cbtdag `origin/master` log (default branch is master, not main), sync_swords_plugin log for taskdagger paths, cbtdag `agenda/`, `design/12`, CLAUDE.md headings, tdag, tritdagger, prototypes-scratchpad `taskdagger-sexpr/report.md` and `sift/`.

| id | feature/proposal/bug | status | source | notes |
|---|---|---|---|---|
| HX-001 | S-expression DAG format (`.sexpr`) with lossless JSON bijection, canonical form | proposed (designed, unbuilt) | agenda/to-consider/sexpr-dag.md; design/13-contract-sexpr-spec.md; PR #31 | Moved back from done 2026-09-01: design done, CLI migration unbuilt |
| HX-002 | CLI s-expression front end: `load_dag` dispatches on suffix, stdlib reader, no Hy in shipped CLI | proposed | prototypes-scratchpad/taskdagger-sexpr/report.md "Proposed work order" | ~250 lines; reuse design_suite_check.py `_tokenize`/`_parse_sexprs` |
| HX-003 | `dag-to-sexpr` / `dag-from-sexpr` commands plus contract-level sexpr commands (design/13 §5.4) | proposed | same report step 5 | round-trip tests over every test_cli.py fixture; equal contract hashes |
| HX-004 | DAG envelope decision: generic mirror of dag.json vs project-contract-with-subcontracts (§5.2) | proposed (open decision) | same report step 3 | §5.2 truer to design ("ordering is the DAG"), generic is smaller |
| HX-005 | Executable DAG reading 1: macros generating similar tasks (authoring-time, e.g. dag.hy -> dag.sexpr) | proposed | sexpr-dag.md "Executable has three readings" | no trust boundary if run at authoring time |
| HX-006 | Executable DAG reading 2: DAG evaluates to a schedule (replaces scheduler) | idea | sexpr-dag.md | |
| HX-007 | Contracts as runnable predicates (would dissolve spec-only/validated/enforced axis) | proposed (parked: needs sandbox design first) | sexpr-dag.md cautions; report "Executable DAGs stay parked" | |
| HX-008 | Representation experiment: same DAG JSON vs sexpr, retrieval accuracy + tokens (Jev + LLM readers) | proposed (deferred) | design/12 §8 item B; report §5 | "after feature-complete" |
| HX-009 | Contract hash recipe v2 hashing hierarchy/ordering/refs or straight from sexpr text | proposed | design/13 §4.2; report §2 | v1 hashes stay identical across encodings |
| HX-010 | Contract hierarchy, ordering (Lambek), references/state transfer, row polymorphism | proposed (spec'd in design/12-13) | design/12 §2-4 | only interface structure exists in CLI |
| HX-011 | `observed` contract maturity + provenance + `promote-contract` (needs rationale) | done | design/12 §8 C; commit 7564f03 | |
| HX-012 | Brownfield extraction protocol (6 steps, observed contracts) | done | design/12 §8 D; commit 68d57cf | spectral clustering noted not committed (§7.4) |
| HX-013 | Normalize DAG field names at load (documented vs alias spellings), conflict exit, `schema-check [--json]` | done in plugin only | sync_swords_plugin b8abf39 | NOT in cbtdag master CLI; old CLI saw 0/41 contract ids on sift DAG. Env TASKDAGGER_ALLOW_SCHEMA_CONFLICT=1 |
| HX-014 | parallel-ready released only dep-complete tasks despite all boundary contracts frozen (contract-status 0/41) | bug (fixed by HX-013 in plugin) | report "Other findings"; sift/build/validation_report.md:157 | root cause was schema-name mismatch |
| HX-015 | chunk-ready waits for upstream verification regardless of `chunk_gate` | bug | report "Other findings" | contradicts WO-20 |
| HX-016 | `freeze-contract --explain` documented but rejected by CLI | bug | report "Other findings" | WO-01 claims it (PR #13) |
| HX-017 | CLI checks neither cycles nor artifact collisions (Phase 6 checks) | bug | report "Other findings" | sift builder had to do them itself |
| HX-018 | Contract hash uses `type_signature` even when `definition.signature` exists, contra recipe | bug | report "Other findings" | |
| HX-019 | contracts.md truncated mid-sentence at "When a contract's signature" | bug (doc) | report; sift validation_report.md:158 | likely 4.6a freeze requirement |
| HX-020 | SKILL.md reference table stray row; manifest.md repeated line; orchestrator.md split exit-gate sentence | bug (doc) | report "Other findings" | |
| HX-021 | orchestrator.md schema (per-edge contracts, single `to`, task_ids, maturity values, no tier) disagrees with contracts/chunks/state/CLI | bug | report; b8abf39 body | partially addressed by alias table |
| HX-022 | design_phase.md recommends splitting spec across files but checker reads one `spec_v<ver>.md` | bug | report "Other findings" | sift did split (design/spec/*.md) |
| HX-023 | design_phase.md says mission has no section numbers but checker needs numbered headings | bug | report "Other findings" | |
| HX-024 | Phase 0 checklist gap: no module-interfaces requirement | bug/proposal | sift/LIVE.md:71 | |
| HX-025 | Second-party review before contract freeze (options for who reviews) | proposed (open decision) | sift/LIVE.md:51 | |
| HX-026 | Hy reader quirks: `t12.b2.c1` read as attribute access, `arc3.1` LexException; pytest needs --assert=plain for .hy | bug (env) | report "Other findings" | matters if ids are Hy symbols; argues for in-house reader or string ids |
| HX-027 | Rename taskdagger-cli.py to importable `taskdagger_cli.py` | proposed | agenda/to-consider/rename-cli-importable.md; commit 41f5c20 | |
| HX-028 | Freeze/break symmetry, chunk rollup at init, tier filtering | done | PR #9 / 142e1d2 (WO-15) | regression-test |
| HX-029 | Freeze gate consistency validators (fixtures, S1-S3, dg-005 filter subset) | done | PR #13 / 9c04332 (WO-01) | --explain bug HX-016 |
| HX-030 | Contract hash recipe v1 pinned + chunk gate third branch in spec-only, configurable `chunk_gate` | done | PR #12 / cbd5bf9, d7e178b (WO-09, WO-20) | |
| HX-031 | External library contract verification before freeze (name, version, session) | done | PR #11 (WO-02) | |
| HX-032 | Worker loss durability, adversarial verification, integration gates completion, drone-pilot pattern | done | PR #10 (WO-06,12,16,18) | |
| HX-033 | Six-document design suite + structural companion (renamed from CHL) + design_suite_check | done | PR #6, #30 | checker names old `_chl_` files |
| HX-034 | Recursive black-box decomposition to axioms, prior art as contracts, sourcing conversation | done | PR #17 / c1f2896 (WO-17) | |
| HX-035 | Wash: one-shot default, `--multi-pass`, prewash, budget/scope/identity fixes | done | PR #14, #8, 799d31c | prewash redactions listed in agenda/to-consider/prewash-redactions.md (possible remerge) |
| HX-036 | multiedit full file-ops CLI; fail loudly on truncated reader output | done | PR #15, d651a79 | tooling bundled in skill/references |
| HX-037 | multiedit automatic hash tracking (`--check`, session hash file) | proposed | agenda/to-consider/multiedit-hash-tracking.md; 71a5525 | |
| HX-038 | nestsplit: header-tree-addressed markdown tool | proposed | agenda/to-consider/nestsplit.md | |
| HX-039 | Manifest system `.tdagger/manifest/` (executable Hy, per-file identity/purpose/connections/invariants) | proposed (todo P1, infra built) | agenda/todo/manifest-system.md; 17726af | overlaps modularity-and-file-index |
| HX-040 | Tracked index of every file + modularity principle | proposed | agenda/to-consider/modularity-and-file-index.md | |
| HX-041 | Cross-session knowledgebase of wash results and AARs to preempt problems | proposed (mechanism undecided) | agenda/to-consider/knowledgebase-mechanism.md | fallback `.after-action-reports/` exists |
| HX-042 | Context cache / session-bootstrap artifact per managed project (zero-exploration start) | proposed | PR #21; agenda/todo/dogfood-v2-design-suite.md | |
| HX-043 | Dogfood v2 on itself via brownfield Phase 0 | proposed (todo P1) | PR #22; agenda/todo/dogfood-v2-design-suite.md | |
| HX-044 | Work orders cite spec by section / companion node id | proposed | agenda/to-consider/work-order-spec-citations.md | wants Dragonglass evidence |
| HX-045 | Split each shipped doc into human vs agent content (AI-native artifacts) | proposed | agenda/to-consider/ai-native-artifacts.md | same principle as HX-001 |
| HX-046 | Repo-state convention + workspace setup check that bootstraps agenda from handoffs/git | proposed | agenda/to-consider/repo-state-convention.md | |
| HX-047 | Intent-driven orchestration (orchestrator emits intent declarations, never tool calls) | proposed | agenda/to-consider/intent-driven-orchestration.md | |
| HX-048 | Hook safety test suite (every settings.json hook exits 0 under hostile input) | proposed | agenda/to-consider/control-plane-safety.md; PR #24, #25 | from session-bricking incident |
| HX-049 | Token economics tooling; context window daemon; CW management architecture | idea | agenda/to-consider/token-economics-tooling.md, context-window-daemon.md, cw-management-architecture.md | dev-repo infra more than skill |
| HX-050 | Session history CLI (SQLite over JSONL + git); agenda_report generator | done (repo tooling) | PR #23/#25, PR #31 | UserPromptSubmit hook version rejected (bricked sessions) |
| HX-051 | Drone execution: timeout policy, likely no-timeout cause of hung drone | done (doc) | PR #32, 13cb02c | |
| HX-052 | Work orders record path, line range, grep anchor, short hash + UTC time | done (CLAUDE.md rule) | PR #7 | skill feature for work_order_template |
| HX-053 | Executor dry-run, skip, force-retry operational commands | idea-from-sibling (partly kept) | tdag/task_dag_executor_spec.md "OPERATIONAL COMMANDS" | `skip` kept in CLI; dry-run, force-retry absent from taskdagger refs |
| HX-054 | Partial completion handling + final run report | idea-from-sibling (dropped) | tdag executor spec "PARTIAL COMPLETION", "COMPLETION" | no match in skill/ |
| HX-055 | Task selection strategies incl. resource-aware; verification strategy selection | idea-from-sibling (dropped) | tdag executor spec | |
| HX-056 | Human task queue / human-input protocol states | idea-from-sibling (partly kept) | tdag executor spec "HUMAN-IN-THE-LOOP" | human gates survive in manifest.md/state.md |
| HX-057 | Claude Code invocation patterns doc (how to call agent per task) | idea-from-sibling (dropped) | tdag/claude_code_invocation_patterns.md | |
| HX-058 | Canonical serializer + full SHA-256 identity of DAG/contract source | idea-from-sibling | tritdagger/tritdagger/sexpr.py `dumps`, `canonical_hash` | see section below |
| HX-059 | Typed blueprint loader collecting all errors, cycle detection, spec-commit binding | idea-from-sibling | tritdagger/tritdagger/blueprint.py `load_blueprint` | fixes HX-017 |
| HX-060 | Generated, byte-checked markdown projections from sexpr sources (`render-docs --check`) | idea-from-sibling | tritdagger README, D1 | |
| HX-061 | Evidence never derived from intent: passed/verified only via evidence events | idea-from-sibling | tritdagger design/decisions.sexp D5, D7 | maps to verify/complete commands |
| HX-062 | grokdagger: inverse tool extracting contract profiles bottom-up from code | idea | sift/LIVE.md:70; report "Relevance to grokdagger" | same grammar both directions |
| HX-063 | Visual briefs: reports as data rendered by one player | idea | sift/LIVE.md:69 | out of skill scope likely |

## tritdagger ideas for the s-expression format

- Non-evaluating parser: symbols and strings stay distinct; S-expressions are data, never evaluated (sexpr.py `parse`, AGENTS.md). Answers sexpr-dag.md's sandbox caution for the format layer.
- Canonical serializer `dumps`: layout-independent, single spaces, fixed escapes (`\\ \" \n \r \t`), refuses other control characters with SerializationError rather than inventing escapes. Use as the taskdagger canonical form for design/13.
- Identity = SHA-256 of canonical UTF-8 bytes, full digest stored; display truncation never changes identity (D8). Basis for a hash recipe v2 straight from sexpr text (HX-009).
- Explicit node identifiers express DAG sharing; nesting alone is not graph semantics (D1). Fits the "generic envelope" option: `(nodes (node (id "x") (contract "c") (deps "a" "b")))`.
- Typed loader with field maps: required/allowed field sets per form, one-text fields, identifier regex, duplicate-id detection, unknown contract and unknown dependency references, all errors collected and raised together (`BlueprintError(list)`). Replaces string-convention references with checked ones.
- Cycle detection in the loader (`_check_cycles`), closing the CLI gap HX-017.
- Schema tag (`(schema "tritdagger.blueprint/v0")`) checked on load; spec-commit field binds a DAG to the full git commit of the spec it was derived from.
- Contract form carries input, output, invariants, side-effects, fixtures `(happy ...)`/`(error ...)`, acceptance version + required-evidence, maturity. Frozen contracts must declare both happy and error fixtures (mirrors WO-01 fixture gate).
- Markdown is a generated read-only projection of sexpr sources, with a freshness check that fails if bytes differ (`render-docs --check`). Applies to taskdagger design suite and could make dag.json itself a projection.
- Contract or acceptance change requires a new blueprint generation and release review; decisions ledger forbids silent edits (new dated entry supersedes).
- Stdlib-only Python 3.11 kernel (D10), consistent with "no Hy in shipped CLI".
- Fail-closed verdict model (accept/reject/unknown/checker-error distinct) is the natural runtime for parked "contracts as runnable predicates" (HX-007).

## tdag features dropped

- CLI command set fully carried over (status, artifacts, blocked, complete, dependents, deps, fail, hints, index, init, libs, note, queues, ready, skip, start, structure, task, tasks all exist in taskdagger-cli.py).
- Resource manifest topics (rate limits, human gates, secrets, health checks, notifications, environment profiles, override hierarchy) survive in references/manifest.md.
- Dropped or not found in skill/: executor dry-run mode; force-retry command; partial completion detection/handling; final run report; task selection strategies (sequential/parallel/resource-aware) as a documented choice; acceptance-criteria verification strategy selection; human task queue and human task states; `task-dag plan`/`doctor`/`run` style top-level commands; Claude Code invocation patterns doc (surgical per-task context extraction guidance, BAD vs GOOD examples); external service pre-execution health check loop as executor behavior (only in manifest spec).
