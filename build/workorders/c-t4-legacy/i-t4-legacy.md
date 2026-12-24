# Work Order: i-t4-legacy

Generated: suite 63a295f467619c3b

## Contract Hash
Full: c227dbca9ee1c2953566ba81fb1de4f8af4098c32ec96566c5462ca434574a16
Short: c227dbca9ee1c295
Archive: not consulted; build from scratch.

## Task
- ID: `i-t4-legacy`
- Kind: integration
- Description: Integration over real files: the sift dag.json converts to .tdg text and back byte-identically under canonical JSON, loads with no errors, normalises to the HX-013 counts, and a migrated tdag sample round-trips and loads clean.
- Artifacts: tests/t4/test_legacy_integration.py, tests/adapters/t4_legacy.hy
- Yours to create or modify: tests/t4/test_legacy_integration.py, tests/adapters/t4_legacy.hy, tests/data/t4/dragonglass/frozen-contracts.json
- Shared, read only (an earlier task creates them; if one is absent when you need it, report STUCK): tests/data/t4/sift-dag.json, tests/data/t4/tdag-sample.json
- Chunk: `c-t4-legacy`

## Acceptance Criteria
Run every command from the project folder, the folder that holds design/.
1. Every fixture passes: `taskdagger --suite design contract-validate ID` reports every fixture ok for each of i-t4-legacy.
2. The tests at tests/t4/test_legacy_integration.py pass, run with the test command the Semantic Conventions give; they include every fixture above plus tests of your own.
3. You do not edit design/: `taskdagger --suite design expand --check` and `taskdagger --suite design lint` still report no errors.
4. Your code uses only the contracts listed under Dependency Contracts and Referenced Contracts, the standard library and what the Semantic Conventions allow.
5. You create or modify only the paths listed as yours under Task.

## Mode
validated: every fixture of the contracts above must pass before you report done.

## Contract
Frozen. Implement exactly these; they are the whole specification.

```lisp
(contract i-t4-legacy
  :level function
  :maturity frozen
  :for (wt-bridge)
  :interface (interface
               :description "Integration over real files: the sift dag.json converts to .tdg text and back byte-identically under canonical JSON, loads with no errors, normalises to the HX-013 counts, and a migrated tdag sample round-trips and loads clean."
               :side-effects (reads-files)
               :entry "tests.adapters.t4_legacy:integration")
  :fixtures ((fixture "sift round trip through text" :input (:check "roundtrip" :path "tests/data/t4/sift-dag.json") :expected-output true :notes "json-to-tree, write-canonical to a .tdg text, read-text and load-texts, tree-to-json; compare canonical JSON with the file's. sift-dag.json is a verbatim copy of prototypes-scratchpad/sift/build/dag.json") (fixture "sift normalised then bridged"
                                                                                                                                                                                                                                                                                                                                                                   :input (:check "normalised-roundtrip"
                                                                                                                                                                                                                                                                                                                                                                            :path "tests/data/t4/sift-dag.json")
                                                                                                                                                                                                                                                                                                                                                                   :expected-output true
                                                                                                                                                                                                                                                                                                                                                                   :notes "normalise, then the same round trip on the normalised dict")
              (fixture "migrated sample round trip"
                :input (:check "migrate-roundtrip" :path "tests/data/t4/tdag-sample.json")
                :expected-output true
                :notes "migrate-to-json, then the round trip; also asserts load-texts gives no error diagnostics")
              (fixture "json contract hashes as its bridge form"
                :input (:check "hash-pair" :path "tests/data/t4/sift-dag.json")
                :expected-output true
                :notes "adapter: for every contract object in the file, c-hashing hash-input-from-json with to-form = bridge contract-to-form equals hash-input-from-form of the converted form, and hash-v2 of both match (dc-hash-encoding)")
              (fixture "dragonglass frozen 29 not falsely rejected"
                :input (:check "freeze-no-false-reject"
                         :path "tests/data/t4/dragonglass/frozen-contracts.json")
                :expected-output ()
                :notes "adapter imports the 29 contract objects via c-bridge contract-to-form, runs every c-freeze-fields and c-freeze-context check on each with no evidence and no registry, and returns error-severity codes in C210-C297, excluding the evidence and review codes C270, C271, C280, C281; expected none (dc-t2c-dragonglass, F-contracts-10)")
              (fixture "unknown check"
                :input (:check "nope" :path "tests/data/t4/sift-dag.json")
                :expected-error KeyError))
  :task (task
          :kind integration
          :test-path "tests/t4/test_legacy_integration.py"
          :artifacts ("tests/t4/test_legacy_integration.py" "tests/adapters/t4_legacy.hy")))
```

## Dependency Contracts
- `c-archive`: provider task `c-archive`, status frozen
  - artifacts: src/taskdagger/archive.hy, tests/adapters/archive.hy
  - signature: (-> (bundle :archive Str :contract Form) (bundle :lookup Lookup))
  - `f-archive-save`: archive-save(archive: str, model: Model, contract-id: str, evidence: list[Evidence], conventions: list[str] = (), work-order: str = '', implementation-ref: str = '', executor-authored: bool = False, force: bool = False, now: str = utc-now()) -> str short hash; entry tests.adapters.archive:archive-save-files
  - `f-archive-lookup`: archive-lookup(archive: str, model: Model, contract-id: str, conventions: list[str] = ()) -> Lookup(verdict: str, short-hash: str|None, matched: list[str]); entry tests.adapters.archive:archive-lookup-verdict
  - `f-archive-list`: archive-list(archive: str) -> list[dict] of {id short-hash saved-at}, sorted by id; entry tests.adapters.archive:archive-list-ids
  - `f-archive-info`: archive-info(archive: str, short-hash: str) -> dict, the fields of entry.tdg; entry tests.adapters.archive:archive-info-id
  - `f-archive-reindex`: archive-reindex(archive: str) -> int, entries indexed; rewrites index.tdg atomically; entry tests.adapters.archive:archive-reindex-check
  - `f-verify-hashes`: verify-hashes(archive: str) -> list[Diagnostic], one per bad entry, sorted by subject; the CLI exits nonzero when any is an error; entry tests.adapters.archive:archive-verify
  - `f-replay-report`: replay-report(archive: str, model: Model, plan: Plan) -> list[dict] {task verdict verify-chunk} in plan task order; entry tests.adapters.archive:archive-replay-report
  - `f-archive-fulfill`: archive-fulfill(archive: str, model: Model, contract-id: str, worker: callable, now: str = utc-now()) -> Fulfillment(contract, status, short-hash, source-short, evidence, worker-calls); status is reused-exact, reused-tested, built-tested, or failed; entry tests.adapters.archive:archive-fulfill-scenario
  - `f-archive-adoptions`: archive-adoptions(archive: str, contract-id: str|None = None) -> list[dict], all adoption records or only those for contract-id; a missing file returns an empty list; entry tests.adapters.archive:archive-adoption-contracts
  - `f-record-adoption`: record-adoption(archive: str, model: Model, contract-id: str, fulfillment-short: str, candidate: str, evidence: list[Evidence], now: str) -> dict; atomically writes the canonical adoption mapping without modifying the source entry; entry tests.adapters.archive:record-adoption-check
- `c-manifest`: provider task `c-manifest`, status frozen
  - artifacts: src/taskdagger/manifest.hy, tests/adapters/manifest.hy
  - signature: (-> (bundle :root Str :profile StrOrNil :cli Dict) (bundle :manifest Dict :diagnostics DiagList))
  - `f-defaults`: defaults() -> Manifest (a fresh dict each call); entry tests.adapters.manifest:manifest-defaults-pick
  - `f-get-setting`: get-setting(manifest: dict, key: str) -> value at the dotted key path; KeyError for an unknown key; entry tests.adapters.manifest:manifest-get-setting
  - `f-records-path`: records-path(root: str, value: str) -> str, ROOT-relative; entry taskdagger.manifest:records-path
  - `f-merge-layers`: merge-layers(layers: list[dict]) -> dict; never mutates its inputs; entry taskdagger.manifest:merge-layers
  - `f-load-manifest`: load-manifest(root: str, profile: str|None = None, cli: dict|None = None) -> tuple[Manifest, list[Diagnostic]]; entry tests.adapters.manifest:manifest-load-retry
  - `f-validate-manifest`: validate-manifest(manifest: dict) -> list[Diagnostic]; entry tests.adapters.manifest:manifest-validate-over-defaults
  - `f-task-settings`: task-settings(manifest: dict, task-id: str, cli: dict|None = None) -> dict, after matching task-overrides in order and then cli. Keys: readiness <- readiness, retry-max <- retry.max, wash <- wash.worker, drone <- false unless overridden, drone-provider <- drone.default-provider, drone-max-rounds <- that provider's max-rounds or nil, mode <- enforcement.per-contract[id] else enforcement.mode; task-overrides :settings use these same flat keys.; entry tests.adapters.manifest:manifest-task-settings
  - `f-human-gates`: human-gates(manifest: dict, task-ids: list[str]) -> list[str], sorted ids matching any gate pattern; entry tests.adapters.manifest:manifest-human-gates
  - `f-check-file-index`: check-file-index(manifest: dict, root: str) -> list[Diagnostic]; () when file-index is disabled; entry tests.adapters.manifest:manifest-file-index
- `c-migrate`: provider task `c-migrate`, status frozen
  - artifacts: src/taskdagger/migrate.hy, tests/adapters/migrate.hy
  - signature: (-> (bundle :tdag Dict) (bundle :forms NodeList :report Dict :diagnostics DiagList))
  - `f-migrate-to-json`: migrate-to-json(tdag: dict) -> tuple[dict|None, dict|None, list[Diagnostic]]  (taskdagger dag, report, diagnostics); entry tests.adapters.migrate:migrate-report
  - `f-migrate-tdag`: migrate-tdag(tdag: dict) -> tuple[list[SList], dict|None, list[Diagnostic]] = json-to-tree of migrate-to-json's dag; diagnostics of both concatenated; entry tests.adapters.migrate:migrate-heads
- `c-state`: provider task `c-state`, status frozen
  - artifacts: src/taskdagger/state.hy, tests/adapters/state.hy
  - signature: (-> (bundle :state Dict :event Dict :plan Plan :now Str) (bundle :state Dict :diagnostics DiagList))
  - `f-new-state`: new-state(plan: Plan, model: Model, manifest: dict|None = None, now: str = utc-now(), ready-fn = ready-tasks (called as ready-fn(plan, state))) -> dict; entry tests.adapters.state:state-new-summary
  - `f-apply-event`: apply-event(state: dict, event: dict, plan: Plan, model: Model, now: str = utc-now(), ready-fn = ready-tasks (called as ready-fn(plan, state))) -> tuple[dict, list[Diagnostic]]; entry tests.adapters.state:state-run-events
  - `f-chunk-events`: apply-event as above, observed through chunk statuses; entry tests.adapters.state:state-run-events-chunks
  - `f-newly-ready`: newly-ready(before: dict, after: dict) -> list[str], sorted ids ready in after and not ready in before (BG-003); entry tests.adapters.state:state-newly-ready
  - `f-visible-outputs`: visible-outputs(state: dict) -> list[str], sorted task ids whose chunk is verified (or that have no chunk) and that are completed; entry tests.adapters.state:state-visible-outputs
  - `f-verify-state`: verify-state(state: dict, plan: Plan) -> list[Diagnostic]; entry tests.adapters.state:state-verify-file
  - `f-resume`: resume(state: dict, now: str = utc-now()) -> dict; every in_progress task becomes ready, attempts unchanged, dispatch cleared, one resume event appended; entry tests.adapters.state:state-resume-task
  - `f-reconcile`: reconcile(state: dict, live-workers: list[str], now: str) -> list[Diagnostic]; entry tests.adapters.state:state-reconcile
  - `f-preflight`: preflight(plan: Plan, state: dict|None, manifest: dict, root: str) -> list[Diagnostic]; boundary checks per chunk in plan order, then fixture evidence per contract in id order, then stubs; state None gives exactly one S040 (subject "state") and no other check; entry tests.adapters.state:state-preflight
  - `f-replay-events`: replay-events(plan: Plan, model: Model, events: list[dict], manifest: dict|None = None, created-at: str) -> tuple[dict, list[Diagnostic]]; equals folding apply-event over new-state, each event applied at its recorded at; entry tests.adapters.state:state-replay-same
- `c-store`: provider task `c-store`, status frozen
  - artifacts: src/taskdagger/store.hy, tests/adapters/store.hy
  - signature: (-> (bundle :root Str :state Dict :expected-revision IntOrNil) (bundle :revision Int))
  - `f-init-layout`: init-layout(root: str) -> dict[str, str] of name -> root-relative path; creates missing directories, idempotent; entry tests.adapters.store:store-init-dirs
  - `f-save-state`: save-state(root: str, state: dict, expected-revision: int|None) -> int; entry tests.adapters.store:store-save-sequence
  - `f-load-state`: load-state(root: str) -> dict; entry tests.adapters.store:store-load
  - `f-append-checkpoint`: append-checkpoint(root: str, revision: int, event: dict, now: str = utc-now()) -> int, the line count after appending; entry tests.adapters.store:store-checkpoints
- `i-t3-exec`: provider task `i-t3-exec`, status frozen
  - artifacts: tests/t3/test_exec_integration.py, tests/adapters/t3_exec.hy
  - signature: (no signature)

## Referenced Contracts
### c-aliases

- Owner: `c-aliases`, artifacts src/taskdagger/aliases.hy, tests/adapters/aliases.hy
- Signature: (-> (bundle :dag Dict :allow-conflict Bool) (bundle :dag Dict :diagnostics DiagList))
- Invariant: Alias table, rows in this order, canonical <- aliases. task: contract_ids <- order-preserving union of contract_ids, metadata.contracts.provides, metadata.contracts.requires (metadata.contracts is kept, it carries the provides/requires split); chunk_id <- metadata.chunk_id. chunk: members <- member_task_ids, task_ids; boundary_contracts <- boundary_contract_ids. contract: contract_maturity <- maturity; parties.provider <- from (scalar, or first of a list); parties.consumers <- to (a scalar becomes a one-item list); definition.signature <- type_signature; definition.invariants <- invariants; definition.side_effects <- side_effects.
- Invariant: Maturity values renegotiating and violated become broken (orchestrator.md shape, HX-021); observed, provisional, frozen, broken pass; any other value is U004.
- Invariant: Output is canonical only: alias keys are removed after mapping, canonical keys hold the chosen value. The input is never mutated.
- Invariant: Conflict: two spellings both non-empty with different values. The canonical spelling wins. Without allow-conflict it is U001 error; with allow-conflict U001 warning. Deliberate deviation from the plugin (b8abf39), which preferred frozen for maturity: freezing on a disputed value would unlock parallel work on disputed data.
- Invariant: allow-conflict is a parameter; only the CLI reads TASKDAGGER_ALLOW_SCHEMA_CONFLICT=1 and passes it in. This module never reads the environment.
- Invariant: Empty values (None, "", [], {}) never conflict and never count as a source.
- Invariant: Diagnostics in table order per entity, entities in file order (tasks, chunks, contracts). Subject is 'ENTITY ID FIELD', e.g. 'contract c parties.provider'.
- Invariant: Codes: U001 conflicting spellings; U002 info, an alias supplied the canonical value; U003 warning, maturity renegotiating or violated mapped to broken (replaces U002 for that field); U004 error, unknown maturity value (left unchanged); U005 error, a field that must be a list or object has another JSON type (left unchanged).
- Invariant: schema-check counts, for HX-013: tasks; tasks with non-empty contract_ids before and after normalise; contract-ready tasks before and after, where contract-ready = non-empty contract_ids and every id in metadata.contracts.requires names a contract whose contract_maturity is frozen; per-row mapped counts (entities where U002 or U003 fired), keys 'ENTITY/FIELD' e.g. task/chunk_id; conflict count.
- Invariant: Canonical contract shape (contracts.md, F-vocab-12): required id, name, type in interface|schema|behavioral, parties{provider, consumers}, definition{description, signature unless type is behavioral, side_effects}, contract_maturity in observed|provisional|frozen|broken; optional scope in internal|boundary, fixtures, stub{path, language}, provenance, verification_strategy in type_check|schema_validation|test_assertion|human_review, blocking, contract_hash, verification_history, libraries. side_effects must be non-empty; no side effects is written ["none"]. Each fixture: label and input required, exactly one of expected_output and expected_error, optional auto_generated and notes.
- Invariant: check-contract-json codes: U010 required field missing, U011 side_effects empty, U012 fixture without label or input, U013 fixture with both or neither expectation, U014 enum value outside its set. Subject 'contract ID FIELD' or 'contract ID fixtures[N]' (0-based).
  - `f-normalise`: normalise(dag: dict, allow-conflict: bool = False) -> tuple[dict, list[Diagnostic]]; entry tests.adapters.aliases:normalise-json
  - `f-schema-check`: schema-check(dag: dict, allow-conflict: bool = False) -> SchemaReport(tasks: int, with-contract-ids: tuple[int, int], contract-ready: tuple[int, int], mapped: dict[str, int], conflicts: int, diagnostics: list[Diagnostic]); pairs are (before, after); entry tests.adapters.aliases:schema-check-summary
  - `f-check-contract-json`: check-contract-json(contract: dict) -> list[Diagnostic]; run on a normalised contract; entry tests.adapters.aliases:check-contract-json-text

### c-bridge

- Owner: `c-bridge`, artifacts src/taskdagger/bridge.hy, tests/adapters/bridge.hy
- Signature: (-> (bundle :dag Dict) (bundle :forms NodeList :diagnostics DiagList))
- Invariant: tree-to-json exports every plan dependency of a task (ordering-derived and bind edges, from c-plan derive-plan when the model has an ordering) into dependencies, every non-task function contract with its fixtures and maturity into contracts, and a task's kind into metadata.kind; json-to-tree restores them, so to-sexpr(from-sexpr(S)) yields the same plan (task ids, deps, kinds, chunks) and the same contracts, fixtures and maturity.
- Invariant: Round trip: for every dict d with no B003/B004 error, canonical-json(tree-to-json(model-of(json-to-tree(d)))) == canonical-json(d), byte for byte. Legacy JSON with no new fields therefore round-trips identically.
- Invariant: Form order emitted: suite, project contract, chunk contracts, legacy contracts, task contracts, each list in JSON order; tree-to-json rebuilds each JSON array in form order.
- Invariant: DAG object: epic.id -> (suite ID) ["legacy" when absent, recorded in $absent]; epic.title -> suite :title; suite :version "legacy", :status draft are synthesised. Project contract id is the string "project:" + suite id, :level project, :maturity provisional; :hierarchy (contains CHUNK-IDS... then ids of tasks in no chunk's members); :references holds one (bind (from DEP :port done) (to TASK :port done)) per task dependency, tasks in order, dependencies in order.
- Invariant: chunk -> (contract ID :level module :maturity provisional): members -> :hierarchy (contains ...); name -> meta :name.
- Invariant: contract -> (contract ID :level function, no :task): type -> :type; contract_maturity -> :maturity; name, scope, blocking, contract_hash -> meta :name :scope :blocking :hash; parties{provider, consumers} -> meta (parties ...); definition.description/signature/invariants/side_effects -> interface :description :signature :invariants :side-effects; fixtures -> (fixture LABEL :input :expected-output :expected-error :notes :auto-generated); verification_strategy -> :verification; stub{path, language} -> (stub ...); provenance{source_file, commit, extractor, extracted_at, confidence, ratified_by, ratified_at, ratification} -> (provenance ...).
- Invariant: task -> (contract ID :level function :maturity provisional :task (task :kind build :test-path TP :artifacts OA)): description -> interface :description; name -> meta :name; output_artifacts -> :artifacts; test_path -> :test-path ("" when absent). dependencies -> project binds.
- Invariant: Hyphen/underscore table, exact: keys expected_output<->:expected-output, expected_error<->:expected-error, auto_generated<->:auto-generated, side_effects<->:side-effects, source_file<->:source-file, extracted_at<->:extracted-at, ratified_by<->:ratified-by, ratified_at<->:ratified-at, test_path<->:test-path; renamed keys contract_maturity<->:maturity, contract_hash<->:hash, verification_strategy<->:verification, output_artifacts<->:artifacts; enum values type_check<->type-check, schema_validation<->schema-validation, test_assertion<->test-assertion, human_review<->human-review. No other name changes.
- Invariant: Values in sexpr-typed slots (signature, fixture input and expectations): a JSON string becomes Str; any other JSON value becomes (json "CANONICAL-JSON"). In typed slots: str->Str, int->Int, true/false->true/false, ids stay Str. A typed slot whose JSON value has the wrong type is not mapped (B001).
- Invariant: Unmapped data: every key of a JSON object that the tables above do not map, and every mapped key whose value cannot be mapped, goes into that form's meta :legacy as canonical JSON of the remainder object. Top-level DAG keys other than epic.id, epic.title, tasks, chunks, contracts (epic's other keys under "epic", queues, edges, metadata, anything unknown) go into the project contract's :legacy. A fixtures list maps only if every item has only known keys, else the whole list stays in :legacy.
- Invariant: Synthesised values: a mapped key absent from the source but required by the vocabulary is synthesised and its JSON key name listed in the remainder under "$absent" (sorted); tree-to-json drops it. The list keys dependencies, members and output_artifacts are listed in $absent too when absent, because their empty and absent forms differ; other keys the vocabulary does not require are simply omitted.
- Invariant: Codes: B001 warning, value not mappable, kept in :legacy (subject 'KIND ID KEY'); B002 warning, maturity not in the enum, kept in :legacy, :maturity provisional synthesised; B003 error, id shared by two of tasks/chunks/contracts or equal to the project id; B004 error, object without a string id (subject 'tasks[N]' etc.).
- Invariant: BridgeError(code) raised for unusable input: B010 top level not an object (read-json, json-to-tree), or tasks missing or not a list (json-to-tree); B011 tree-to-json met a :legacy string that is not a JSON object; B012 tree-to-json found no project-level contract.
- Invariant: A legacy DAG with no contracts or chunks (plain tdag shape) gives suite, project and task forms only, and round-trips (F-bridge-05).
- Invariant: contract-to-form(contract) maps one legacy contract object to its (contract ...) form by exactly the contract rules json-to-tree uses (same tables, :legacy remainder and codes); json-to-tree uses it for every contracts entry, and c-hashing hash-input-from-json uses it (dc-hash-encoding).
- Invariant: read-json(path) is the one JSON reader (dc-json-ban): it returns the UTF-8 JSON object at PATH unchanged, with no alias normalise and no mapping; BridgeError B010 when the top level is not an object, JSONDecodeError for invalid text, FileNotFoundError when PATH is absent. load-json-forms reads through it, and command handlers that need the legacy dict itself (schema-check, migrate) read it here, never with their own JSON reader.
- Invariant: load-json-forms is the CLI legacy path's reader; its forms go to c-loader load-forms (dc-loader-forms). c-loader never calls the bridge.
- Invariant: LEGACY-ERRORS = (BridgeError, JSONDecodeError) names every exception that means unusable legacy input from read-json or load-json-forms (dc-reneg-build6); a caller catches it to report a user error without naming JSON itself, because the bridge is the one place that knows JSON (dc-json-ban).
- Invariant: Ids containing characters outside symbol chars (e.g. project:e, edge:a:b) are written as strings; c-model compares Sym and Str ids by text.
- Invariant: tree-to-json works on any model, native suites included: native contracts with :task become tasks, other function contracts become contracts, module contracts become chunks.
- Invariant: Native carrier (dc-fix6-D, r6d-11): every field of a native task, chunk or contract that the tables do not map (and every unmapped :interface or :task subfield, keyed interface.K or task.K, and :level or :maturity where they differ from what json-to-tree gives that kind) goes under the entity's JSON key taskdagger, each value a string or {"$sexpr": TEXT}; the project's id (when not project:SUITE-ID) and unmapped fields, and the suite's fields but :title and :contains, go under the DAG's taskdagger object (id, project, suite). json-to-tree puts them back, and a carried project :ordering replaces the binds it would make from dependencies. So tdg -> dag.json -> tdg keeps every contract's fields and replay key (hash-v2); legacy JSON has no such key, so its round trip is unchanged.
- Invariant: legacy-object?(node) is true for the bridge's (json TEXT) carrier whose TEXT parses as a JSON object, false for any other node or malformed text. It is the predicate callers inject into the freeze checks (check-fixture-form, freeze-check) when checking bridged legacy contracts, so JSON is read only here (dc-json-ban, dc-tier-direction).
  - `f-json-to-tree`: json-to-tree(dag: dict) -> tuple[list[SList], list[Diagnostic]]; entry tests.adapters.bridge:bridge-heads
  - `f-contract-to-form`: contract-to-form(contract: dict) -> tuple[SList, list[Diagnostic]]; entry tests.adapters.bridge:bridge-contract-form
  - `f-tree-to-json`: tree-to-json(model: Model) -> dict; entry tests.adapters.bridge:bridge-roundtrip
  - `f-read-json`: read-json(path: str) -> dict; the UTF-8 JSON object at PATH, unchanged; entry tests.adapters.bridge:read-json-summary
  - `f-load-json-forms`: load-json-forms(path: str, allow-conflict: bool = False) -> tuple[list[SList], list[Diagnostic]]; reads UTF-8 JSON, runs c-aliases normalise (diagnostics kept), then json-to-tree; the loader's entry for *.json (F-bridge-02); entry tests.adapters.bridge:load-json-codes
  - `f-legacy-object`: legacy-object?(node: Node) -> bool; entry tests.adapters.bridge:legacy-object-of

### c-expand

- Owner: `c-expand`, artifacts src/taskdagger/expand.hy, tests/adapters/expand.hy
- Signature: (-> (bundle :model Model) (bundle :expansion Expansion :diagnostics DiagList))
- Invariant: collect-macros(model) -> (MacroTable, diagnostics): every (macro ...) form reached from the root, in load order. X004 duplicate macro name (subject = name; the later one dropped); X003 a macro takes a base head.
- Invariant: expand-tree(model, macros, generators=()) -> Expansion(forms: tuple of (id, Node), outputs: dict path -> str, diagnostics): each reached form is expanded with Hy's macroexpand until its head is a base head. X005 when the final head is not a base head (subject = head). The expansion stack is carried into nested calls, so it holds every call being expanded, outer ones included (dc-fix6-A). X002 (subject = macro name, pos = the call) when a call's canonical text is already on the stack (a cycle), when an earlier call of the same macro on the stack is homeomorphically embedded in the new call (an expansion that only grows: by Kruskal's tree theorem every endless expansion reaches such a pair, so termination rests on no chosen count; atoms embed by equality, a non-negative Int in any Int at least as large), or when the host raises RecursionError; never a RecursionError, a hang or an exception without a code. X008 (error, subject = macro name, pos = the call) when a project macro raises while expanding (wrong arity, an error in its body); that form is dropped and every other form still expands.
- Invariant: Forms a project macro call makes are checked like source forms (dc-fix6-A): each made top-level form is checked with c-vocab check-form (V codes) and the expanded forms are checked for duplicate ids and terms (M001, M002) where a made form is involved; each such diagnostic carries the call's position. Base forms were checked by the loader already and are not reported twice.
- Invariant: Maturity comes from the freeze record, never from source (dc-fix6-A, S1). With a RECORD (c-tree freeze-record) every expanded contract gets :maturity stamped: no entry -> provisional (observed when the source says observed: that is an extraction claim, not a gate outcome); an entry with :broken -> broken; an entry whose :content differs from content-digest of the expanded contract -> broken (edited after its freeze, S2); else frozen. The stamp replaces a source :maturity token in place, else is inserted after :level's value, else after the id. A source :maturity of frozen or broken is X009 (error, subject = the contract id) and is ignored: only freeze-contract and renegotiation write gate outcomes, in the record. A source :maturity provisional equals the default and gives nothing. content-digest(node) = SHA-256 hex of write-canonical of the expanded contract without :maturity: the whole contract as the spec states it.
- Invariant: Outputs come from expanded base forms only. expand-tree itself writes EXP/FILE.tdg: write-canonical of each expanded contract, one form per line, grouped by the source file that held the call, FILE being that source file's name. Generators are injected by the caller as an ordered tuple (dc-tier-direction); c-expand runs them in the order given. After the core expansion each generator runs over the expanded model and adds outputs keyed by root-relative path, inside or outside EXP (work orders and views live where the root's :outputs rows say). A generator that writes a path already produced raises ExpandError X006. Every generated file of a suite is an expansion output: there is no second pipeline.
- Invariant: EXP is the root's (expansion :dir D), default "expanded". Files under EXP are never authored: the expansion lint fails on any byte that differs from re-expansion. Comments and layout in source never reach outputs; each .tdg output starts ';; generated by taskdagger expand from suite DIGEST; do not edit', each .md output starts '<!-- generated by taskdagger from suite DIGEST; do not edit -->'.
- Invariant: expand-tree(model, macros, generators=(), record=None) stamps with RECORD when given; without one maturity is left as the source states it (in-memory models, which have no record). expansion-dir(model) is EXP, or the default when the declared dir is one c-tree reports M012 for, so output never lands on source. suite-digest(model) = first 16 hex of SHA-256 over write-source of each top-level source form joined by newlines: a macro body using Hy brackets digests, never raises (dc-fix6-A).
- Invariant: expansion-digest(expansion) = SHA-256 hex of every output joined in sorted path order as PATH, NUL, TEXT, NUL. contract-digest(expansion, id, hasher) = hasher(node) for the expanded contract node with that id (KeyError for an unknown id). The hasher is injected (dc-tier-direction): callers pass the hash recipe they freeze with (recipe v2); c-expand imports nothing from t2. A freeze hashes expanded output, never source text.
- Invariant: expanded output is canonical; a Code node left in an expanded form is X007 (error, subject = the form id).
- Invariant: A tree without macro definitions expands every base form to its canonical record, so a suite written only in base forms is valid as is; project macros are how a project gets terse shorthand (F-out-21).
- Invariant: A suite's contracts may be written as project macro calls in source files, with the contract files becoming the expansion dir EXP, generated and checked; c-expand treats such a suite like any other.
- Invariant: expanded(model, record=None) -> (Model, Expansion|None) is the model every consumer reads (dc-reneg-build6): macro definitions are dropped and each macro call is replaced by its expanded base forms, kept in the file that held the call; base forms stay as they are; with a RECORD every contract's maturity is stamped. With no project macro and no record the model is returned unchanged and the expansion is None. load-expanded(root, vocab=None) -> (Model, diagnostics) is c-loader load-suite followed by expanded with the root's freeze record; its diagnostics are the load diagnostics, then the record's M013, then collect-macros' X003 and X004, then the expansion's diagnostics (X002, X005, X007, X008, X009, and V, M001, M002 of made forms); FileNotFoundError when ROOT is missing. Every reader of contracts or of the tree for derived output loads through load-expanded: the CLI handlers (load-model), views, docs, the plan, readiness, stubs, work orders and every adapter that loads a suite for its contracts. c-loader stays the source reader and the expansion lint expands from source.
- Invariant: Test suite tests/data/t1/macro-contracts holds contracts only as project macro calls: suite.tdg (header :contains ("macros.tdg" "calls.tdg") :views ((view "P.md" :render plan-summary))); macros.tdg defines the macros project, tier and leaf; calls.tdg holds only calls: (project mc-p (c-m)), (tier c-m (f-a f-b)), (leaf f-a ...) and (leaf f-b ...); each leaf is a function contract with :entry tests.adapters.fixtures:add2, one fixture (:a 1 :b 2) -> 3 and a build task. Later units load it to show that they see contracts that exist only as macro calls.
  - `f-collect-macros`: collect-macros(model: Model) -> tuple[MacroTable, list[Diagnostic]]; entry tests.adapters.expand:macro-names
  - `f-expand-tree`: expand-tree(model: Model, macros: MacroTable, generators: tuple = ()) -> Expansion; entry tests.adapters.expand:expand-summary
  - `f-expansion-digest`: expansion-digest(expansion: Expansion) -> str; entry tests.adapters.expand:digest-facts
  - `f-contract-digest`: contract-digest(expansion: Expansion, id: str, hasher: Callable[[Node], str]) -> str; entry tests.adapters.expand:digest-of
  - `f-expanded`: expanded(model: Model) -> tuple[Model, Expansion|None]; entry tests.adapters.expand:expanded-summary
  - `f-load-expanded`: load-expanded(root: str, vocab: Vocab|None = None) -> tuple[Model, list[Diagnostic]]; entry tests.adapters.expand:load-expanded-summary

### c-freeze-assembly

- Owner: `c-freeze-assembly`, artifacts src/taskdagger/freeze_assembly.hy
- Signature: check-assembly(model: Model) -> list[Diagnostic]; governing(constraints, subject) -> tuple[dict|None, list[Diagnostic]]; mock-table(model, contract-id) -> list[dict]
- Invariant: the freeze hashes expanded output: every hash recorded at freeze is c-expand contract-digest over the expanded contract with c-hashing recipe v2 injected as its hasher, never the source text of a macro call; check-assembly runs over the expanded model, which comes from c-expand expanded (freeze-hash takes that precomputed pair).
- Invariant: Codes: C296 required field vanishes mid-chain, C297 transient field used as an invariant, C299 frozen contract and convention conflict (escalate).
- Invariant: Field sets come from c-freeze-fields field-set.
- Invariant: Two tasks claiming one artifact is a plan check, not checked here.
- Invariant: Unknown contract id raises KeyError.
  - `f-check-assembly`: check-assembly(model: Model) -> list[Diagnostic]  ; whole-suite assembly validators: C296 a consumer 'requires field F' bound downstream of a producer chain whose field sets drop F, C297 'requires field F' where the producer says 'transient F'; entry tests.adapters.freeze_assembly:assembly-codes
  - `f-governing`: governing(constraints: list[dict(kind: 'frozen-contract'|'convention'|'label', source: str, key: str, value: str)], subject: str) -> tuple[dict|None, list[Diagnostic]]  ; precedence frozen-contract > convention > label; labels never constrain; frozen-contract vs convention on one key with different values is C299 and no winner; entry taskdagger.freeze_assembly:governing
  - `f-mock-table`: mock-table(model: Model, contract-id: str) -> list[dict(input, output|error)]  ; mocks for cross-pool consumers derived from the shared contract fixtures, in fixture order, never hand-rolled; entry tests.adapters.freeze_assembly:mock-table-text

### c-freeze-context

- Owner: `c-freeze-context`, artifacts src/taskdagger/freeze_context.hy
- Signature: check-NAME(model: Model, contract: Form, ...) -> list[Diagnostic]
- Invariant: Works on the typed model, like c-freeze-fields (BG-011).
- Invariant: Invariant phrases the checks read (exact, case-sensitive, whole invariant string): 'attests NAME', 'external NAME'. Other invariants are free text.
- Invariant: Codes: C220 abc check skipped (no registry, info), C221 abstract method missing from signature, C222 attested name not in registry, C260 external library unpinned (warning), C270 fixture evidence failing, C271 fixtures not executed (info), C280 no second-party review, C281 review by the provider itself, C290 convention applies-to names an unknown contract, C291 convention applies (info).
- Invariant: Subjects: 'ID' for whole-contract findings, 'ID NAME' for a method, library or convention.
- Invariant: Reads only contract and ok from Evidence (dc-t2c-evidence).
- Invariant: C260's message tells the first consumer to report stuck on divergence and never shim (hn-shim).
- Invariant: Unknown contract id raises KeyError; a non-contract id raises TypeError.
  - `f-check-abc`: check-abc(model: Model, contract: Form, registry: dict[str, list[str]]|None) -> list[Diagnostic]  ; method names must occur as symbols or keywords anywhere in the signature; entry tests.adapters.freeze_context:freeze-check-text
  - `f-check-libraries`: check-libraries(model: Model, contract: Form) -> list[Diagnostic]  ; each 'external NAME' invariant needs a (library NAME :version :verified-at) entry (C260 warning); entry tests.adapters.freeze_context:freeze-check-text
  - `f-check-conventions`: check-conventions(model: Model, contract: Form) -> list[Diagnostic]  ; C290 for applies-to ids that do not resolve, C291 info per convention applying to this contract; entry tests.adapters.freeze_context:freeze-check-text
  - `f-check-review`: check-review(model: Model, contract: Form) -> list[Diagnostic]  ; :review required (C280); review by equal to the :meta :parties provider is C281; the default reviewer is a consuming party; entry tests.adapters.freeze_context:freeze-check-text
  - `f-check-satisfiable`: check-satisfiable(model: Model, contract: Form, evidence: list[Evidence]|None) -> list[Diagnostic]  ; None gives C271 info; any failing item for this contract gives C270 naming its label; entry tests.adapters.freeze_context:freeze-check-text

### c-freeze-fields

- Owner: `c-freeze-fields`, artifacts src/taskdagger/freeze_fields.hy
- Signature: check-NAME(model: Model, contract: Form) -> list[Diagnostic]; field-set(contract: Form) -> list[str]|None (public, reused by c-freeze-assembly)
- Invariant: Works on the typed model, so legacy JSON contracts converted to forms and native .tdg contracts are checked identically (BG-011).
- Invariant: Invariant phrases the checks read (exact, case-sensitive, whole invariant string): 'identical to ID', 'identical to ID minus F1 F2 ...', 'requires field F', 'transient F', 'passes filter ID', 'accepts F1 F2 ...'. Other invariants are free text.
- Invariant: Field set of a contract = the keywords of the OUT bundle of an (-> IN OUT) signature, or of a bare (bundle ...) signature; a row variable adds no named field (F-contracts-26). A string signature has no field set.
- Invariant: A field-set check emits C209 info (and skips its field diff) only when the signature is a string and it has a phrase or bind to examine.
- Invariant: Codes: C201 no signature, C202 no description, C203 no side-effects, C204 no output fixture, C205 no error fixture (both judged by c-lint-contract fixture-kinds, dc-reneg-r4, the same definition as L405), C206 not freezable from current maturity (only frozen is: a broken contract freezes again after renegotiation, which freeze-contract performs as the v2 broken -> provisional step, dc-fix6-A), C209 field checks skipped (string signature), C210 cross-reference target unknown, C211 field differs from the identical-to target and is not excluded, C230 required field not in field set, C240 fixture input not a keyword plist (a (json TEXT) input, the legacy bridge's carrier of a legacy JSON value, is accepted only when the injected legacy-object? predicate holds for it: check-fixture-form(model, contract, legacy-object?=None) takes the predicate from its caller, who passes the bridge's legacy-object? when checking bridged contracts (dc-tier-direction, dc-json-ban); with no predicate every (json ...) input is C240, since native suites carry no JSON; freeze checks read no JSON themselves), C241 fixture has both or neither expected-output and expected-error, C242 expected-error not Sym or (Sym Str), C250 filter target declares no accepts set, C251 produced field outside the accept set, C255 bound port not in the bundle.
- Invariant: Subjects: 'ID' for whole-contract findings, 'ID :field' for a field, 'ID fixture LABEL' for a fixture.
- Invariant: check-ports reuses c-lint-contract bundle-fields; L403 stays the lint-side port check and C255 is its gate mapping.
- Invariant: Unknown contract id raises KeyError; a non-contract id raises TypeError.
  - `f-check-preconditions`: check-preconditions(model: Model, contract: Form) -> list[Diagnostic]  ; C201-C206; entry tests.adapters.freeze_fields:freeze-check-text
  - `f-check-fixture-form`: check-fixture-form(model: Model, contract: Form) -> list[Diagnostic]  ; structural only, never executes (C240-C242); entry tests.adapters.freeze_fields:freeze-check-text
  - `f-check-cross-ref`: check-cross-ref(model: Model, contract: Form) -> list[Diagnostic]  ; C209 C210 C211; entry tests.adapters.freeze_fields:freeze-check-text
  - `f-check-field-backing`: check-field-backing(model: Model, contract: Form) -> list[Diagnostic]  ; C209 C230; entry tests.adapters.freeze_fields:freeze-check-text
  - `f-check-filter`: check-filter(model: Model, contract: Form) -> list[Diagnostic]  ; producer field set must be a subset of the filter's accepts set (C250 C251); entry tests.adapters.freeze_fields:freeze-check-text
  - `f-check-ports`: check-ports(model: Model, contract: Form) -> list[Diagnostic]  ; every bind naming this contract: a from port must be in its OUT field set, a to port in its IN field set (C255); reuses c-lint-contract bundle-fields; entry tests.adapters.freeze_fields:freeze-check-text

### c-graph

- Owner: `c-graph`, artifacts src/taskdagger/graph.hy
- Signature: nodes: list[str]; edges: list[tuple[str, str]]; weights: dict[str, int]|None
- Invariant: Every function is deterministic: ties break by lexicographic node order.
- Invariant: Errors raise GraphError(code): G001 edge names a node not in nodes, G002 cycle where an acyclic graph is required, G003 negative or non-int weight.
- Invariant: topo-order is Kahn's algorithm taking the smallest ready node; on a cycle it returns the nodes it could place plus the cycle path from find-cycle, never raising.
- Invariant: find-cycle runs DFS from nodes in sorted order, successors in sorted order, and returns the first cycle as a closed path (first node repeated last), or None.
- Invariant: levels returns level 0 for sources, else 1 + max predecessor level; nodes on or after a cycle are returned as unplaced, never dropped (BG-016).
- Invariant: critical-path computes the maximum-weight path (weight = sum of node weights, default 1 per node) whenever asked, never reading stored metadata (BG-017); ties prefer the lexicographically smaller predecessor; raises G002 on a cycle.
- Invariant: reachable returns the sorted nodes reachable from start by one or more edges (start included only if on a cycle).
- Invariant: communities is synchronous label propagation over the undirected graph: every label starts as the node id; each round every node takes the most frequent label among itself and its neighbours from the previous round, the smallest label when tied; isolated nodes keep theirs; so two nodes joined by one edge end as one group; stops when stable or after 100 rounds; returns groups sorted internally and by first member.
  - `f-topo-order`: topo-order(nodes, edges) -> dict(order: list[str], cycle: list[str]|None); entry taskdagger.graph:topo-order
  - `f-find-cycle`: find-cycle(nodes, edges) -> list[str]|None; entry taskdagger.graph:find-cycle
  - `f-levels`: levels(nodes, edges) -> dict(levels: dict[str, int], unplaced: list[str]); entry taskdagger.graph:levels
  - `f-critical-path`: critical-path(nodes, edges, weights=None) -> dict(path: list[str], length: int); entry taskdagger.graph:critical-path
  - `f-reachable`: reachable(nodes, edges, start: str) -> list[str]; entry taskdagger.graph:reachable
  - `f-communities`: communities(nodes, edges) -> list[list[str]]; entry taskdagger.graph:communities

### c-hashing

- Owner: `c-hashing`, artifacts src/taskdagger/hashing.hy
- Signature: HashResult(full: str, short: str, recipe: int) frozen; RECIPES = {2}
- Invariant: Identity is the canonical s-expression serializer (c-writer write-canonical); nothing in this unit serializes JSON. Recipe 1, v2's JSON recipe, is retired (dc-reneg-build4): a legacy JSON contract gets its identity only through hash-input-from-json, the bridge path, under recipe 2. Recipe numbers stay as recorded, so every recipe 2 hash keeps its value.
- Invariant: v2 invariants and side-effects: a lone Sym or Str (not a list) counts as a one-element tuple; a list element that is not an atom is hashed as its write-canonical text, never a Python repr; any other value raises HashError H002.
- Invariant: fixture fields are split with c-model split-node, so the hash sees exactly the fixtures the gate and runner see.
- Invariant: Recipe v2 neutral subset HashSubset(signature: Node, invariants: tuple[str] sorted, side-effects: tuple[str] sorted, fixtures: tuple[Node] sorted by canonical text); each fixture is a plist holding only present keys of :expected-error :expected-output :input, keywords sorted.
- Invariant: v2 normalisation: symbols and strings in invariants and side-effects become their text; expected-error E or (E "code") becomes Str E or (Str Str); the side-effects list (none) becomes the empty list; comments never reach the hash.
- Invariant: v2 serialisation write-canonical of (hash-subset :fixtures (F*) :invariants (S*) :side-effects (S*) :signature SIG); SHA-256 of its UTF-8 bytes; full 64 hex stored, short = first 16 hex; recipe 2.
- Invariant: hash-input-from-json converts the JSON contract with the injected to-form (the caller passes the legacy bridge's contract-to-form; dc-hash-encoding, dc-tier-direction), then calls hash-input-from-form on that form; fixture-file entries are hashed by their loaded fixtures.
- Invariant: A JSON contract without an id is converted as id "anonymous" (ids never reach the hash); any to-form diagnostic with severity error raises HashError H002.
- Invariant: An absent signature is nil in the subset.
- Invariant: signature-hash(recipe 2) = v2 hashing of (hash-subset :signature SIG) and needs a HashSubset, otherwise H002; any other recipe, 1 included, is H004.
- Invariant: Hash errors raise HashError(code): H002 input of the wrong kind (not a contract Form, not a HashSubset, or a JSON contract that is not a dict or does not convert), H004 unknown recipe. H001 and H003 belonged to recipe 1 and are retired, not reused.
- Invariant: Hashes never depend on labels, notes, auto-generated, provenance, meta, hierarchy, ordering, references, review or maturity.
  - `f-hash-input-from-form`: hash-input-from-form(model: Model, contract: Form) -> HashSubset; entry tests.adapters.hashing:subset-text-from-tdg
  - `f-hash-input-from-json`: hash-input-from-json(contract: dict, to-form: Callable[[dict], tuple[Node, list[Diagnostic]]]) -> HashSubset; to-form is injected (the caller passes the legacy bridge's contract-to-form); entry tests.adapters.hashing:subset-text-from-json
  - `f-hash-v2`: hash-v2(subset: HashSubset) -> HashResult; entry tests.adapters.hashing:hash-v2-compare
  - `f-signature-hash`: signature-hash(contract: HashSubset, recipe: int) -> HashResult; entry tests.adapters.hashing:signature-hash-json
  - `f-short-hash`: short-hash(full: str) -> str  = first 16 chars; full must be 64 lowercase hex; entry taskdagger.hashing:short-hash

### c-hyreader

- Owner: `c-hyreader`, artifacts src/taskdagger/hyreader.hy
- Signature: (-> (bundle :text Str :origin Str) (bundle :diagnostics DiagList))
- Invariant: read-hy converts Hy models to nodes: Symbol->Sym, Keyword->Kw, String->Str, Integer->Int, Expression->SList; any other model (float, list [], dict {}, complex, bytes, f-string) raises ReadError R100.
- Invariant: read-hy-source and dual-check use c-reader read-text and its ReadError (c-reader is a required contract).
- Invariant: read-hy only reads; compiling and evaluating are out of scope here.
- Invariant: read-hy-source(text, origin) reads ordinary Hy: Symbol, Keyword, String, Integer and Expression map as read-hy does (a quasiquote, unquote or unquote-splice reader form becomes an SList headed by that symbol); every other model (bracket list, dict, float, f-string, bytes, complex) becomes Code with its source text. It never raises R100. read-hy and dual-check stay canonical-only.
- Invariant: dual-check returns [] when both readers give equal nodes, R200 when they differ (subject = first differing path), and R201 when exactly one reader fails.
  - `f-read-hy`: read-hy(text: str, origin: str = "<text>") -> list[Node]; entry taskdagger.hyreader:read-hy
  - `f-read-hy-source`: read-hy-source(text: str, origin: str = "<text>") -> list[Node]; entry tests.adapters.hyreader:source-kinds
  - `f-dual-check`: dual-check(text: str, origin: str = "<text>") -> list[Diagnostic]; entry taskdagger.hyreader:dual-check

### c-lint-contract

- Owner: `c-lint-contract`, artifacts src/taskdagger/lint_contract.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: Subject is the contract id unless stated.
- Invariant: L401 error rule 1: an id in :ordering or :references is neither in the contract's contains nor the contract's own id (subject 'ID :ordering' or 'ID :references').
- Invariant: L402 error rule 2: with a non-empty ordering, a contains child is missing from it or appears more than once.
- Invariant: L403 error rule 3: a bind from-port is not a field of the source's output bundle, or a to-port is not a field of the target's input bundle; checked only when the signature is (-> (bundle ...) (bundle ...)), a string signature skips the check; uses bundle-fields. This is the only port check; c-freeze-checks check-ports reuses bundle-fields and maps findings to C255 (subject = the contract holding the bind).
- Invariant: L404 error observed contract without :provenance.
- Invariant: L405 error frozen function or method contract lacking an output fixture or an error fixture, unless its provenance has :ratification; module, class and project contracts take their fixture obligation from their children and integration contracts and are never reported here.
- Invariant: Fixture kinds (dc-reneg-r4; public fixture-kinds(form) -> (has-output, has-error), the one definition L405 and the freeze gate C204/C205 share): a fixture with :expected-error, or whose :expected-output holds a Diagnostic form or a :severity error or warning entry at any depth, is an error fixture; any other fixture with :expected-output is an output fixture; a (fixture-file PATH) counts as both; a contract with no output fixture and two or more error fixtures, at least one of them an :expected-output, has both kinds (a checker whose every case reports diagnostics).
- Invariant: L406 error rule 5: a child's level is not strictly finer (project 4 > module 3 > class 2 > method = function 1), except that a module may contain modules (tier, group, build unit).
- Invariant: L407 error rule 6: the parent has :row-var and a child's input bundle drops a named field of the parent's input bundle (subject = child id).
- Invariant: L408 error rule 7: a cycle through contains, or one id ordered before itself by nested sequence steps of one contract's ordering (each ordering is checked on its own; two contracts ordering shared ids differently is no cycle); reported once per cycle (subject = its first contract in load order).
- Invariant: L409 error rule 8: a bind whose source comes after its target in the ordering. L410 warning: a bind between two members of the same par group.
- Invariant: L411 error fan-in: two or more binds to the same (target, port) without a merge-into for it.
- Invariant: L412 error a :task on a contract that is not a build unit; a build unit is a contract none of whose contains children has contains children of its own (a leaf, or a module of leaf contracts).
- Invariant: L413 warning row unification: a child's input field is bound by nothing, absent from the parent's input bundle, and the parent has no :row-var (subject 'CHILD :field').
- Invariant: L414 warning a contract id that is not lowercase kebab-case (letters, digits, single hyphens).
- Invariant: L415 warning size band: a module or project contract with more than 10 contains children, or a grouping contract (one with a module child) with fewer than 2; a build unit may hold 0 or 1 children (a types-only module, or one function).
  - `f-contract-check`: check(model: Model) -> list[Diagnostic]; entry tests.adapters.lint_common:check-codes
  - `f-level-rank`: level-rank(level: str) -> int; project 4, module 3, class 2, method 1, function 1; entry taskdagger.lint_contract:level-rank
  - `f-bundle-fields`: bundle-fields(signature: Node, side: 'in'|'out') -> list[str]|None; None when the signature is not (-> (bundle ...) (bundle ...)); the row variable after | is not a field; entry tests.adapters.lint_contract:bundle-fields-text
  - `f-ordering-steps`: ordering-steps(sequence: Node) -> list[list[str]], the ids of each top-level step in order (a par step lists all its ids; seq and gate steps are flattened in order; a gate step contributes its rest items, never its condition); entry tests.adapters.lint_contract:ordering-steps-text

### c-loader

- Owner: `c-loader`, artifacts src/taskdagger/loader.hy
- Signature: (-> (bundle :root Str) (bundle :model Model :diagnostics DiagList))
- Invariant: load-suite calls c-tree read-root, loads exactly the reached-files in order and appends c-tree orphans; it never lists the folder for members. Root diagnostics (M003, M004, M007, M008, M009) and orphan M010 are load diagnostics. Model.files is the reached-files tuple.
- Invariant: load-texts and load-forms take an in-memory file set, closed by construction: the root is the entry named suite.tdg, else the first entry holding a suite form; when that suite form has :contains, every other entry it does not list is M010 and every listed name that is absent is M008; without :contains no reachability check runs.
- Invariant: inventory-decision joins the heads allowed at top level.
- Invariant: source is read by the root's :reader: hy (default) reads every reached file with c-hyreader read-hy-source; canonical reads with c-reader read-text and runs dual-check, and a file that leaves the canonical grammar is M011 (error, subject = file). The reader comes from the parsed root suite form, never from a text match (dc-fix6-A): load-suite takes c-tree Root.reader; load-texts reads its in-memory root entry with Hy (a suite form is plain, so both readers agree on it) and takes that suite form's :reader, so a :reader on any line of the form counts and one inside a comment does not.
- Invariant: load-suite returns a Model even when there are errors; forms that fail check-form are still indexed when their id is readable.
- Invariant: A ReadError in one file becomes one diagnostic with the ReadError code and that file's other forms are skipped; other files still load.
- Invariant: A top-level form whose vocab layer is meta is refused with M005 unless its head is one of suite, term, phase, open-question, scenario, walk, convention, feature, inventory-decision, macro, template, trace; every other meta form (cite, fixture, interface, contains and the like) appears only nested (subject = head).
- Invariant: Project macro calls (dc-reneg-build1): load-forms first collects the NAME of every top-level (macro NAME ...) form in the reached files. A top-level form whose head is one of those names and not a base head is a macro call: it is kept in source order but not checked with check-form (no V001) and not indexed; its ids exist only after expansion, where c-expand checks the expanded forms (X005 when the head never reaches a base head). Lint takes this model, so it accepts the same heads and checks the expanded output separately. c-vocab check-form stays a pure vocab check.
- Invariant: M001 duplicate id (subject = id, message names both files), M002 duplicate term (subject = term), M003 no root (subject None), M004 more than one suite header, M005 meta form at top level; M007 to M010 come from c-tree.
- Invariant: Adapters that take :texts read it as a flat list name text name text ... and build the dict; a list of odd length raises TypeError.
- Invariant: Test suites under tests/data/t1/ (every on-disk suite has ROOT/suite.tdg; a single-file suite is that file): clean = suite.tdg (header :contains ("why.tdg")) + why.tdg holding one why (c-tree M007: suite.tdg holds only its suite form); dup-id = suite.tdg (header :contains ("a.tdg" "b.tdg")), a.tdg ((why w1 ...)) and b.tdg ((why w1 ...)); one-bad-file = suite.tdg (header :contains ("bad.tdg")) + bad.tdg holding "(why w1"; no-header = a.tdg with one why and no suite.tdg; orphan-load = clean plus stray.tdg holding one why; fixture-suite = suite.tdg with header + (contract f-add :level function :maturity frozen :interface (interface :entry "tests.adapters.fixtures:add2")) with fixtures (:a 1 :b 2) -> 3 and (:a 2 :b 2) -> 4.
- Invariant: Ids are compared as plain strs, so the symbol a and the string "a" are the same id.
- Invariant: load-texts(dict name->text) behaves exactly like load-suite over files with those names, for tests.
- Invariant: load-suite and load-texts read their texts into forms and call load-forms; load-forms(dict name->list of nodes) does all indexing and checking, so forms from any source (the CLI legacy path: bridge load-json-forms) load the same way (dc-loader-forms).
- Invariant: c-loader is the source reader and stays pure (dc-reneg-build6): a contract written as a project macro call is not in its Model. A reader that needs every contract, or derives output from the tree, reads the expanded model, which is loaded through load-suite and then expanded.
  - `f-load-suite`: load-suite(root: str, vocab: Vocab|None = None) -> tuple[Model, list[Diagnostic]]; entry tests.adapters.loader:load-codes
  - `f-load-texts`: load-texts(texts: dict[str, str], vocab: Vocab|None = None) -> tuple[Model, list[Diagnostic]]; entry tests.adapters.loader:load-texts-codes
  - `f-load-forms`: load-forms(named: dict[str, list[Node]], root: str = '.', vocab: Vocab|None = None) -> tuple[Model, list[Diagnostic]]; entry tests.adapters.loader:load-forms-codes

### c-model

- Owner: `c-model`, artifacts src/taskdagger/model.hy
- Signature: Form(head: str, id: str|None, args: tuple[Node], fields: dict[str, Node], node: SList, file: str, parent: str|None) frozen; Model(root: str, files: tuple[str], forms: tuple[Form], index: dict[str, Form], terms: dict[str, Form], vocab: Vocab) frozen
- Invariant: index holds every addressable form, top-level or nested (contracts nested in contains); a form is addressable when the vocab types its first argument id; decision :over options and bind or merge-into from/to ports (typed (ref contract)) are not addressable; keys are ids as plain str.
- Invariant: terms is keyed by term symbol text and is a separate namespace from index.
- Invariant: Form.parent is the id of the enclosing addressable form, or None at top level.
- Invariant: field(form, name, default) returns the raw node; ids(node) returns the ids in a ref value (one id or a list of ids) as plain strs; plist(node) turns a (:k v ...) list into a dict keyed by keyword text, raising ValueError for an odd-length list or a non-keyword key; field raises TypeError when form is not a Form.
- Invariant: tests/data/t1/contains/s.tdg: suite header, (why w1 ...), (why w2 ...), (contract c-root :level module :maturity frozen :hierarchy (contains c-a (contract c-b :level function :maturity provisional))), and (contract c-a :level function :maturity frozen).
- Invariant: children(model, contract-id) returns the contracts in its contains, in order, resolving ids through index and skipping unresolved ids (lint reports them).
- Invariant: No query mutates the model.
  - `f-field`: field(form: Form, name: str, default=None) -> Node|default; entry tests.adapters.model:field-of
  - `f-ids`: ids(node: Node|None) -> list[str]; entry tests.adapters.model:ids-of-text
  - `f-plist`: plist(node: SList) -> dict[str, Node]; entry tests.adapters.model:plist-of-text
  - `f-children`: children(model: Model, contract-id: str) -> list[Form]; entry tests.adapters.model:children-ids
  - `f-of-head`: of-head(model: Model, head: str) -> list[Form] in file then position order; entry tests.adapters.model:of-head-ids

### c-nodes

- Owner: `c-nodes`, artifacts src/taskdagger/nodes.hy
- Signature: Pos(origin: str, line: int, col: int) frozen; Sym(str), Kw(str) [text without colon], Str(str), Int(int), SList(list), Code(model, text) [Hy-only source syntax, dc-redo-final]; each has .pos: Pos|None; node-kind(x) -> 'list'|'sym'|'kw'|'str'|'int'|'code'
- Invariant: Sym, Kw and Str compare equal to a plain str with the same text and to their own type, never to each other.
- Invariant: Equal nodes have equal hashes; a Sym and a Str with the same text may share a hash but are unequal.
- Invariant: Int never wraps a bool; node-kind raises TypeError for any non-node value, including bool and float.
- Invariant: Positions never take part in equality.
- Invariant: Code holds a Hy model the canonical grammar cannot spell (bracket list, dict, float, quasiquote or unquote reader syntax) and its source text; two Codes are equal when their texts are; write-canonical refuses a Code with WriteError W003, so Code never reaches canonical output.
- Invariant: Lines and columns are 1-based; Pos requires a str origin and int line and col >= 1, else ValueError.
- Invariant: repr(Int(n)) = repr(n), repr(Str(s)) = repr(s), repr(Sym(s)) = "Sym('s')", repr(Kw(s)) = "Kw('s')".

### c-plan

- Owner: `c-plan`, artifacts src/taskdagger/plan.hy, tests/adapters/plan.hy
- Signature: Plan(project: str, tasks: dict id->Task, edges: tuple[Edge], chunks: dict id->Chunk, tiers: tuple[str], gates: tuple[GateRecord], deferred: tuple[str]) frozen; Edge(src: str, dst: str, kind: 'order'|'bind'|'contract') frozen, dst depends on src; Task(id, kind, test-path, artifacts: tuple[str], deps: tuple[str], requires: tuple[str], chunk: str|None, pool: str|None, tier: str|None, readiness: 'parallel'|'sequential'|'hybrid'|None, phase: str|None, effort: int|None, shared-resources: tuple[str], human-gate: bool, drone: bool, wash: bool) frozen; Chunk(id, members: tuple[str], children: tuple[str], boundary-contracts: tuple[str], internal-contracts: tuple[str], parent: str|None, pool: str|None, verification-task: str|None, quality-metric: int) frozen; GateRecord(at: str, condition: str, branch: bool) frozen
- Invariant: The chunk listing views (plan, chunks) show members plus the verification-task, labelled, so every task of the chunk appears.
- Invariant: The project contract is the one contract with :level project, or the one named by project-id; its :ordering steps are its sub-contracts.
- Invariant: Tiers (dc-tiers): every module contract in the project contract's :hierarchy contains is a tier and a chunk; Plan.tiers lists them in contains order; ordering only adds edges. A module contract nested deeper is a chunk whose parent is the enclosing chunk (sub-chunk), unless it has its own :task: then it is one build unit (a task whose function contracts are its internals) and no chunk, so plan never makes a chunk that holds no task (v2 chunks.md: a chunk's members are tasks, each task in exactly one chunk).
- Invariant: A contract with a :task is a task; Task.id is the contract id, other fields copy the task form, absent bools are false, absent lists are ().
- Invariant: A task form whose :test-path is the empty string (legacy tasks via the bridge) gives Task.test-path None; dependencies encoded as project binds (from DEP :port done) give bind edges like any other bind.
- Invariant: Task.chunk is the innermost enclosing chunk; Task.tier the enclosing tier; Task.phase the contract's :phase id; Task.pool the task form's :pool, else None.
- Invariant: Task.requires is the sorted unique ids of the contracts bound into the task: the contract ids of its dep tasks plus every non-task contract it binds to; c-readiness reads maturity of exactly these.
- Invariant: Chunk.children is the sorted ids of its direct sub-chunks; Chunk.pool is the common pool of its member tasks, else None.
- Invariant: A module's leaves are the tasks reachable through its :hierarchy; a step's leaves are its own task or its module's leaves.
- Invariant: (sequence|seq A B ...) adds an order edge from every leaf of each step to every leaf of the next step; (par ...) adds none; nested orderings inside a module apply within that module.
- Invariant: A chunk's verification-task is the member task of kind integration or verification named in its hierarchy; it is removed from members (chunk invariant).
- Invariant: (gate COND body...) is evaluated once at derivation: (maturity ID STATE) is true when ID's :maturity equals STATE; (manifest KEY+) is true when get-setting(manifest, the dotted key path) is true; all/any combine. Each evaluation is a GateRecord; a false gate places its body leaves in deferred, never drops them, with P107 info.
- Invariant: Each (bind (from A :port p) (to B :port q)) in any contract's :references adds a bind edge from the task of A to the task of B; a dependency on a contract without a task that is :maturity observed (brownfield external provider) adds no edge and no diagnostic.
- Invariant: deps of a task are the sorted unique srcs of its incoming edges plus any unknown id a bind into it names (kept with P103 so check-plan reports it as P202 dangling).
- Invariant: Chunk scope: for chunk C count each bind whose source task is a member of C: internal when its destination is a member of C, boundary otherwise; the bound contract is the source task's contract. quality-metric = internal*100//(internal+boundary), 100 when both are 0. Chunk.boundary-contracts / internal-contracts are the sorted source contract ids so counted.
- Invariant: critical-path uses c-graph critical-path with weight = effort, defaulting to 1 when effort is absent; ties prefer the lexicographically smaller predecessor (c-graph rule); it never fails for missing metadata.
- Invariant: plan-to-data returns canonical data (to-data) only; the command line emits it as one canonical s-expression (no JSON); no bridge call.
- Invariant: P101/P102 return an empty Plan (project nil, empty collections) with the diagnostic.
- Invariant: Never drops a node: every contract with a task appears in tasks or deferred; one that no ordering reaches is still a task, gets no order edges and a P104 warning.
- Invariant: derive-plan reads the Model it is given; callers pass the expanded model (c-expand load-expanded, dc-reneg-build6), so a contract written as a project macro call is a task like any other.
- Invariant: Diagnostic codes: P101 no project contract, P102 several project contracts and no project-id, P103 ordering or bind names an unknown id, P104 task not reached by any ordering, P105 malformed gate condition, P106 bind endpoint has no task and is not observed, P107 gate false, body deferred (info).
  - `f-derive-plan`: derive-plan(model: Model, project-id: str|None = None, manifest: dict|None = None) -> tuple[Plan, list[Diagnostic]]; entry tests.adapters.plan:plan-summary
  - `f-plan-critical-path`: critical-path(plan: Plan) -> tuple[list[str], int]: task ids on the heaviest path and its total effort; entry tests.adapters.plan:plan-critical-path
  - `f-plan-to-data`: plan-to-data(plan: Plan) -> Node; entry tests.adapters.plan:plan-data-head

### c-reader

- Owner: `c-reader`, artifacts src/taskdagger/reader.hy
- Signature: (-> (bundle :text Str :origin Str) (bundle :nodes NodeList))
- Invariant: forbidden characters are checked in a token before numeric classification, so 1[ is R006, not R005.
- Invariant: read-text only reads: it never imports Hy, so the dual check stays independent of Hy. Evaluation is out of scope here; the reader only parses (reading never decides whether a form may be evaluated).
- Invariant: Every returned node carries the Pos of its first character.
- Invariant: Symbol characters: ASCII letters, digits and - _ + * / < > = ! ? | % & $ ^; a symbol never starts with a digit and is never an integer.
- Invariant: Integers match -?(0|[1-9][0-9]*); a leading zero, a decimal point or an exponent is error R005.
- Invariant: Strings: escapes \" \\ \n \t only (else R004); raw newlines allowed; any Unicode allowed inside strings only.
- Invariant: Outside strings and comments, any of [ ] { } ' ` , # ~ @ . or a non-ASCII character is error R006.
- Invariant: Errors raise ReadError(code, message, pos): R001 unclosed list, R002 unexpected ), R003 unterminated string, R004 bad escape, R005 bad number, R006 forbidden character, R007 bare colon or empty keyword.
  - `f-read-text`: read-text(text: str, origin: str = "<text>") -> list[Node]; entry taskdagger.reader:read-text
  - `f-read-file`: read-file(path: str) -> list[Node]; origin is path exactly as given; file decoded as UTF-8 (UnicodeDecodeError propagates); entry taskdagger.reader:read-file

### c-readiness

- Owner: `c-readiness`, artifacts src/taskdagger/readiness.hy, tests/adapters/readiness.hy
- Signature: ready-tasks(plan: Plan, state: dict) -> list[str] in topological order, ties by id
- Invariant: State is the run-state dict: tasks id->{status}, contracts id->{maturity stub}, chunks id->{status}, policy {readiness chunk-gate mode start-on-observed ...}. Settings are read only from state['policy'].
- Invariant: Only tasks whose status is pending or ready are returned; deferred tasks never.
- Invariant: Mode per task: Task.readiness, else policy readiness.
- Invariant: parallel: every contract in Task.requires is frozen; observed is admitted only when policy start-on-observed is true; provisional never; broken never.
- Invariant: sequential: every dep's status is completed or skipped. hybrid: deps in the same chunk use the sequential rule, deps in other chunks the parallel rule.
- Invariant: chunk-gate (policy chunk-gate: contract | stub | verified) applies to required contracts owned by another chunk: contract needs the contract frozen, or observed when policy start-on-observed is true; stub needs it frozen with stub true, or the owning chunk verified; verified needs the owning chunk verified.
- Invariant: policy mode spec-only makes maturity advisory: any maturity except broken satisfies the parallel rule and the frozen part of chunk-gate; chunk status conditions still apply.
- Invariant: An integration or verification task waits until every member of its chunk and of every chunk nested in it, transitively, is completed or skipped, whatever its mode.
- Invariant: A task in the plan missing from state raises ReadinessError code P401; an unknown readiness, chunk-gate or mode value raises ReadinessError code P402.
  - `f-ready-tasks`: ready-tasks(plan: Plan, state: dict) -> list[str]; entry tests.adapters.readiness:ready-from-lists

### c-tree

- Owner: `c-tree`, artifacts src/taskdagger/tree.hy, tests/adapters/tree.hy
- Signature: (-> (bundle :root Str) (bundle :root-info Root :diagnostics DiagList))
- Invariant: Root(id: str, contains: tuple[str], records-dir: str, views: tuple[tuple[str, str]], expansion-dir: str = 'expanded', reader: str = 'hy') frozen; records-dir is the root's (records :dir ...), else '.taskdagger'; expansion-dir is the root's (expansion :dir ...), else 'expanded' (c-expand's EXP); views are (path, render) pairs in source order; reader is the parsed suite form's :reader, canonical when it says canonical, else hy (dc-fix6-A: read from the tree, never from the text).
- Invariant: M012 (error, subject = the dir) when the records dir or the expansion dir is absolute, escapes ROOT, is ROOT itself, or is or holds a reached file: output written there could overwrite or delete source. That dir is then replaced by its default (dc-fix6-A).
- Invariant: freeze-record(root, root-info=None) -> (record, diagnostics): ROOT/RECORDS-DIR/freezes.tdg read with read-file as contract id -> {field: value} for each (freeze ID ... :hash H ...) form, values as read; {} when the file is absent. A file that does not read, or holds any other form, is M013 (error, subject = the file's root-relative path) and gives {}. The record is a node of the tree reached through :records (cv-records); only freeze-contract, promote-contract and break-contract write it (c-store).
- Invariant: read-root reads ROOT/suite.tdg with read-file and checks its forms with check-form; it never globs. It raises FileNotFoundError when ROOT is not a directory and never raises for user errors.
- Invariant: M003 no root: ROOT/suite.tdg is missing or holds no suite form (subject None; Root None). M004 suite.tdg holds more than one suite form (subject = the second id). M007 suite.tdg holds a form other than its suite form (subject = head). M008 a :contains path names no file (subject = path; dropped). M009 a :contains path is absolute, escapes ROOT, is suite.tdg itself or repeats an earlier entry; a :views path is absolute, escapes ROOT's parent (the package root: views may climb one level, as the skill doc views do) or repeats an earlier view (subject = path; dropped). A ReadError in suite.tdg is one diagnostic with its R code and Root None. V codes from check-form pass through.
- Invariant: reached-files(root-info) = ('suite.tdg',) + contains, in order: the load order of the suite.
- Invariant: orphans(root, root-info) gives M010 (error, subject = path) for each find-suite-files path that is not in reached-files, not under records-dir and not under expansion-dir; archive/ and dot directories are already skipped by find-suite-files. Generated files and records are not spec, so they are never orphans: expansion output lives under expansion-dir (the declared dir, or 'expanded' when none is declared; a declared dir replaces the default, so a stray expanded/ is then reported) and run records, evidence included, live under records-dir.
- Invariant: records-dir(root) returns the root's records-dir, or '.taskdagger' when suite.tdg is missing or unreadable; it never raises for user errors. Every contract that names ROOT/.taskdagger means this directory (cv-records).
- Invariant: Test suites under tests/data/t1/tree/: bad-dirs = suite.tdg with :contains ("a.tdg" "sub/b.tdg") :records (records :dir ".") :expansion (expansion :dir "sub"), a.tdg and sub/b.tdg; frozen = suite.tdg with :contains ("a.tdg") :records (records :dir "rec") :reader canonical, a.tdg and rec/freezes.tdg holding (freeze f-a :recipe 2 :hash "h1" :content "c1" ...) and (freeze f-b :recipe 2 :hash "h2" :broken "spec error" ...); bad-record = like frozen without :reader, its rec/freezes.tdg holding one why form; ok = suite.tdg (suite s :title "t" :version "1" :status draft :contains ("a.tdg" "sub/b.tdg") :records (records :dir "rec")), a.tdg (why w1 :term a :text "x"), sub/b.tdg (why w2 :term b :text "y"), rec/x.tdg (why w9 :term c :text "z"); orphan = suite.tdg with :contains ("a.tdg"), a.tdg and stray.tdg (why w3 :term d :text "q"); missing = suite.tdg with :contains ("gone.tdg"); escape = suite.tdg with :contains ("../x.tdg" "a.tdg" "a.tdg") and a.tdg; two-roots = suite.tdg holding two suite forms s and s2; no-root = a.tdg only; views = suite.tdg with :contains ("a.tdg") :views ((view "../pkg.md" :render features) (view "../../out.md" :render features)) and a.tdg; gen-declared = suite.tdg with :contains ("a.tdg") :expansion (expansion :dir "gen"), a.tdg, gen/a.tdg and expanded/b.tdg; gen-default = suite.tdg with :contains ("a.tdg"), a.tdg and expanded/a.tdg.
  - `f-read-root`: read-root(root: str, vocab: Vocab|None = None) -> tuple[Root|None, list[Diagnostic]]; entry tests.adapters.tree:root-summary
  - `f-reached-files`: reached-files(root-info: Root) -> list[str]; entry tests.adapters.tree:reached
  - `f-orphans`: orphans(root: str, root-info: Root) -> list[Diagnostic]; entry tests.adapters.tree:orphan-codes
  - `f-records-dir`: records-dir(root: str) -> str; entry taskdagger.tree:records-dir
  - `f-freeze-record`: freeze-record(root: str, root-info: Root|None = None) -> tuple[dict[str, dict], list[Diagnostic]]; entry tests.adapters.tree:freeze-summary

### c-vocab

- Owner: `c-vocab`, artifacts src/taskdagger/vocab.hy
- Signature: (-> (bundle :paths StrList) (bundle :vocab Vocab))
- Invariant: Vocab(version, forms: dict head->FormSpec, gloss-verbs: frozenset, gloss-qualifiers: frozenset); FormSpec(head, layer, doc, args: tuple[Type], rest: Type|None, fields: dict name->FieldSpec); FieldSpec(name, type, required: bool, doc).
- Invariant: Types are tuples: ('sym',) ('str',) ('int',) ('bool',) ('kw',) ('any',) ('id',) ('sexpr',) ('gloss',) ('enum', names) ('list', T) ('ref', heads) ('form', heads) ('or', Ts).
- Invariant: A malformed vocab file raises VocabError: the vocabulary is the tool's, so a bad one is a tool bug, not a user diagnostic.
- Invariant: check-form parses a form as: head symbol, positional items up to the first keyword, then strict keyword-value pairs.
- Invariant: Diagnostic codes: V001 unknown head, V002 not a non-empty list with a symbol head, V003 missing positional, V004 extra positional, V005 type mismatch, V006 unknown field, V007 duplicate field, V008 keyword without value, V009 required field missing, V010 unknown gloss verb, V011 unknown gloss qualifier, V012 positional after a keyword (except in a form whose spec has :rest sexpr, such as macro, check and template: there the items after the keyword fields are its body, kept in order as the rest), V013 form head not allowed here.
- Invariant: bool accepts the symbols true and false only; int accepts Int only; id accepts Sym or Str; ref checks only that the value is an id (resolution is lint's job); sexpr accepts any node; any accepts any node.
- Invariant: Subjects: 'HEAD ID' for form findings, 'HEAD ID :field' for field findings, HEAD alone for V001 and V002.
- Invariant: A malformed vocab test file tests/data/t1/bad-vocab.tdg holds (form x :args 5).
  - `f-load-vocab`: load-vocab(paths: list[str]|None = None) -> Vocab; None loads every *.tdg in the package vocab directory; entry tests.adapters.vocab:vocab-summary
  - `f-check-form`: check-form(vocab: Vocab, node: Node, allowed: frozenset[str]|None = None, path: str = '') -> list[Diagnostic]; entry tests.adapters.vocab:check-form-text
  - `f-check-value`: check-value(vocab: Vocab, type: Type, node: Node, path: str) -> list[Diagnostic]; entry tests.adapters.vocab:check-value-text

### c-writer

- Owner: `c-writer`, artifacts src/taskdagger/writer.hy
- Signature: (-> (bundle :nodes NodeList) (bundle :text Str :digest Str))
- Invariant: write-canonical refuses text that would not read back as the same node: a Sym must be non-empty, use symbol characters only and not read as a number, by the in-house reader or by Hy (Hy reads +1, NaN, Inf and 1e5 as numbers; dc-fix6-A); a Kw's text after the colon must be non-empty and use symbol characters only. Either raises WriteError W002 (subject = the text). Built nodes (bridge, to-data) therefore keep canonical identity.
- Invariant: read-text(write-canonical(n)) equals [n] for every node n.
- Invariant: write-canonical is independent of positions, comments and source layout.
- Invariant: Canonical strings escape only backslash, double quote, newline and tab; any other character below U+0020, or U+007F, raises WriteError W001.
- Invariant: write-canonical refuses a Code node with WriteError W003 (subject = its text): Hy-only syntax never reaches canonical output (c-nodes).
- Invariant: write-source(node) is write-canonical except that a Code node is written as hy.repr of its Hy model, which is layout-free too. It is for the identity of source text (the suite digest of expansion output), where macro bodies may hold Hy brackets, never for expanded output (dc-fix6-A).
- Invariant: digest is the full lowercase hex SHA-256 of the UTF-8 canonical bytes; display truncation is the caller's business.
- Invariant: write-pretty output reads back to the same nodes, is deterministic and ends with one newline.
  - `f-write-canonical`: write-canonical(node: Node) -> str; entry tests.adapters.writer:canonical-of-text
  - `f-write-source`: write-source(node: Node) -> str; entry tests.adapters.writer:source-of-text
  - `f-digest`: digest(node: Node) -> str  (64 hex chars); entry tests.adapters.writer:digest-of-text
  - `f-digest-forms`: digest-forms(nodes: list[Node]) -> str  = sha256 of canonical forms joined by a single newline; entry tests.adapters.writer:digest-forms-of-text
  - `f-write-pretty`: write-pretty(nodes: list[Node], width: int = 100) -> str: forms separated by a blank line; a list that fits in width stays on one line, otherwise head and first arg on the first line and each keyword field on its own line indented two spaces; entry tests.adapters.writer:pretty-roundtrip

### f-append-checkpoint

- Owner: `c-store`, artifacts src/taskdagger/store.hy, tests/adapters/store.hy
- Signature: append-checkpoint(root: str, revision: int, event: dict, now: str = utc-now()) -> int, the line count after appending
- Invariant: []

### f-apply-event

- Owner: `c-state`, artifacts src/taskdagger/state.hy, tests/adapters/state.hy
- Signature: apply-event(state: dict, event: dict, plan: Plan, model: Model, now: str = utc-now(), ready-fn = ready-tasks (called as ready-fn(plan, state))) -> tuple[dict, list[Diagnostic]]
- Invariant: []

### f-archive-adoptions

- Owner: `c-archive`, artifacts src/taskdagger/archive.hy, tests/adapters/archive.hy
- Signature: archive-adoptions(archive: str, contract-id: str|None = None) -> list[dict], all adoption records or only those for contract-id; a missing file returns an empty list
- Invariant: []

### f-archive-fulfill

- Owner: `c-archive`, artifacts src/taskdagger/archive.hy, tests/adapters/archive.hy
- Signature: archive-fulfill(archive: str, model: Model, contract-id: str, worker: callable, now: str = utc-now()) -> Fulfillment(contract, status, short-hash, source-short, evidence, worker-calls); status is reused-exact, reused-tested, built-tested, or failed
- Invariant: []

### f-archive-info

- Owner: `c-archive`, artifacts src/taskdagger/archive.hy, tests/adapters/archive.hy
- Signature: archive-info(archive: str, short-hash: str) -> dict, the fields of entry.tdg
- Invariant: []

### f-archive-list

- Owner: `c-archive`, artifacts src/taskdagger/archive.hy, tests/adapters/archive.hy
- Signature: archive-list(archive: str) -> list[dict] of {id short-hash saved-at}, sorted by id
- Invariant: []

### f-archive-lookup

- Owner: `c-archive`, artifacts src/taskdagger/archive.hy, tests/adapters/archive.hy
- Signature: archive-lookup(archive: str, model: Model, contract-id: str, conventions: list[str] = ()) -> Lookup(verdict: str, short-hash: str|None, matched: list[str])
- Invariant: []

### f-archive-reindex

- Owner: `c-archive`, artifacts src/taskdagger/archive.hy, tests/adapters/archive.hy
- Signature: archive-reindex(archive: str) -> int, entries indexed; rewrites index.tdg atomically
- Invariant: []

### f-archive-save

- Owner: `c-archive`, artifacts src/taskdagger/archive.hy, tests/adapters/archive.hy
- Signature: archive-save(archive: str, model: Model, contract-id: str, evidence: list[Evidence], conventions: list[str] = (), work-order: str = '', implementation-ref: str = '', executor-authored: bool = False, force: bool = False, now: str = utc-now()) -> str short hash
- Invariant: []

### f-bundle-fields

- Owner: `c-lint-contract`, artifacts src/taskdagger/lint_contract.hy
- Signature: bundle-fields(signature: Node, side: 'in'|'out') -> list[str]|None; None when the signature is not (-> (bundle ...) (bundle ...)); the row variable after | is not a field
- Invariant: []

### f-check-abc

- Owner: `c-freeze-context`, artifacts src/taskdagger/freeze_context.hy
- Signature: check-abc(model: Model, contract: Form, registry: dict[str, list[str]]|None) -> list[Diagnostic]  ; method names must occur as symbols or keywords anywhere in the signature
- Invariant: []

### f-check-assembly

- Owner: `c-freeze-assembly`, artifacts src/taskdagger/freeze_assembly.hy
- Signature: check-assembly(model: Model) -> list[Diagnostic]  ; whole-suite assembly validators: C296 a consumer 'requires field F' bound downstream of a producer chain whose field sets drop F, C297 'requires field F' where the producer says 'transient F'
- Invariant: []

### f-check-contract-json

- Owner: `c-aliases`, artifacts src/taskdagger/aliases.hy, tests/adapters/aliases.hy
- Signature: check-contract-json(contract: dict) -> list[Diagnostic]; run on a normalised contract
- Invariant: []

### f-check-conventions

- Owner: `c-freeze-context`, artifacts src/taskdagger/freeze_context.hy
- Signature: check-conventions(model: Model, contract: Form) -> list[Diagnostic]  ; C290 for applies-to ids that do not resolve, C291 info per convention applying to this contract
- Invariant: []

### f-check-cross-ref

- Owner: `c-freeze-fields`, artifacts src/taskdagger/freeze_fields.hy
- Signature: check-cross-ref(model: Model, contract: Form) -> list[Diagnostic]  ; C209 C210 C211
- Invariant: []

### f-check-field-backing

- Owner: `c-freeze-fields`, artifacts src/taskdagger/freeze_fields.hy
- Signature: check-field-backing(model: Model, contract: Form) -> list[Diagnostic]  ; C209 C230
- Invariant: []

### f-check-file-index

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: check-file-index(manifest: dict, root: str) -> list[Diagnostic]; () when file-index is disabled
- Invariant: []

### f-check-filter

- Owner: `c-freeze-fields`, artifacts src/taskdagger/freeze_fields.hy
- Signature: check-filter(model: Model, contract: Form) -> list[Diagnostic]  ; producer field set must be a subset of the filter's accepts set (C250 C251)
- Invariant: []

### f-check-fixture-form

- Owner: `c-freeze-fields`, artifacts src/taskdagger/freeze_fields.hy
- Signature: check-fixture-form(model: Model, contract: Form) -> list[Diagnostic]  ; structural only, never executes (C240-C242)
- Invariant: []

### f-check-form

- Owner: `c-vocab`, artifacts src/taskdagger/vocab.hy
- Signature: check-form(vocab: Vocab, node: Node, allowed: frozenset[str]|None = None, path: str = '') -> list[Diagnostic]
- Invariant: []

### f-check-libraries

- Owner: `c-freeze-context`, artifacts src/taskdagger/freeze_context.hy
- Signature: check-libraries(model: Model, contract: Form) -> list[Diagnostic]  ; each 'external NAME' invariant needs a (library NAME :version :verified-at) entry (C260 warning)
- Invariant: []

### f-check-plan

- Owner: `c-plan-check`, artifacts src/taskdagger/plan_check.hy, tests/adapters/plan_check.hy
- Signature: check-plan(model: Model, plan: Plan, manifest: Manifest|None = None) -> list[Diagnostic]
- Invariant: []

### f-check-ports

- Owner: `c-freeze-fields`, artifacts src/taskdagger/freeze_fields.hy
- Signature: check-ports(model: Model, contract: Form) -> list[Diagnostic]  ; every bind naming this contract: a from port must be in its OUT field set, a to port in its IN field set (C255); reuses c-lint-contract bundle-fields
- Invariant: []

### f-check-preconditions

- Owner: `c-freeze-fields`, artifacts src/taskdagger/freeze_fields.hy
- Signature: check-preconditions(model: Model, contract: Form) -> list[Diagnostic]  ; C201-C206
- Invariant: []

### f-check-review

- Owner: `c-freeze-context`, artifacts src/taskdagger/freeze_context.hy
- Signature: check-review(model: Model, contract: Form) -> list[Diagnostic]  ; :review required (C280); review by equal to the :meta :parties provider is C281; the default reviewer is a consuming party
- Invariant: []

### f-check-satisfiable

- Owner: `c-freeze-context`, artifacts src/taskdagger/freeze_context.hy
- Signature: check-satisfiable(model: Model, contract: Form, evidence: list[Evidence]|None) -> list[Diagnostic]  ; None gives C271 info; any failing item for this contract gives C270 naming its label
- Invariant: []

### f-check-value

- Owner: `c-vocab`, artifacts src/taskdagger/vocab.hy
- Signature: check-value(vocab: Vocab, type: Type, node: Node, path: str) -> list[Diagnostic]
- Invariant: []

### f-children

- Owner: `c-model`, artifacts src/taskdagger/model.hy
- Signature: children(model: Model, contract-id: str) -> list[Form]
- Invariant: []

### f-chunk-events

- Owner: `c-state`, artifacts src/taskdagger/state.hy, tests/adapters/state.hy
- Signature: apply-event as above, observed through chunk statuses
- Invariant: []

### f-collect-macros

- Owner: `c-expand`, artifacts src/taskdagger/expand.hy, tests/adapters/expand.hy
- Signature: collect-macros(model: Model) -> tuple[MacroTable, list[Diagnostic]]
- Invariant: []

### f-communities

- Owner: `c-graph`, artifacts src/taskdagger/graph.hy
- Signature: communities(nodes, edges) -> list[list[str]]
- Invariant: []

### f-contract-check

- Owner: `c-lint-contract`, artifacts src/taskdagger/lint_contract.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: []

### f-contract-digest

- Owner: `c-expand`, artifacts src/taskdagger/expand.hy, tests/adapters/expand.hy
- Signature: contract-digest(expansion: Expansion, id: str, hasher: Callable[[Node], str]) -> str
- Invariant: []

### f-contract-to-form

- Owner: `c-bridge`, artifacts src/taskdagger/bridge.hy, tests/adapters/bridge.hy
- Signature: contract-to-form(contract: dict) -> tuple[SList, list[Diagnostic]]
- Invariant: []

### f-critical-path

- Owner: `c-graph`, artifacts src/taskdagger/graph.hy
- Signature: critical-path(nodes, edges, weights=None) -> dict(path: list[str], length: int)
- Invariant: []

### f-defaults

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: defaults() -> Manifest (a fresh dict each call)
- Invariant: []

### f-derive-plan

- Owner: `c-plan`, artifacts src/taskdagger/plan.hy, tests/adapters/plan.hy
- Signature: derive-plan(model: Model, project-id: str|None = None, manifest: dict|None = None) -> tuple[Plan, list[Diagnostic]]
- Invariant: []

### f-digest

- Owner: `c-writer`, artifacts src/taskdagger/writer.hy
- Signature: digest(node: Node) -> str  (64 hex chars)
- Invariant: []

### f-digest-forms

- Owner: `c-writer`, artifacts src/taskdagger/writer.hy
- Signature: digest-forms(nodes: list[Node]) -> str  = sha256 of canonical forms joined by a single newline
- Invariant: []

### f-dual-check

- Owner: `c-hyreader`, artifacts src/taskdagger/hyreader.hy
- Signature: dual-check(text: str, origin: str = "<text>") -> list[Diagnostic]
- Invariant: []

### f-expand-tree

- Owner: `c-expand`, artifacts src/taskdagger/expand.hy, tests/adapters/expand.hy
- Signature: expand-tree(model: Model, macros: MacroTable, generators: tuple = ()) -> Expansion
- Invariant: []

### f-expanded

- Owner: `c-expand`, artifacts src/taskdagger/expand.hy, tests/adapters/expand.hy
- Signature: expanded(model: Model) -> tuple[Model, Expansion|None]
- Invariant: []

### f-expansion-digest

- Owner: `c-expand`, artifacts src/taskdagger/expand.hy, tests/adapters/expand.hy
- Signature: expansion-digest(expansion: Expansion) -> str
- Invariant: []

### f-field

- Owner: `c-model`, artifacts src/taskdagger/model.hy
- Signature: field(form: Form, name: str, default=None) -> Node|default
- Invariant: []

### f-find-cycle

- Owner: `c-graph`, artifacts src/taskdagger/graph.hy
- Signature: find-cycle(nodes, edges) -> list[str]|None
- Invariant: []

### f-freeze-record

- Owner: `c-tree`, artifacts src/taskdagger/tree.hy, tests/adapters/tree.hy
- Signature: freeze-record(root: str, root-info: Root|None = None) -> tuple[dict[str, dict], list[Diagnostic]]
- Invariant: []

### f-get-setting

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: get-setting(manifest: dict, key: str) -> value at the dotted key path; KeyError for an unknown key
- Invariant: []

### f-governing

- Owner: `c-freeze-assembly`, artifacts src/taskdagger/freeze_assembly.hy
- Signature: governing(constraints: list[dict(kind: 'frozen-contract'|'convention'|'label', source: str, key: str, value: str)], subject: str) -> tuple[dict|None, list[Diagnostic]]  ; precedence frozen-contract > convention > label; labels never constrain; frozen-contract vs convention on one key with different values is C299 and no winner
- Invariant: []

### f-hash-input-from-form

- Owner: `c-hashing`, artifacts src/taskdagger/hashing.hy
- Signature: hash-input-from-form(model: Model, contract: Form) -> HashSubset
- Invariant: []

### f-hash-input-from-json

- Owner: `c-hashing`, artifacts src/taskdagger/hashing.hy
- Signature: hash-input-from-json(contract: dict, to-form: Callable[[dict], tuple[Node, list[Diagnostic]]]) -> HashSubset; to-form is injected (the caller passes the legacy bridge's contract-to-form)
- Invariant: []

### f-hash-v2

- Owner: `c-hashing`, artifacts src/taskdagger/hashing.hy
- Signature: hash-v2(subset: HashSubset) -> HashResult
- Invariant: []

### f-human-gates

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: human-gates(manifest: dict, task-ids: list[str]) -> list[str], sorted ids matching any gate pattern
- Invariant: []

### f-ids

- Owner: `c-model`, artifacts src/taskdagger/model.hy
- Signature: ids(node: Node|None) -> list[str]
- Invariant: []

### f-init-layout

- Owner: `c-store`, artifacts src/taskdagger/store.hy, tests/adapters/store.hy
- Signature: init-layout(root: str) -> dict[str, str] of name -> root-relative path; creates missing directories, idempotent
- Invariant: []

### f-json-to-tree

- Owner: `c-bridge`, artifacts src/taskdagger/bridge.hy, tests/adapters/bridge.hy
- Signature: json-to-tree(dag: dict) -> tuple[list[SList], list[Diagnostic]]
- Invariant: []

### f-legacy-object

- Owner: `c-bridge`, artifacts src/taskdagger/bridge.hy, tests/adapters/bridge.hy
- Signature: legacy-object?(node: Node) -> bool
- Invariant: []

### f-level-rank

- Owner: `c-lint-contract`, artifacts src/taskdagger/lint_contract.hy
- Signature: level-rank(level: str) -> int; project 4, module 3, class 2, method 1, function 1
- Invariant: []

### f-levels

- Owner: `c-graph`, artifacts src/taskdagger/graph.hy
- Signature: levels(nodes, edges) -> dict(levels: dict[str, int], unplaced: list[str])
- Invariant: []

### f-load-expanded

- Owner: `c-expand`, artifacts src/taskdagger/expand.hy, tests/adapters/expand.hy
- Signature: load-expanded(root: str, vocab: Vocab|None = None) -> tuple[Model, list[Diagnostic]]
- Invariant: []

### f-load-forms

- Owner: `c-loader`, artifacts src/taskdagger/loader.hy
- Signature: load-forms(named: dict[str, list[Node]], root: str = '.', vocab: Vocab|None = None) -> tuple[Model, list[Diagnostic]]
- Invariant: []

### f-load-json-forms

- Owner: `c-bridge`, artifacts src/taskdagger/bridge.hy, tests/adapters/bridge.hy
- Signature: load-json-forms(path: str, allow-conflict: bool = False) -> tuple[list[SList], list[Diagnostic]]; reads UTF-8 JSON, runs c-aliases normalise (diagnostics kept), then json-to-tree; the loader's entry for *.json (F-bridge-02)
- Invariant: []

### f-load-manifest

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: load-manifest(root: str, profile: str|None = None, cli: dict|None = None) -> tuple[Manifest, list[Diagnostic]]
- Invariant: []

### f-load-state

- Owner: `c-store`, artifacts src/taskdagger/store.hy, tests/adapters/store.hy
- Signature: load-state(root: str) -> dict
- Invariant: []

### f-load-suite

- Owner: `c-loader`, artifacts src/taskdagger/loader.hy
- Signature: load-suite(root: str, vocab: Vocab|None = None) -> tuple[Model, list[Diagnostic]]
- Invariant: []

### f-load-texts

- Owner: `c-loader`, artifacts src/taskdagger/loader.hy
- Signature: load-texts(texts: dict[str, str], vocab: Vocab|None = None) -> tuple[Model, list[Diagnostic]]
- Invariant: []

### f-load-vocab

- Owner: `c-vocab`, artifacts src/taskdagger/vocab.hy
- Signature: load-vocab(paths: list[str]|None = None) -> Vocab; None loads every *.tdg in the package vocab directory
- Invariant: []

### f-merge-layers

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: merge-layers(layers: list[dict]) -> dict; never mutates its inputs
- Invariant: []

### f-migrate-tdag

- Owner: `c-migrate`, artifacts src/taskdagger/migrate.hy, tests/adapters/migrate.hy
- Signature: migrate-tdag(tdag: dict) -> tuple[list[SList], dict|None, list[Diagnostic]] = json-to-tree of migrate-to-json's dag; diagnostics of both concatenated
- Invariant: []

### f-migrate-to-json

- Owner: `c-migrate`, artifacts src/taskdagger/migrate.hy, tests/adapters/migrate.hy
- Signature: migrate-to-json(tdag: dict) -> tuple[dict|None, dict|None, list[Diagnostic]]  (taskdagger dag, report, diagnostics)
- Invariant: []

### f-mock-table

- Owner: `c-freeze-assembly`, artifacts src/taskdagger/freeze_assembly.hy
- Signature: mock-table(model: Model, contract-id: str) -> list[dict(input, output|error)]  ; mocks for cross-pool consumers derived from the shared contract fixtures, in fixture order, never hand-rolled
- Invariant: []

### f-new-state

- Owner: `c-state`, artifacts src/taskdagger/state.hy, tests/adapters/state.hy
- Signature: new-state(plan: Plan, model: Model, manifest: dict|None = None, now: str = utc-now(), ready-fn = ready-tasks (called as ready-fn(plan, state))) -> dict
- Invariant: []

### f-newly-ready

- Owner: `c-state`, artifacts src/taskdagger/state.hy, tests/adapters/state.hy
- Signature: newly-ready(before: dict, after: dict) -> list[str], sorted ids ready in after and not ready in before (BG-003)
- Invariant: []

### f-normalise

- Owner: `c-aliases`, artifacts src/taskdagger/aliases.hy, tests/adapters/aliases.hy
- Signature: normalise(dag: dict, allow-conflict: bool = False) -> tuple[dict, list[Diagnostic]]
- Invariant: []

### f-of-head

- Owner: `c-model`, artifacts src/taskdagger/model.hy
- Signature: of-head(model: Model, head: str) -> list[Form] in file then position order
- Invariant: []

### f-ordering-steps

- Owner: `c-lint-contract`, artifacts src/taskdagger/lint_contract.hy
- Signature: ordering-steps(sequence: Node) -> list[list[str]], the ids of each top-level step in order (a par step lists all its ids; seq and gate steps are flattened in order; a gate step contributes its rest items, never its condition)
- Invariant: []

### f-orphans

- Owner: `c-tree`, artifacts src/taskdagger/tree.hy, tests/adapters/tree.hy
- Signature: orphans(root: str, root-info: Root) -> list[Diagnostic]
- Invariant: []

### f-plan-critical-path

- Owner: `c-plan`, artifacts src/taskdagger/plan.hy, tests/adapters/plan.hy
- Signature: critical-path(plan: Plan) -> tuple[list[str], int]: task ids on the heaviest path and its total effort
- Invariant: []

### f-plan-to-data

- Owner: `c-plan`, artifacts src/taskdagger/plan.hy, tests/adapters/plan.hy
- Signature: plan-to-data(plan: Plan) -> Node
- Invariant: []

### f-plist

- Owner: `c-model`, artifacts src/taskdagger/model.hy
- Signature: plist(node: SList) -> dict[str, Node]
- Invariant: []

### f-preflight

- Owner: `c-state`, artifacts src/taskdagger/state.hy, tests/adapters/state.hy
- Signature: preflight(plan: Plan, state: dict|None, manifest: dict, root: str) -> list[Diagnostic]; boundary checks per chunk in plan order, then fixture evidence per contract in id order, then stubs; state None gives exactly one S040 (subject "state") and no other check
- Invariant: []

### f-reachable

- Owner: `c-graph`, artifacts src/taskdagger/graph.hy
- Signature: reachable(nodes, edges, start: str) -> list[str]
- Invariant: []

### f-reached-files

- Owner: `c-tree`, artifacts src/taskdagger/tree.hy, tests/adapters/tree.hy
- Signature: reached-files(root-info: Root) -> list[str]
- Invariant: []

### f-read-file

- Owner: `c-reader`, artifacts src/taskdagger/reader.hy
- Signature: read-file(path: str) -> list[Node]; origin is path exactly as given; file decoded as UTF-8 (UnicodeDecodeError propagates)
- Invariant: []

### f-read-hy

- Owner: `c-hyreader`, artifacts src/taskdagger/hyreader.hy
- Signature: read-hy(text: str, origin: str = "<text>") -> list[Node]
- Invariant: []

### f-read-hy-source

- Owner: `c-hyreader`, artifacts src/taskdagger/hyreader.hy
- Signature: read-hy-source(text: str, origin: str = "<text>") -> list[Node]
- Invariant: []

### f-read-json

- Owner: `c-bridge`, artifacts src/taskdagger/bridge.hy, tests/adapters/bridge.hy
- Signature: read-json(path: str) -> dict; the UTF-8 JSON object at PATH, unchanged
- Invariant: []

### f-read-root

- Owner: `c-tree`, artifacts src/taskdagger/tree.hy, tests/adapters/tree.hy
- Signature: read-root(root: str, vocab: Vocab|None = None) -> tuple[Root|None, list[Diagnostic]]
- Invariant: []

### f-read-text

- Owner: `c-reader`, artifacts src/taskdagger/reader.hy
- Signature: read-text(text: str, origin: str = "<text>") -> list[Node]
- Invariant: []

### f-ready-tasks

- Owner: `c-readiness`, artifacts src/taskdagger/readiness.hy, tests/adapters/readiness.hy
- Signature: ready-tasks(plan: Plan, state: dict) -> list[str]
- Invariant: []

### f-reconcile

- Owner: `c-state`, artifacts src/taskdagger/state.hy, tests/adapters/state.hy
- Signature: reconcile(state: dict, live-workers: list[str], now: str) -> list[Diagnostic]
- Invariant: []

### f-record-adoption

- Owner: `c-archive`, artifacts src/taskdagger/archive.hy, tests/adapters/archive.hy
- Signature: record-adoption(archive: str, model: Model, contract-id: str, fulfillment-short: str, candidate: str, evidence: list[Evidence], now: str) -> dict; atomically writes the canonical adoption mapping without modifying the source entry
- Invariant: []

### f-records-dir

- Owner: `c-tree`, artifacts src/taskdagger/tree.hy, tests/adapters/tree.hy
- Signature: records-dir(root: str) -> str
- Invariant: []

### f-records-path

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: records-path(root: str, value: str) -> str, ROOT-relative
- Invariant: A path setting (stubs.output-path, fixture-runner.report-path, wash.record-path) and every records-relative default (the AAR dir, work-orders, contract-archive) is ROOT-relative; a leading .taskdagger means RECORDS (cv-records), c-tree records-dir(root), so a root with (records :dir "records") keeps every record there; any other value comes back unchanged without a trailing slash. TypeError when root or value is not a str.

### f-replay-events

- Owner: `c-state`, artifacts src/taskdagger/state.hy, tests/adapters/state.hy
- Signature: replay-events(plan: Plan, model: Model, events: list[dict], manifest: dict|None = None, created-at: str) -> tuple[dict, list[Diagnostic]]; equals folding apply-event over new-state, each event applied at its recorded at
- Invariant: []

### f-replay-report

- Owner: `c-archive`, artifacts src/taskdagger/archive.hy, tests/adapters/archive.hy
- Signature: replay-report(archive: str, model: Model, plan: Plan) -> list[dict] {task verdict verify-chunk} in plan task order
- Invariant: []

### f-resume

- Owner: `c-state`, artifacts src/taskdagger/state.hy, tests/adapters/state.hy
- Signature: resume(state: dict, now: str = utc-now()) -> dict; every in_progress task becomes ready, attempts unchanged, dispatch cleared, one resume event appended
- Invariant: []

### f-save-state

- Owner: `c-store`, artifacts src/taskdagger/store.hy, tests/adapters/store.hy
- Signature: save-state(root: str, state: dict, expected-revision: int|None) -> int
- Invariant: []

### f-schema-check

- Owner: `c-aliases`, artifacts src/taskdagger/aliases.hy, tests/adapters/aliases.hy
- Signature: schema-check(dag: dict, allow-conflict: bool = False) -> SchemaReport(tasks: int, with-contract-ids: tuple[int, int], contract-ready: tuple[int, int], mapped: dict[str, int], conflicts: int, diagnostics: list[Diagnostic]); pairs are (before, after)
- Invariant: []

### f-short-hash

- Owner: `c-hashing`, artifacts src/taskdagger/hashing.hy
- Signature: short-hash(full: str) -> str  = first 16 chars; full must be 64 lowercase hex
- Invariant: []

### f-signature-hash

- Owner: `c-hashing`, artifacts src/taskdagger/hashing.hy
- Signature: signature-hash(contract: HashSubset, recipe: int) -> HashResult
- Invariant: []

### f-task-settings

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: task-settings(manifest: dict, task-id: str, cli: dict|None = None) -> dict, after matching task-overrides in order and then cli. Keys: readiness <- readiness, retry-max <- retry.max, wash <- wash.worker, drone <- false unless overridden, drone-provider <- drone.default-provider, drone-max-rounds <- that provider's max-rounds or nil, mode <- enforcement.per-contract[id] else enforcement.mode; task-overrides :settings use these same flat keys.
- Invariant: []

### f-topo-order

- Owner: `c-graph`, artifacts src/taskdagger/graph.hy
- Signature: topo-order(nodes, edges) -> dict(order: list[str], cycle: list[str]|None)
- Invariant: []

### f-tree-to-json

- Owner: `c-bridge`, artifacts src/taskdagger/bridge.hy, tests/adapters/bridge.hy
- Signature: tree-to-json(model: Model) -> dict
- Invariant: []

### f-utc-now

- Owner: `c-fsutil`, artifacts src/taskdagger/fsutil.hy
- Signature: utc-now() -> str like 2026-12-22T03:04:47Z
- Invariant: []

### f-validate-manifest

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: validate-manifest(manifest: dict) -> list[Diagnostic]
- Invariant: []

### f-verify-hashes

- Owner: `c-archive`, artifacts src/taskdagger/archive.hy, tests/adapters/archive.hy
- Signature: verify-hashes(archive: str) -> list[Diagnostic], one per bad entry, sorted by subject; the CLI exits nonzero when any is an error
- Invariant: []

### f-verify-state

- Owner: `c-state`, artifacts src/taskdagger/state.hy, tests/adapters/state.hy
- Signature: verify-state(state: dict, plan: Plan) -> list[Diagnostic]
- Invariant: []

### f-visible-outputs

- Owner: `c-state`, artifacts src/taskdagger/state.hy, tests/adapters/state.hy
- Signature: visible-outputs(state: dict) -> list[str], sorted task ids whose chunk is verified (or that have no chunk) and that are completed
- Invariant: []

### f-write-canonical

- Owner: `c-writer`, artifacts src/taskdagger/writer.hy
- Signature: write-canonical(node: Node) -> str
- Invariant: []

### f-write-pretty

- Owner: `c-writer`, artifacts src/taskdagger/writer.hy
- Signature: write-pretty(nodes: list[Node], width: int = 100) -> str: forms separated by a blank line; a list that fits in width stays on one line, otherwise head and first arg on the first line and each keyword field on its own line indented two spaces
- Invariant: []

### f-write-source

- Owner: `c-writer`, artifacts src/taskdagger/writer.hy
- Signature: write-source(node: Node) -> str
- Invariant: []


## Fixtures
Every fixture must pass.

Contract `i-t4-legacy`:
```lisp
(fixture "sift round trip through text" :input (:check "roundtrip" :path "tests/data/t4/sift-dag.json") :expected-output true :notes "json-to-tree, write-canonical to a .tdg text, read-text and load-texts, tree-to-json; compare canonical JSON with the file's. sift-dag.json is a verbatim copy of prototypes-scratchpad/sift/build/dag.json")
(fixture "sift normalised then bridged" :input (:check "normalised-roundtrip" :path "tests/data/t4/sift-dag.json") :expected-output true :notes "normalise, then the same round trip on the normalised dict")
(fixture "migrated sample round trip" :input (:check "migrate-roundtrip" :path "tests/data/t4/tdag-sample.json") :expected-output true :notes "migrate-to-json, then the round trip; also asserts load-texts gives no error diagnostics")
(fixture "json contract hashes as its bridge form" :input (:check "hash-pair" :path "tests/data/t4/sift-dag.json") :expected-output true :notes "adapter: for every contract object in the file, c-hashing hash-input-from-json with to-form = bridge contract-to-form equals hash-input-from-form of the converted form, and hash-v2 of both match (dc-hash-encoding)")
(fixture "dragonglass frozen 29 not falsely rejected" :input (:check "freeze-no-false-reject" :path "tests/data/t4/dragonglass/frozen-contracts.json") :expected-output () :notes "adapter imports the 29 contract objects via c-bridge contract-to-form, runs every c-freeze-fields and c-freeze-context check on each with no evidence and no registry, and returns error-severity codes in C210-C297, excluding the evidence and review codes C270, C271, C280, C281; expected none (dc-t2c-dragonglass, F-contracts-10)")
(fixture "unknown check" :input (:check "nope" :path "tests/data/t4/sift-dag.json") :expected-error KeyError)
```

## Semantic Conventions
- `cv-time` (timezone): Timestamps are UTC ISO 8601 with a Z suffix.
- `cv-encoding` (encoding): All text is UTF-8; canonical forms end without a trailing newline.
- `cv-index` (index-base): Line and column numbers are 1-based.
- `cv-build-language` (other): Language: Hy 1.3.1 on Python 3.9 or later. The runtime dependency closure is hy==1.3.1 only; tests use pytest. Add no other dependency.
- `cv-build-package` (other): Package taskdagger in src layout: each module is the file NAME.hy in the taskdagger package folder under src. Import Hy before importing any .hy module from Python.
- `cv-build-adapters` (other): A fixture :entry pkg.mod:name names a Hy function, name hy-mangled (kind-of becomes kind_of). Adapters live at tests/adapters/MODULE.hy (MODULE is the module name with - replaced by _), one per module, owned by that module's builder.
- `cv-build-fixture-input` (other): A fixture :input is a keyword plist passed as keyword arguments to the :entry (keys hy-mangled; () means no arguments). true and false become bools, nil None, keyword-only lists dicts, other lists lists; other atoms stay nodes.
- `cv-build-fixture-compare` (other): Results compare as data: the result goes through to-data (None to nil, bool to true or false, list and tuple to list, dict to a sorted plist, dataclass to (TypeName :field value ...), Diagnostic to (Diagnostic :code :severity :subject) with :subject omitted when None) and is compared as canonical text with :expected-output. A list made only of Diagnostic forms compares as a multiset.
- `cv-build-fixture-error` (other): An :expected-error names the exception class, optionally with a code: (ReadError "R002") means class name ReadError and .code equal to R002. An adapter never raises itself; it passes error inputs straight to the function under test.
- `cv-build-paths` (other): Paths are relative to the project folder that holds the suite root and the package. Test data lives under tests/data/tN/ (N the tier) and is created by the first task whose fixtures name it. No file contains an absolute or home path.
- `cv-build-short-hash` (other): Short hashes are 16 hex characters, the first 16 of the full sha256.
- `cv-build-tests` (other): Unit tests run from the project folder with .venv/bin/python -m pytest TEST-PATH. Run sh tools/venv.sh once first: it creates .venv with hy 1.3.1 and pytest and editable-installs the package.
- `cv-build-report` (other): A unit's report goes to build/reports/TASK-ID.md: first line done or stuck, then the files written, the acceptance commands' output and, when stuck, every blocker found, not just the first.
Where a convention and a contract in the work order disagree, the contract governs, and the disagreement is a defect in one of them: report stuck rather than resolving it yourself, because a silent resolution hides the defect until integration.

## How-Nots
- `hn-two-schemas`: orchestrator.md and contracts.md described contracts differently and the CLI read a third mix. One canonical shape; aliases only at the bridge.

## Composability Requirements
- Composability is structural, not cosmetic: single responsibility, independently testable, dependencies injected, state separate from computation, helpers extractable. The contract is the complexity budget.

## Testing Requirements
Test path: tests/t4/test_legacy_integration.py
- Tests are part of this task, not a follow-up: the task is not done until they pass. They cover only this task's own artifacts (tests/t4/test_legacy_integration.py, tests/adapters/t4_legacy.hy).
- Test scope: assert over your own artifacts only. Do not scan directories other tasks will write into: a test that asserts the exact contents of a shared directory fails the moment a later task adds a file. Where you own a repo-wide invariant (a layout contract), assert the invariant (superset, boundary), not a snapshot of current contents.
- The contract fixtures are the floor of your test suite, not the ceiling: beyond them, write unit tests for internal correctness, meaning state transitions, side effects, sub-component interactions and semantic alignment with the conventions.
- Prefer tests that set up a realistic condition with exactly one provably correct outcome, so any deviation, from any failure mode anticipated or not, registers as a failure: one correct alignment state, infinitely many detectable wrongs. Avoid tests that only check whether one specific thing went wrong one specific way.

## Write Safety
- Write existing files atomically: write a temporary file, then rename it.
- If write, swap and cleanup fit in one tool call, write atomically everywhere. If the swap needs a separate call, use atomic writes strategically: every tool call re-sends your whole context, so a separate swap roughly doubles the write's token cost; weigh your token, quota and context situation first.
- For a very large write that quota or tokens could cut off midway, split it into several smaller appends or parts, so an interruption loses one part, not the whole operation.

## Chunk Context
- Chunk: `c-t4-legacy`
- Members: `c-aliases`, `c-bridge`, `c-migrate`
- Boundary contracts: none
- Cross-chunk stubs consumed: none
- Verification task: `i-t4-legacy`

## Files
This order is generated from the tree alone, so it lists no file: read each artifact before you change it.

## Spec Citations
- wt-bridge
  text: Map legacy dag.json and contracts losslessly to and from the tree, normalising field aliases and the orchestrator contract shape, and migrate tdag DAGs.
  why chain: wt-bridge -> w-portable -> w-durable
- w-portable
  text: Work must be movable and reusable anywhere: no hard-coded home paths, every unit self-contained, every dependency declared.
  type 0 source: type 0 saved memory (stated)
  type 0 quote: "Portability always: no hardcoded home paths, self-contained units"
- w-durable
  text: A contract outlives every implementation written for it. Fulfilled contracts are the durable unit of value: they can be cached, replayed and reused across projects, while implementations are disposable proofs that the contract can be met.
  type 0 source: claude.ai chat aad05add (Python LSP integration), 2026-10-26 t42, Taskdagger Revisions artifact section 1
  type 0 quote: "rock solid clean code which is endlessly reusable and easily debuggable would more than offset the contract size"
- cv-records
  why: w-one-source and wt-tree: one records dir that the root names keeps every run record reachable from the root (dc-redo-tree).
  rule: ROOT/.taskdagger in any contract means RECORDS, the directory the root's (records :dir ...) names, default .taskdagger (resolved from the root by records-dir). Records are id-keyed s-expression files written by the tool, never authored and never JSON.
- dc-fix6-A
  chose: maturity-in-record-and-runnable-tree
  why: Fix round 6, group A (build/review/r6a.md all findings, r6d blocker 1, r6c-5, r6c-7; shared decisions S1, S2, S5 of the fix6 brief, executor). Contracts are compiled from the one tree and locked to it (wt-expand, 09:48), so their gate outcomes live in the freeze record the gate writes, and the record holds the whole expanded contract's digest; the tree's predicates and citations are code and run (09:41); conventions trace to a type 0 or need node (10:21).
- dc-fix6-D
  chose: cli-runs-from-the-project-folder
  why: Fix round 6, group D (reviews r6d; brief shared decision S3): the CLI runs from the project directory, finds the root at ./design/suite.tdg else ./suite.tdg, and resolves path arguments against the working directory; only tree-internal defaults are root-relative (dc-suite-root keeps the design folder as the root). The rest closes the end-to-end journey r6d walked: a legacy dag.json reaches a build, lint refuses what every command refuses, evidence is checked against its subject, and pack carries the run records.
- dc-fix6-b
  chose: plan-state-and-work-orders-follow-the-tree
  why: Fix round 6, group B (reviews r6b-1 to r6b-10, executor brief fix6). Each item restores what the contract or type 0's rulings already said: the lifecycle closes on the project's own design, work-order prose comes from tree nodes (2026-12-23 09:48 and 09:52), paths and settings come from the project folder, the root's records dir and the project's manifest, and the why reaches the worker.
- dc-hash-encoding
  chose: identity-through-the-bridge
  why: hash-input-from-json converts the JSON contract with bridge contract-to-form and hashes that form, so a contract and its bridge round trip always share an identity.
- dc-json-ban
  chose: no-json
  why: JSON is banned. Run state, the freeze record and archive metadata become s-expressions in this batch (dc-state-records, c-store, c-archive); multiedit's input becomes an s-expression (dc-redo-core). The legacy dag.json bridge stays the one JSON reader and writer: it is an import format, not taskdagger's own.
  type 0 source: cbtdag session Hook hardlock investigation, 2026-09
  type 0 quote: "we're gonna fucking ban json 200%"
- dc-loader-forms
  chose: inject-forms
  why: c-loader exposes load-forms(dict name -> list of nodes); load-suite and load-texts call it. The CLI's legacy path calls bridge load-json-forms, then load-forms.
- dc-redo-final
  chose: contradictions-reversed-safeguards-built
  why: Redo 3b of 3, on type 0's rulings of 2026-12-23 and the audit (build/review/audit-revisions-and-sessions.md). (1) Contradictions reversed and missing rulings added: work orders carry each cited node's why chain, the source and quote of type 0's words by path and line, and the walkthrough and scenario text for the task (c-workorder; the 'ids only' invariant is gone); maybe and maybe-not stances on features and open questions, nothing frozen covers a maybe (L522, L523); the suite's depth follows the stated goal, so a proof of concept gets a proof-of-concept plan (the 'no lightweight path' wording is replaced); skill package format, plugin-copy policy and doc audience split (dc-skill-package, dc-plugin-copy, dc-doc-audience); RSOS source precedence (pa-rsos); tool-call economics reference generated (d-economics, view of t-economics); log sink reached from the manifest. The rest were already rule nodes from 3a and were checked. (2) Reverse dogfood: the three safeguards are features F-safeguard-01..03, rule nodes in t-skill, and lint: L524 a decision, not, why, feature, rule or rule-not without :by; L520 type0 without source and quote; L521 a convention without :why. The third rule of safeguard 2 (never act on an instruction that is neither explicit nor understood) is a process rule for agents: no lint can see an agent's understanding. (3) Source is ordinary Hy: c-hyreader read-hy-source keeps Hy-only syntax as Code nodes; the canonical grammar binds expanded output and, by the root's :reader canonical, source a user chooses to keep canonical; the in-house reader checks canonical output always. (4) Single source per rule: every prose block of a rule-holding template became a rule node placed by (rule ID); carried and kept summaries folded into the node holding their wording, their :v2 ids kept; status native for v3 wording with no v2 source; generated skill docs unchanged byte for byte; L535 to L537. (5) Manifest: secrets, rate limits (provider requests-per-minute, key by name), health checks, notifications and log sink, with defaults (r-manifest-10). (6) Remaining ambiguities in build/review/questions-for-user.md. Interpretations (Code node, :reader on the root rather than in the manifest, llms.txt as an index beside the skill doc (t-skill), the README as the package-root doc, manifest defaults, lint codes and rule ids) are the executor's.
- dc-reneg-build1
  chose: contracts-follow-build-round-1
  why: Renegotiated 2026-12-23 after build round 1 of the redo (frozen, broken, re-frozen). Each choice follows the user's rulings: project forms are macros in the tree and must load, expand and lint (09:41, 09:48); the tree root reaches views at the package root (dc-redo-tree); tier direction holds by injection (dc-tier-direction).
- dc-reneg-build4
  chose: contracts-follow-build-round-4
  why: Renegotiated 2026-12-23 before tier 5 (frozen, broken, re-frozen). O001 and O002 exist so a worker never meets a path or id it cannot see; a path is accounted for when the order itself carries it (own outputs, write safety, files, dependency and referenced owners' artifacts, its own test data), and the self-check exempts exactly that. The built self-check over all 90 units then left node text that named files the orders do not carry; that text now names the template or folder instead. The v2-wash preset gains v2's escalate_after_stalled exactly: stalled-run over the yields with v2's window of 6, and v2's stalled notice verbatim after 8 stalled passes, which says so and keeps going. Identity is the canonical s-expression serializer: recipe 1 (JSON text) leaves c-hashing and F-contracts-18 goes out; a legacy JSON contract hashes under recipe 2 only through hash-input-from-json, the bridge path; recipe 2 hashes keep their values and every freeze hash is re-recorded. The skill bundle manifest becomes manifest.tdg. The other json imports in src/ sit in t5 units whose frozen contracts already ban JSON (c-cli, c-commands-common, c-commands-suite, c-commands-exec, c-multiedit); the tier 5 rebuild replaces that code from those contracts.
- dc-reneg-build6
  chose: consumers-read-the-expansion
  why: Renegotiated 2026-12-24 for the last gap between the design and type 0's ruling that the spec compiles directly into contracts, locked to the spec (2026-12-23 09:48): only the freeze read the expanded model, so after the move to macro source the CLI would see no contracts (build/reports m-contracts-to-source.md, i-t5-surface.md; frozen, broken, re-frozen). c-expand gains expanded (moved from c-freeze-assembly) and load-expanded; every reader of contracts or of the tree for derived output loads through load-expanded.
- dc-reneg-r4
  chose: lint-fixture-kinds-shared-by-gate
  why: Renegotiated 2026-12-22 after independent review r4 (build/review/r4.md; frozen, broken, re-frozen; errata in build/errata.md). One fixture-kinds definition in c-lint-contract, reused by c-freeze-fields check-preconditions: :expected-error or a Diagnostic or :severity error|warning in :expected-output is an error fixture, other :expected-output is an output fixture, fixture-file is both, and a checker whose cases all report diagnostics (two or more, one an :expected-output) has both. L304 scans every string at any depth of a form's fields except :fixtures, skipping quoted mentions, so contracts that document the reserved word still pass their own lint (r4-1). L101-L103 subjects name the vocab field (:hierarchy, :ordering, :references; r4-4). L408 checks each contract's ordering on its own (r4-5). Every t2-lint check and lint raise TypeError on a non-Model (r4-3).
- dc-settings
  chose: dotted-settings-from-c-manifest
  why: Settings are read only through c-manifest get-setting(manifest, 'a.b'); keys: readiness, enforcement.mode (spec-only|validated|enforced, default validated), enforcement.chunk-gate (default contract), enforcement.start-on-observed (default false), quality.threshold (int 0..100, default 50, from v2's 0.5).
- dc-t2c-dragonglass
  chose: vendor-frozen-29-test-in-t4
  why: The 29 frozen Dragonglass contracts are vendored verbatim as tests/data/t4/dragonglass/frozen-contracts.json with PROVENANCE.md. i-t4-legacy imports them via c-bridge and runs the freeze checks with no evidence and no registry, expecting no error-severity freeze codes. i-t2-contracts keeps the same regression on taskdagger's own design/ contracts.
- dc-t2c-evidence
  chose: read-contract-and-ok
  why: freeze-check consumes Evidence from c-fixtures as given in t1 (contract, label, ok, detail, actual, at) and reads only contract and ok.
- dc-tier-direction
  chose: inject-upward-dependencies
  why: A lower tier never imports a higher one. Converters, settings and clocks are passed in as parameters; the CLI wires them.
- dc-tiers
  chose: contains-children-are-tiers
  why: Every module contract in the project contract's :contains is a tier and a chunk; ordering only adds edges.
- hn-shim
- wt-archive
  text: Store fulfilled contracts by hash with their evidence and look them up with exact, convention-mismatch, partial and near-miss verdicts.
  why chain: wt-archive -> w-durable
- wt-contracts
  text: Move contracts through observed, provisional, frozen and broken by legal transitions only; refuse to freeze a contract that fails the freeze gate, and explain each failure; promote observed contracts by fixtures or recorded ratification.
  why chain: wt-contracts -> w-parallel -> w-proof -> w-durable
- w-parallel
  text: Work that depends on other work should still start as soon as the interface between them is agreed. Freezing the contract, not finishing the upstream code, is what makes a task ready, so chains of dependent work become pools of parallel work.
- w-proof
  text: A part is done when evidence shows it does what its contract says, not when its author says so. Every part is proven against its fixtures in isolation, and composition is proven again at each chunk and tier boundary.
- wt-expand
  text: Load the tree by walking from the root, macro-expand it, and produce every contract with its fixtures, every fixture stub, every work-order section and every generated doc from the expansion; hash the canonical expanded output for identity and the freeze; fail lint when any expansion output was edited by hand.
  why chain: wt-expand -> w-one-source -> w-why-survives -> w-checkable
  type 0 source: this channel, 2026-12-23 09:48
  type 0 quote: "LOCKED TO THE SPEC ITSELF AND COMPILE DIRECTLY TO FUCKING CONTRACTS"
- w-one-source
  text: When the design, the contracts and the build plan live in separate documents they drift apart, and nothing notices. One tree holds all three, so the plan is derived from the design and cannot disagree with it.
  type 0 source: cbtdag session Session handoff setup, 2026-09-08
  type 0 quote: "writing multiple versions of the data is stupid, it should be one conceptual object which can be traversed"
- w-why-survives
  text: The what is derived from the why, and the how from the what. With the reasons intact, a lost design or a lost plan can be rebuilt; without them nothing can. Reasons, rejected options and their revisit conditions are recorded as first-class parts of the tree and are never generated.
  type 0 source: claude.ai chat 94999792 (Spec linter for citation verification) t24, 2026-10-17
  type 0 quote: "the how is derived from the what, and the what is derived from the why ... with the why, everything else can be rederived"
- w-checkable
  text: Specs fail quietly when their statements cannot be checked: undefined terms, dangling references, claims with no source, prose that names fields the schema lacks. Every statement in the tree is addressable and every reference is checked by code.
- wt-hash
  text: Give every contract a reproducible identity: recipe v2 over the canonical s-expression serialization of the hash-bearing subset, the same for a legacy JSON contract through the bridge, and a signature-only hash for near misses; record the hash at freeze.
  why chain: wt-hash -> w-durable
- wt-lint
  text: Check the tree: references resolve, ids and terms are declared once, nothing cycles, every what serves a why and every how a what, every not has a reason and a revisit condition and is not silently reintroduced, contract structure follows the design/13 rules, scenarios and the walkthrough cover the spec, and names follow the naming rule.
  why chain: wt-lint -> w-checkable -> w-why-survives -> w-design-first
- w-design-first
  text: Building without a settled design turns every misunderstanding into rework. Each part's purpose, interface and failure behaviour is decided and checked before any code for it is written.
- wt-manifest
  text: Load and validate manifests with defaults, profiles and an override order; expose enforcement mode, limits, human gates and providers.
  why chain: wt-manifest -> w-portable -> w-proof
- wt-model
  text: Load a suite into one typed tree with a single id namespace, collecting every error with its file, line and column instead of stopping at the first.
  why chain: wt-model -> w-checkable -> w-one-source
- wt-plan
  text: Derive tasks, dependency edges, chunks and tiers from the project contract's ordering and bindings, and validate the plan: no cycles, every task has a test path and unique artifacts, every tier has an integration task, chunk invariants hold, phases never depend on later phases.
  why chain: wt-plan -> w-one-source -> w-parallel
- wt-read
  text: Read .tdg files into position-tagged nodes under one grammar both an in-house reader and Hy's reader accept, and write any node back in canonical form whose SHA-256 is its identity. Reading never decides whether a form may be evaluated: every form is code that Hy can evaluate and macro-expand.
  why chain: wt-read -> w-one-source -> w-agent-first -> w-checkable
- w-agent-first
  text: Almost every file this system reads or writes is read by an agent, not a person. Formats are built for exact parsing and low token cost; human-facing documents are generated from them.
  type 0 source: type 0 saved memory (stated)
  type 0 quote: "Formats agents read/write optimized for token efficiency and AI ergonomics, not humans"
- wt-ready
  text: Compute which tasks may start under parallel, sequential or hybrid readiness and the contract, stub or verified chunk gate.
  why chain: wt-ready -> w-parallel
- wt-state
  text: Track task and chunk status through legal transitions only, with roll-up, contract break cascades, retries, evidence-backed verification, locked persistence and a consistency check.
  why chain: wt-state -> w-proof -> w-parallel
- wt-tree
  text: Hold a suite as one tree reached from one root form: load it by walking from the root, report any file the root does not reach, pack the whole tree into one literal s-expression file and unpack it back, render every human-facing view from it, and keep run records as id-keyed s-expressions the root points to.
  why chain: wt-tree -> w-one-source -> w-why-survives -> w-agent-first
  type 0 source: cbtdag session Session handoff setup, 2026-09-08
  type 0 quote: "writing multiple versions of the data is stupid, it should be one conceptual object which can be traversed"
- wt-vocab
  text: Define the base language: every base form, its positional arguments and its typed fields, shipped with the tool, with a base macro per form; check any node against a type. Project forms are macro definitions in the tree.
  why chain: wt-vocab -> w-checkable -> w-one-source
- wk-02
  text: 'taskdagger lint --suite greeter' reads every .tdg file with the in-house reader, checks each form against the vocabulary, and builds one tree. A typo ':fro (w1)' is reported as V006 with file, line and column, and the run still lists every other finding.
- wk-03
  text: The user adds whats for formatting and printing, each :for a why, and a how-not 'string concatenation in loops'. Lint now reports only L206 for a why nothing serves yet; adding a what for it clears the warning.
- wk-04
  text: Module contracts c-format and c-print are written with function contracts f-format-name (happy: (:name "ada") gives "Ada"; error: (:name 5) raises TypeError). freeze-check passes; freeze records hash-v2; generate-stub writes a stub that returns "Ada" for that input so c-print can build first.
- wk-05
  text: plan.tdg holds the project contract with (sequence c-format c-print). derive-plan gives two tiers with integration tasks i-format and i-print; check-plan is clean; the manifest sets enforcement.mode validated and quality.threshold 50, and get-setting reads them.
- wk-06
  text: new-state copies the settings into state.policy. Because f-format-name is frozen, ready-tasks returns both f-format-name and f-print-greeting at once: contract-gated parallelism. Each start is a legal transition; completing f-print-greeting needs its report-done first.
- wk-08
  text: Fixture runs are recorded as evidence. verify-chunk on c-format succeeds only after the chunk verification evidence S006 requires exists; archive-save stores f-format-name by hash with its evidence, and a later project's lookup returns hit.
- wk-11
  text: A colleague's v2 dag.json for a third module is loaded with --dag; aliases are normalised, and tree-to-json gives back byte-identical canonical JSON.
- wk-13
  text: Before handing the design to reviewers, the user runs 'taskdagger pack --suite greeter --out greeter.tdgpack': one canonical s-expression file holding suite.tdg and every file its :contains lists, comments included. A reviewer runs 'taskdagger unpack greeter.tdgpack --out review/' and gets the same files. 'taskdagger render-views --check --suite greeter' reports nothing stale, so FEATURES.md and the prose view match the tree.
- wk-14
  text: The greeter suite defines one project macro, (macro fn-contract (ID SIG HAPPY) ...), in a file its root reaches, and writes f-format-name as a call to it. 'taskdagger expand --suite greeter' walks from the root, expands the call to base forms through the base language (its gloss renders, its (check ...) predicate runs, its citation evaluates to a verdict) and writes the contract, its fixture stub and its work-order section under the expansion dir. The user edits the generated contract by hand; 'taskdagger lint --suite greeter' reports L601 for that file, and re-running expand clears it.
- sc-greenfield
  text: A user starts a new project from a one-paragraph intent brief. scaffold-suite writes a suite that loads; the user adds whats, contracts and fixtures; lint reports each missing link until the tree is clean; freeze-check passes the boundary contracts; derive-plan gives tiers; ready lists the first wave; each worker gets a work order and reports done with tests; chunk verification records evidence; the bundle ships.
- sc-worker-lies
  text: A worker reports a task complete without having been started, then reports it again. The state machine refuses both moves with S001 (pending to completed is illegal), the chunk never reaches verifying, and verify-state shows no contradiction because nothing illegal was applied.
- sc-cycle
  text: A contract's ordering makes two tasks wait for each other. derive-plan keeps both tasks, check-plan reports P201 with the cycle path, and ready lists neither, so nothing silently stalls.
- sc-broken-boundary
  text: A provider discovers mid-build that a frozen boundary contract is wrong. break-contract blocks every consumer task that is not completed and flags the verified chunk; the contract is fixed through provisional back to frozen with a new hash; the consumers unblock and re-run against the new fixtures.
- sc-legacy
  text: A team brings a v2 dag.json with orchestrator-shaped contracts and old field names. The bridge normalises aliases, maps renegotiating to broken, keeps unknown keys in meta :legacy, and the same lint, plan and readiness run on it; converting back gives byte-identical canonical JSON.
- sc-big-suite
  text: A suite with 2,000 contracts and 10,000 fixtures loads, lints and derives its plan in one pass each, because every interpreter walks the same parsed tree once and graph checks are linear in nodes plus edges.
- sc-self-build
  text: taskdagger v3 is designed in its own format: this suite's contracts are checked by the code built from them, and a change to the vocabulary is itself a contract change that goes back through provisional, review and freeze.
- sc-stray-file
  text: A contributor drops notes.tdg into design/ without adding it to the root. The loader walks from design/suite.tdg, never sees notes.tdg as a member, and reports M010 naming it; nothing in it joins the tree silently. The contributor adds it to :contains or moves it out. Later the whole suite is packed into one file for review, unpacked into a scratch folder, and repacked to the same bytes; render-views --check confirms FEATURES.md and the errata still match the tree.
- sc-spec-compiles
  text: A project defines a macro for its repeated checker contracts in its tree and writes each checker as one short call. Expansion compiles every call into a full contract with fixtures, and the work orders and docs come out of the same expansion. A builder edits a generated contract by hand to make a test pass; lint re-expands the tree, finds the bytes differ and fails, so the fix has to go into the tree, where the contract is locked to the spec.

## Completion Protocol
Report exactly one of:
- DONE: a summary of what you built, the tests you ran and their result.
- STUCK: every blocker you found, not just the first, each with what you tried.
If the Semantic Conventions name a report file, write the report there.

