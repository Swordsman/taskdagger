# Work Order: c-lint-checks

Generated: suite 63a295f467619c3b

## Contract Hash
Full: b0feb2c855febaaa33aed14e473c09ddbc324cb956e8e696bdfd9911e5f8867c
Short: b0feb2c855febaaa
Archive: not consulted; build from scratch.

## Task
- ID: `c-lint-checks`
- Kind: build
- Description: The tree's runnable forms run in lint: every check predicate of a contract and every citation the injected effects can reach (dc-fix6-A, 09:41 ruling: predicates and citations are code).
- Artifacts: src/taskdagger/lint_checks.hy, tests/adapters/lint_checks.hy
- Yours to create or modify: src/taskdagger/lint_checks.hy, tests/adapters/lint_checks.hy, tests/t2/test_lint_checks.py
- Chunk: `c-t2-lint-trust`

## Acceptance Criteria
Run every command from the project folder, the folder that holds design/.
1. Every fixture passes: `taskdagger --suite design contract-validate ID` reports every fixture ok for each of f-checks-check.
2. The tests at tests/t2/test_lint_checks.py pass, run with the test command the Semantic Conventions give; they include every fixture above plus tests of your own.
3. You do not edit design/: `taskdagger --suite design expand --check` and `taskdagger --suite design lint` still report no errors.
4. Your code uses only the contracts listed under Dependency Contracts and Referenced Contracts, the standard library and what the Semantic Conventions allow.
5. You create or modify only the paths listed as yours under Task.

## Mode
validated: every fixture of the contracts above must pass before you report done.

## Contract
Frozen. Implement exactly these; they are the whole specification.

```lisp
(contract c-lint-checks
  :level module
  :maturity frozen
  :for (wt-lint wt-base wt-cite)
  :covers ("F-core-04")
  :interface (interface
               :description "The tree's runnable forms run in lint: every check predicate of a contract and every citation the injected effects can reach (dc-fix6-A, 09:41 ruling: predicates and citations are code)."
               :signature "check(model: Model, effects: dict|None = None) -> list[Diagnostic]; interface-checks(contract: Form) -> list[Node] (public, reused by c-freeze)"
               :invariants ("interface-checks gives the (check ...) nodes of a contract's (interface ... :checks (...)) in order, [] when there are none; a check may only appear nested (c-loader M005) and :checks is an interface field." "Every check of every contract runs through c-base run-check with base-env; checks need no effect, so they always run. L540 error: a predicate that raises (c-base X020; subject 'check NAME'). L541 error: a predicate that does not hold (subject 'check NAME')."
                             "Citations run only through EFFECTS (c-base eval-cite with base-env given read-file, match-quote and fetch from EFFECTS; read-file resolves a relative :file against the model root): a (cite :file ...) needs read-file and match-quote, a (cite :url ...) needs fetch and match-quote; a cite the effects cannot reach is left to cite-verify. L542 error: the quote is not at its source, or the cite is malformed (subject the claim id). L543 warning: the source cannot be read (subject the claim id)."
                             "With no EFFECTS only checks run, so lint stays pure; c-commands-contract passes the CLI's EFFECTS without fetch, so lint stays offline and repeatable and url cites stay with cite-verify."
                             "c-lint RULE-SETS gains checks -> lint-checks.check (given effects), after rules; code prefix L54."
                             "Raises TypeError when its model argument is not a Model.")
               :side-effects (reads-files))
  :hierarchy (contains f-checks-check)
  :task (task
          :kind build
          :test-path "tests/t2/test_lint_checks.py"
          :artifacts ("src/taskdagger/lint_checks.hy" "tests/adapters/lint_checks.hy")))
(contract f-checks-check
  :level function
  :maturity frozen
  :interface (interface
               :signature "check(model: Model) -> list[Diagnostic]"
               :entry "tests.adapters.lint_checks:check-codes")
  :fixtures ((fixture "check holds" :input (:texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-a :level function :interface (interface :checks ((check always :of c-a true))))")) :expected-output ()) (fixture "check does not hold"
                                                                                                                                                                                                                                       :input (:texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-a :level function :interface (interface :checks ((check never :of c-a false))))"))
                                                                                                                                                                                                                                       :expected-output ((Diagnostic :code "L541" :severity error :subject "check never")))
              (fixture "predicate raises"
                :input (:texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-a :level function :interface (interface :checks ((check bad :of c-a (/ 1 0)))))"))
                :expected-output ((Diagnostic :code "L540" :severity error :subject "check bad")))
              (fixture "not a model"
                :input (:raw 5)
                :expected-error TypeError
                :notes "adapter passes :raw straight to check")))
```

## Dependency Contracts
- `c-base`: provider task `c-base`, status frozen
  - artifacts: src/taskdagger/base.hy, tests/adapters/base.hy
  - signature: (-> (bundle :macros MacroTable :effects Dict) (bundle :env Env))
  - `f-base-env`: base-env(macros: MacroTable|None = None, effects: dict|None = None) -> Env; entry tests.adapters.base:env-summary
  - `f-eval-form`: eval-form(node: Node, env: Env) -> Any; entry tests.adapters.base:eval-text
  - `f-run-check`: run-check(check: Node, model: Model, env: Env) -> dict|Diagnostic; entry tests.adapters.base:check-text
- `c-expand`: provider task `c-expand`, status frozen
  - artifacts: src/taskdagger/expand.hy, tests/adapters/expand.hy
  - signature: (-> (bundle :model Model) (bundle :expansion Expansion :diagnostics DiagList))
  - `f-collect-macros`: collect-macros(model: Model) -> tuple[MacroTable, list[Diagnostic]]; entry tests.adapters.expand:macro-names
  - `f-expand-tree`: expand-tree(model: Model, macros: MacroTable, generators: tuple = ()) -> Expansion; entry tests.adapters.expand:expand-summary
  - `f-expansion-digest`: expansion-digest(expansion: Expansion) -> str; entry tests.adapters.expand:digest-facts
  - `f-contract-digest`: contract-digest(expansion: Expansion, id: str, hasher: Callable[[Node], str]) -> str; entry tests.adapters.expand:digest-of
  - `f-expanded`: expanded(model: Model) -> tuple[Model, Expansion|None]; entry tests.adapters.expand:expanded-summary
  - `f-load-expanded`: load-expanded(root: str, vocab: Vocab|None = None) -> tuple[Model, list[Diagnostic]]; entry tests.adapters.expand:load-expanded-summary
- `c-fixtures`: provider task `c-fixtures`, status frozen
  - artifacts: src/taskdagger/fixtures.hy
  - signature: (-> (bundle :model Model :contract Str) (bundle :evidence EvidenceList))
  - `f-to-data`: to-data(x) -> Node; entry tests.adapters.fixtures:to-data-canonical
  - `f-from-data`: from-data(node: Node) -> Python value; entry tests.adapters.fixtures:from-data-repr
  - `f-run-fixture`: run-fixture(model: Model, contract: Form, fixture: Node, resolve=import-entry, now=utc-now) -> Evidence; entry tests.adapters.fixtures:run-sample-fixture
  - `f-run-contract`: run-contract(model: Model, contract-id: str, ...) -> list[Evidence], one per fixture in order; contracts without an :entry give one failed item 'no entry'; entry tests.adapters.fixtures:run-contract-oks
- `c-lint-rules`: provider task `c-lint-rules`, status frozen
  - artifacts: src/taskdagger/lint_rules.hy
  - signature: check(model: Model) -> list[Diagnostic]
  - `f-rules-check`: check(model: Model) -> list[Diagnostic]; entry tests.adapters.lint_common:check-codes
- `c-loader`: provider task `c-loader`, status frozen
  - artifacts: src/taskdagger/loader.hy
  - signature: (-> (bundle :root Str) (bundle :model Model :diagnostics DiagList))
  - `f-load-suite`: load-suite(root: str, vocab: Vocab|None = None) -> tuple[Model, list[Diagnostic]]; entry tests.adapters.loader:load-codes
  - `f-load-texts`: load-texts(texts: dict[str, str], vocab: Vocab|None = None) -> tuple[Model, list[Diagnostic]]; entry tests.adapters.loader:load-texts-codes
  - `f-load-forms`: load-forms(named: dict[str, list[Node]], root: str = '.', vocab: Vocab|None = None) -> tuple[Model, list[Diagnostic]]; entry tests.adapters.loader:load-forms-codes
- `c-model`: provider task `c-model`, status frozen
  - artifacts: src/taskdagger/model.hy
  - signature: Form(head: str, id: str|None, args: tuple[Node], fields: dict[str, Node], node: SList, file: str, parent: str|None) frozen; Model(root: str, files: tuple[str], forms: tuple[Form], index: dict[str, Form], terms: dict[str, Form], vocab: Vocab) frozen
  - `f-field`: field(form: Form, name: str, default=None) -> Node|default; entry tests.adapters.model:field-of
  - `f-ids`: ids(node: Node|None) -> list[str]; entry tests.adapters.model:ids-of-text
  - `f-plist`: plist(node: SList) -> dict[str, Node]; entry tests.adapters.model:plist-of-text
  - `f-children`: children(model: Model, contract-id: str) -> list[Form]; entry tests.adapters.model:children-ids
  - `f-of-head`: of-head(model: Model, head: str) -> list[Form] in file then position order; entry tests.adapters.model:of-head-ids
- `c-pack`: provider task `c-pack`, status frozen
  - artifacts: src/taskdagger/pack.hy, tests/adapters/pack.hy
  - signature: (-> (bundle :root Str) (bundle :pack Str))
  - `f-pack-tree`: pack-tree(root: str, vocab: Vocab|None = None) -> str; entry tests.adapters.pack:pack-summary
  - `f-unpack-tree`: unpack-tree(text: str, out-dir: str) -> list[str]; entry tests.adapters.pack:roundtrip
  - `f-pack-check`: pack-check(root: str) -> list[Diagnostic]; entry taskdagger.pack:pack-check
- `c-tree`: provider task `c-tree`, status frozen
  - artifacts: src/taskdagger/tree.hy, tests/adapters/tree.hy
  - signature: (-> (bundle :root Str) (bundle :root-info Root :diagnostics DiagList))
  - `f-read-root`: read-root(root: str, vocab: Vocab|None = None) -> tuple[Root|None, list[Diagnostic]]; entry tests.adapters.tree:root-summary
  - `f-reached-files`: reached-files(root-info: Root) -> list[str]; entry tests.adapters.tree:reached
  - `f-orphans`: orphans(root: str, root-info: Root) -> list[Diagnostic]; entry tests.adapters.tree:orphan-codes
  - `f-records-dir`: records-dir(root: str) -> str; entry taskdagger.tree:records-dir
  - `f-freeze-record`: freeze-record(root: str, root-info: Root|None = None) -> tuple[dict[str, dict], list[Diagnostic]]; entry tests.adapters.tree:freeze-summary
- `c-vocab`: provider task `c-vocab`, status frozen
  - artifacts: src/taskdagger/vocab.hy
  - signature: (-> (bundle :paths StrList) (bundle :vocab Vocab))
  - `f-load-vocab`: load-vocab(paths: list[str]|None = None) -> Vocab; None loads every *.tdg in the package vocab directory; entry tests.adapters.vocab:vocab-summary
  - `f-check-form`: check-form(vocab: Vocab, node: Node, allowed: frozenset[str]|None = None, path: str = '') -> list[Diagnostic]; entry tests.adapters.vocab:check-form-text
  - `f-check-value`: check-value(vocab: Vocab, type: Type, node: Node, path: str) -> list[Diagnostic]; entry tests.adapters.vocab:check-value-text
- `i-t1`: provider task `i-t1`, status frozen
  - artifacts: tests/t1/test_integration.py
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

### c-archive

- Owner: `c-archive`, artifacts src/taskdagger/archive.hy, tests/adapters/archive.hy
- Signature: (-> (bundle :archive Str :contract Form) (bundle :lookup Lookup))
- Invariant: Entry dir ARCHIVE/{short-hash}/ (short-hash = 16 hex of hash-v2; ARCHIVE defaults to RECORDS/contract-archive) holds contract.tdg (write-canonical of the contract form: its identity, stored once), entry.tdg (one (archive-entry ID :hash :hash-recipe-version :signature-hash :conventions :saved-at :executor-authored) form), work_order.md, implementation_ref (one line) and evidence.tdg (one canonical to-data Evidence form per line). No archive file is JSON.
- Invariant: The archive root holds index.tdg: one (index-entry SHORT-HASH :id :hash :signature-hash) per line, sorted by short hash. It is derived only from entry dirs, so reindex rebuilds it exactly; current-index reindexes whenever the index key set differs from the entry dirs in either direction, and lookup never trusts a stale index over entries.
- Invariant: write-entry writes into a temporary sibling dir and renames it into place, so an entry dir is complete or absent.
- Invariant: save requires at least one Evidence item with ok true for the contract and none false, unless force (A001); passing? counts only evidence items whose contract (or task) equals the contract id, and items naming neither are ignored. It refuses an executor-authored contract even with force (A002); saving an existing hash overwrites nothing and returns the same short hash.
- Invariant: lookup verdicts, first match wins: hit (hash-v2 equal, conventions equal); hit_convention_mismatch (hash equal, conventions differ; treat as warm start); partial_warm_start:n/m (module contract, n>0 of its m children hit); warm_start_candidate (signature-hash equal); miss. Conventions are compared as sorted lists of convention ids with their rules.
- Invariant: archive-info returns the fields of entry.tdg as a dict.
- Invariant: archive-fulfill snapshots the requesting contract and its expanded fixtures before any archived candidate or worker executes. A sound exact entry with passing evidence for the requesting contract and a nonempty implementation_ref is reused directly. Otherwise each archived candidate is executed against the snapshot through the external fixture path; a fully passing result is fulfilled without calling the worker and records a separate contract/hash/fulfillment adoption. Only when no archived candidate passes is the worker called once. A candidate is archived only with nonempty, entirely passing evidence for the requesting contract; failed candidates produce failed Fulfillment values and no adoption.
- Invariant: The optional archive root file adoptions.tdg holds one canonical (adoption ID :hash :fulfillment :candidate :evidence :saved-at) record per contract/hash/fulfillment key. It preserves many-to-many reuse without rewriting a content-addressed entry's original contract id. record-adoption is idempotent; archive-adoptions returns all records or only one contract id. Exact reuse through an adoption requires the current replay hash, a sound source entry, passing requesting-contract evidence, and a candidate.
- Invariant: replay-report never marks a task done: every row carries verify-chunk true, because replay never bypasses chunk verification or integration.
- Invariant: Error codes: ArchiveError A001 no passing evidence, A002 executor-authored entry. verify-hashes diagnostics: A010 recomputed hash differs from the :hash in entry.tdg (subject contract id), A011 entry file missing (subject contract id or dir name).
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

### c-cite

- Owner: `c-cite`, artifacts src/taskdagger/cite.hy, tests/adapters/cite.hy
- Signature: (-> (bundle :model Model :fetch Fetcher :cache Path :now Str) (bundle :results CiteResultList :diagnostics DiagList))
- Invariant: CiteResult(claim: str, source: str, verdict: 'ok'|'mismatch'|'blocked'|'unreachable'|'missing-file', detail: str) frozen; one CiteResult per well-formed cite, in suite order; a Q005 cite yields a diagnostic and no CiteResult.
- Invariant: Matching: both texts have every whitespace run collapsed to one space and are stripped; the quote must be a substring; no case folding.
- Invariant: Local cites resolve with resolve-in-root against the suite root; a path escaping the root or absent gives missing-file, detail 'no such file'.
- Invariant: fetch(url) -> (status: int, text: str), raising OSError on network failure; build-request(url) builds the urllib Request with User-Agent 'taskdagger-cite/3', no cookies, no personal data, and raises ValueError unless the scheme is http or https; default-fetch sends build-request(url) through the injected opener with a 20 second timeout.
- Invariant: verify-claims raises TypeError before any work when fetch is not callable.
- Invariant: Verdicts for urls: OSError -> unreachable (detail = exception class name); status 401, 403 or 429 -> blocked (detail 'http STATUS'); status 200 whose text lacks the quote but contains, case-insensitively, one of ('captcha' 'cf-chl' 'just a moment' 'enable javascript') -> blocked (detail 'bot page'); other non-200 -> unreachable (detail 'http STATUS'); quote found -> ok (detail ''); else mismatch (detail 'quote not found').
- Invariant: Freshness (dc-cite-freshness): every url cite is fetched on every run; the cache never replaces a fetch.
- Invariant: Cache (no JSON): when cache is a path, an s-expression file of (cite-verdict SOURCE QUOTE :verdict V :detail D :at T) forms, one per SOURCE + QUOTE, holding {verdict, detail, at}; each ok or mismatch verdict is written to it with atomic-write, at = now; when a fetch raises OSError and an entry exists, the verdict is unreachable with detail 'EXC; last VERDICT at AT'; default location ROOT/RECORDS/cite-cache.tdg, RECORDS = c-tree records-dir(root) (cv-records).
- Invariant: Diagnostics, subject = claim id: Q001 missing-file (error), Q002 mismatch (error), Q003 blocked (warning), Q004 unreachable (warning), Q005 cite with both :url and :file or neither (error, no fetch made).
- Invariant: Fixtures never touch the network: tests inject a fake fetcher.
  - `f-verify-claims`: verify-claims(model: Model, fetch: Callable = default-fetch, cache: str|None = None, now: str|None = None) -> tuple[list[CiteResult], list[Diagnostic]]; entry tests.adapters.cite:verify-with-fake
  - `f-match-quote`: match-quote(quote: str, text: str) -> bool; entry taskdagger.cite:match-quote
  - `f-build-request`: build-request(url: str) -> urllib.request.Request; raises ValueError unless the scheme is http or https; entry tests.adapters.cite:request-user-agent
  - `f-default-fetch`: default-fetch(url: str, timeout: int = 20, opener: Callable = urllib.request.urlopen) -> tuple[int, str]; sends build-request(url); entry tests.adapters.cite:default-fetch-fake

### c-cli

- Owner: `c-cli`, artifacts src/taskdagger/cli.hy, src/taskdagger/__main__.py, scripts/taskdagger-cli.py, src/taskdagger/commands/purposes.hy, tests/adapters/cli.hy, tests/data/t5/make_minis.py
- Signature: main(argv: list[str]|None = None, env: dict|None = None, stdout: TextIO|None = None) -> int; Ctx, Result and Handler come from c-commands-common
- Invariant: Text mode: data goes to stdout, diagnostics to stderr (main takes stderr, injected like stdout); each diagnostic shows FILE:LINE from the form's position when it has one. --help ends with the command table (name and one-line purpose from COMMANDS); the one-line purposes live in src/taskdagger/commands/purposes.hy, owned here and generated (dc-fix6-b): purposes-generator writes it at each c-cli :outputs row's path from the three-column command rows (a backquoted command name, its arguments, its purpose) of the tree's rule texts, the tools doc's command tables, first row per name wins, so --help and tools.md cannot drift and a hand edit is L601.
- Invariant: tests/data/t5/make_minis.py, owned here because it runs main and GENERATORS, regenerates every t5 test suite from tests/data/t5/mini with the real CLI and a fixed clock (records under records/, expansion under expanded/, written by the CLI's expand command; unexpanded is mini with expanded/ removed); rerun it after a change to mini or to any record format the CLI writes, never edit a derived suite by hand.
- Invariant: Every text view prints an explicit line for an empty result (for example 'no ready tasks', 'archive miss: ID') rather than nothing.
- Invariant: One dispatcher: a single table COMMANDS maps every command name and alias to exactly one handler; c-commands-* modules each export HANDLERS and the table is their union; a name in two HANDLERS raises at import (CL009 in tests).
- Invariant: Global options, accepted before or after the command: --suite DIR, --dag FILE, --archive DIR (repeatable), --sexp, -v. Commands run from the project directory (dc-fix6-D S3): without --suite the root is ./design when ./design/suite.tdg exists, else the working directory (./suite.tdg) (find-root); with --dag FILE and no --suite it is the legacy run root DIR/STEM-progress beside the dag file (legacy-root), as v2 kept STEM-progress.json beside it.
- Invariant: Legacy source: --dag FILE beats env TASKDAGGER_FILE; when either is set the model comes from taskdagger.bridge:load-json-forms(path) then taskdagger.loader:load-forms (dc-loader-forms), not from load-suite.
- Invariant: Archive read paths: every --archive, then each entry of env TASKDAGGER_ARCHIVE split on os.pathsep, then ROOT/.taskdagger/contract-archive read through c-manifest records-path (RECORDS/contract-archive, cv-records); duplicates dropped, order kept; writes go to the first.
- Invariant: env defaults to os.environ and stdout to sys.stdout; both are injected so tests never touch the process.
- Invariant: Output (no JSON): with --sexp one canonical s-expression (result :data D :diagnostics (DIAG ...) :exit N), each DIAG a keyword list (:code :message :severity :subject); without it, data rendered by the handler's text view, then each diagnostic through format-text, sorted by sort-diags.
- Invariant: Exit code: the handler's exit, raised to 1 when any diagnostic has severity error (has-errors); 0 otherwise.
- Invariant: Usage errors: an unknown command or an argparse failure; main catches SystemExit, emits CL001 (unknown command) or CL007 (argparse usage, message = the argparse text) with data nil, and exits 2; usage errors are not raised to 1.
- Invariant: Package entry point: console script taskdagger = taskdagger.cli:main; python -m taskdagger runs the same; scripts/taskdagger-cli.py is a compat wrapper that only calls main. main first puts the working directory (the suite's project root) at the front of sys.path when neither it nor '' is there, as python -m does, so the console script imports a project's fixture modules (for example tests.adapters.*) exactly as python -m taskdagger does (dc-reneg-build6); handlers add no path of their own.
- Invariant: Former monolith helpers live as functions in their owning modules; c-cli imports no helper by copy.
- Invariant: Upward needs are registered here (dc-tier-direction): GENERATORS is the tuple (c-stubs generator, c-workorder generator (c-workorder work-orders over the project's manifest, c-manifest load-manifest(model.root), defaults when the root is no folder, so expanded orders follow the project's settings exactly as the work-order command does; and the root's own work-order template, c-derive template-text(model, 't-work-order'); joined to each c-workorder :outputs row's path), c-derive view generator, c-cli purposes generator), passed to c-expand expand-tree, c-lint lint and c-lint-expansion check-expansion; EFFECTS maps fetch, clock, read-file, match-quote and gloss for c-base base-env, each with the shape c-base calls: fetch(url) -> page text (c-cite default-fetch's text), match-quote(text, quote) -> 'ok' or 'mismatch' (c-cite match-quote), read-file(path) -> text, clock() -> UTC time, gloss (c-gloss render-gloss). c-commands-contract lint passes EFFECTS without fetch to c-lint (c-lint-checks), so the tree's checks and file cites run in lint (dc-fix6-A). No module below t5 imports a generator or handler from a higher tier.
- Invariant: Import direction: cli imports the command modules and c-commands-common; command modules import c-commands-common, never cli.
- Invariant: Unusable legacy input is a user error, not an unexpected one (dc-reneg-build6): a handler that raises c-commands-common LegacyInputError gives one diagnostic with its code CS007, its message and subject = the file as given, exit 1. An exception that carries a diagnostic code (.code of one to three capitals and three digits, such as a WashError Y002 or a WriteError W003) is a library refusal, not a defect: one diagnostic with that code, its message and subject its .subject or the command name (dc-fix6-D, r6d-17). Any other exception stays CL006.
- Invariant: Diagnostic codes: CL001 unknown command, CL002 suite root missing, CL003 legacy DAG file missing, CL004 suite and legacy both given explicitly (--suite with --dag), CL005 archive path is not a directory (warning), CL006 handler raised an unexpected exception (message carries the type), CL007 argparse usage error, CL009 duplicate handler name.
  - `f-main`: main(argv, env, stdout) -> int; entry tests.adapters.cli:run-cli
  - `f-make-ctx`: make-ctx(ns: Namespace, env: dict) -> (Ctx, list[Diagnostic]); entry tests.adapters.cli:ctx-of
  - `f-archive-paths`: archive-paths(root: str, flags: list[str], env: dict) -> tuple[str]; entry taskdagger.cli:archive-paths
  - `f-emit`: emit(result: Result, as-sexp: bool, view: Callable|None, stdout, stderr) -> int (final exit code); entry tests.adapters.cli:emit-of

### c-commands-common

- Owner: `c-commands-common`, artifacts src/taskdagger/commands/common.hy, src/taskdagger/commands/__init__.hy, tests/adapters/commands_common.hy
- Signature: Ctx(root: str, dag: str|None, archives: tuple[str], as-sexp: bool, env: dict) frozen; Result(exit: int, data: any, diagnostics: tuple[Diagnostic]) frozen; Handler = (args: Namespace, ctx: Ctx) -> Result; LegacyInputError(path, reason); diag, ok, fail, read-legacy, load-model, load-world, fresh-state, save-world-state, write-in-root, arg-path(rel) -> str, write-arg(ctx, rel, text) -> str, now-of(env) -> str, check-env(env) -> dict
- Invariant: load-model(ctx) -> (Model, diagnostics): in suite mode c-expand load-expanded on the suite root, the expanded model, so every handler sees contracts written as project macro calls (dc-reneg-build6); in legacy mode it normalises with c-aliases allow-conflict true, so U001 is a warning for reads; handlers return their data whenever the model loaded, whatever warnings came with it.
- Invariant: load-world(ctx) -> (model, plan, state, diags) loads the model, derives the plan, reads the contract view (maturity as the expansion stamps it from the freeze record, hash from the record) and, when state exists, applies a c-state sync event in memory; mutating handlers save that synced state, read-only handlers never write.
- Invariant: contract-view(model, ledger) -> dict id -> {maturity hash current} and freeze-drift(model, ledger) -> diagnostics are shared by verify-hashes, verify-state and load-world. freeze-drift: CC008 error per contract whose record entry is not :broken and whose expanded contract changed since its freeze: by c-expand content-digest against :content (S2), or, for an entry written before S2 with no :content, by hash-v2 against :hash; CC009 warning per contract the tree states frozen with no record entry, which only a legacy DAG can do (a suite's maturity comes from the record, dc-fix6-A).
- Invariant: Maturity is never written to source (dc-fix6-A, S1): no handler edits a .tdg to record a gate outcome; freeze, break and promote write the freeze record (c-store record-freeze, record-break), and every reader sees the maturity c-expand stamps from it.
- Invariant: One module, src/taskdagger/commands/common.hy, with src/taskdagger/commands/__init__.hy making commands a regular package.
- Invariant: It imports lower tiers only, never cli or a command module; every command module and cli import it at load, with no lazy import to dodge a cycle.
- Invariant: now-of: env TASKDAGGER_NOW when set, else the current UTC time.
- Invariant: check-env: a dict is returned as is; an empty list or tuple is the empty map (fixture data reads :env () as an empty list); any other value raises TypeError.
- Invariant: write-in-root writes a tree-internal path (a default under the root, such as an AAR draft) with atomic-write under the suite root only (resolve-in-root); an escape is CS002.
- Invariant: Path arguments resolve against the working directory, the project directory the commands run from, never against the suite root (dc-fix6-D S3): arg-path(rel) is rel made absolute from the working directory; write-arg writes an output path argument with atomic-write and raises PathError F002 (handlers report CS002) when it escapes the working directory. Only tree-internal paths (defaults, paths the tree itself names) are root-relative.
- Invariant: In legacy mode the run root is the c-cli legacy run root beside the dag file: load-world reads no ledger and uses the default manifest while that directory does not exist, and save-world-state creates it before the first save, so a legacy run never touches a suite's run state.
- Invariant: read-legacy(reader, path, name=None) -> READER(PATH); c-bridge LEGACY-ERRORS (invalid JSON, a top level that is not an object, any other BridgeError) are raised as LegacyInputError(name or path, reason), a ValueError with code CS007 and message 'legacy input unusable: FILE: REASON' (dc-reneg-build6). load-model reads the --dag file through it, and so do schema-check, to-sexpr and migrate; c-cli reports it.
  - `f-check-env`: check-env(env) -> dict; entry tests.adapters.commands_common:env-keys
  - `f-now-of`: now-of(env) -> str; entry taskdagger.commands.common:now-of
  - `f-load-model`: load-model(ctx: Ctx) -> tuple[Model, list[Diagnostic]]; entry tests.adapters.commands_common:model-contracts

### c-commands-contract

- Owner: `c-commands-contract`, artifacts src/taskdagger/commands/contract.hy, tests/adapters/commands_contract.hy
- Signature: HANDLERS: dict[str, Handler]
- Invariant: The freeze record is the one source of contract maturity (dc-fix6-A, S1); every contract freezes the same way, a base form or a project macro call alike, because the gate runs on the expanded contract. freeze-contract ID: when ID is broken (break-contract, or an edit after its freeze, S2) c-maturity transition broken -> provisional first, the v2 renegotiation step; then freeze-check on the expanded contract; on pass c-maturity transition to frozen and a record entry with the replay key and the content digest (c-store record-freeze); then, when state exists, a freeze-contract event; it never creates state. break-contract ID REASON: c-maturity transition to broken, then c-store record-break, then a break-contract event when state exists. promote-contract to frozen writes a record entry the same way.
- Invariant: verify-hashes also runs freeze-drift over the tree and record (CC008, CC009) besides the archive checks.
- Invariant: lint text mode prints diagnostics and one summary line (N errors, N warnings); the stats block only with -v or --sexp, and -v lists the counted items.
- Invariant: lint reports the tree's load diagnostics (c-commands-common load-model: V, M, R and X codes) first, the same every other command refuses on, then the rule sets'; with no tree to lint (M003) the rule sets do not run, since they would only report what the missing tree lacks (dc-fix6-D, r6d-7).
- Invariant: New codes: CC006 maturity write refused in legacy mode (a dag.json carries its own maturity and has no freeze record), CC008 frozen contract edited after freeze (renegotiate: break-contract, then freeze-contract), CC009 frozen contract without a freeze record (warning, legacy DAG only).
- Invariant: Command -> handler (owning call): lint [--only CHECK] -> k-lint (c-lint lint with the suite root, GENERATORS and EFFECTS without fetch, so check predicates and file cites run offline; prints the integrity report counts); contract-validate ID -> k-contract-validate (c-lint-contract on one contract plus c-fixtures run-contract); freeze-check ID [--explain] -> k-freeze-check (c-freeze freeze-check, explain); freeze-contract ID -> k-freeze (freeze-check then c-maturity promote to frozen, recorded through c-state and c-store); break-contract ID REASON -> k-break (c-maturity, cascade blocking via c-state); promote-contract ID RATIONALE -> k-promote (observed -> provisional|frozen, rationale required).
- Invariant: contract-hash [ID] -> k-contract-hash (c-hashing hash-v2, short-hash for display); verify-hashes -> k-verify-hashes; archive-save ID [--impl-ref P] [--work-order P] -> k-archive-save; archive-lookup ID -> k-archive-lookup; archive-list -> k-archive-list; archive-info HASH -> k-archive-info; archive-reindex -> k-archive-reindex; replay-report -> k-replay-report (all c-archive over ctx.archives); stub ID|--all -> k-stub (c-stubs).
- Invariant: Mutating handlers write state only through c-store save-state (locked, revision compare-and-swap); a lost race is CC004.
- Invariant: Diagnostic codes: CC001 unknown contract, CC002 empty reason or rationale, CC003 freeze refused (the freeze-check diagnostics follow it), CC004 state changed underneath (revision mismatch), CC005 archive hash not found.
  - `f-contract-handlers`: sorted(HANDLERS) of the contract module; entry tests.adapters.commands_contract:handler-names
  - `f-k-lint`: k-lint(args, ctx) -> Result(data: LintReport counts, diagnostics); entry tests.adapters.commands_contract:run-cli-codes
  - `f-k-freeze`: k-freeze(args, ctx) -> Result; entry tests.adapters.commands_contract:run-cli-script
  - `f-k-break`: k-break(args, ctx) -> Result; entry tests.adapters.commands_contract:run-cli-codes-in-copy

### c-derive

- Owner: `c-derive`, artifacts src/taskdagger/derive.hy, tests/adapters/derive.hy
- Signature: (-> (bundle :root Str) (bundle :views StrMap :diagnostics DiagList))
- Invariant: kind template renders the template form the view names, as the vocab template doc states: (md STR) a literal block; (rule ID) the rule's :text verbatim as one block (dc-redo-final); (use-rule ID) the :text of a rule of any template verbatim as one block, which is no placement, so one rule's wording serves two documents without a copy (dc-fix6-b); template-text(model, tid) is render-template of TID when the model holds template TID, else None; (section STR BLOCK ...) a '## STR' line and its blocks; (rules) one '- TEXT' line per rule whose :in is the template and :section the enclosing heading, :status restored, told or type0 and not placed by a (rule ID), in tree order; empty blocks are dropped, the rest joined by one empty line, ending in one newline. A template view has no generated-by header line (a skill doc must start with its front matter); check-views compares it byte for byte like any view. A view path may climb to the package root (../skill/...). The skill docs and the v2-wash prompt are template views declared on taskdagger's root.
- Invariant: Human-facing docs are generated only: README, walkthrough, scenarios, status and summary docs are template views, and no view kind takes hand-written prose. Kind template is rendered by its block language as the first invariant states (md, rule, section, rules); rendering evaluates nothing. The c-derive generator (registered by the caller with the other generators) renders every :views entry, so views are expansion outputs. check-views has one spec, check-views(root) below: each declared view compared directly with its rendering; it takes no generators.
- Invariant: render-view(model, kind, checks=(), template=None) returns a str for kinds features, errata, plan-summary, gate-sweep and template, and render-docs(model, "human") (a dict of relative path -> text) for kind docs; template is the view's :template id and kind template without one raises ValueError; any other kind raises ValueError. Output depends only on the model, checks and template: no clock, no paths.
- Invariant: Every str view has the c-render line 1 ('<!-- generated by taskdagger from suite DIGEST; do not edit -->') and an empty line 2, uses \n line ends, no trailing spaces, and ends with one newline.
- Invariant: features: '# Feature inventory', a blank line; then for each :bucket in first-seen tree order '## BUCKET', a blank line, '| fid | feature | status | change | sources | note | by |', '|---|---|---|---|---|---|---|', one row per feature of that bucket in tree order (sources joined by ', '; note = :reason when status is out, else :note, else empty; a | inside a cell is written \|), and a blank line; then '## Decisions on conflicts and vague items', a blank line, and 'N. TEXT' per inventory-decision in tree order.
- Invariant: errata: '# Build errata', a blank line, then for each decision with :errata in tree order each str entry as '- TEXT' and each list entry as one '  - TEXT' line per str.
- Invariant: plan-summary: '# Plan summary', a blank line, 'Project: ID: DESCRIPTION' from the project contract's :interface, a blank line, 'Tiers in wave order:' and one '- WAVE. TIER: MEMBER ...' line per tier (WAVE = 1-based index of its top-level ordering step, members in the tier's ordering), a blank line, 'Build units: N' (the derive-plan task count), a blank line, 'Conventions:' and one '- ID: RULE' line per convention in tree order; then, when the root has :outputs, a blank line, 'Generated outputs:', a blank line, '| output | path | generator | drift check | interim tool | until |', '|---|---|---|---|---|---|' and one row per output in tree order (empty cell for an absent field).
- Invariant: gate-sweep: '# Gate sweep', a blank line, '| item | count |', '|---|---|', rows files reached, addressable ids, contracts, fixtures, features in, features out, build units, tiers; a blank line; '## Check results', a blank line, then '- CODE SEVERITY: N' per distinct code in checks sorted by code, or 'No diagnostics.' when checks is empty.
- Invariant: rendered(root) -> (views, docs-dirs) is every declared view's root-relative path -> text plus the docs view directories; write-views writes it, check-views compares it and the c-derive generator returns it. It loads the suite with c-expand load-expanded (dc-reneg-build6), so contracts written as project macro calls are seen like any other.
- Invariant: write-views(root) loads the suite with c-expand load-expanded, runs c-lint lint with the load diagnostics to get gate-sweep's checks (load diagnostics plus lint diagnostics), renders every :views entry of the root and writes it with atomic-write under ROOT (a docs view writes each render-docs file under its directory); it returns the written root-relative paths sorted.
- Invariant: check-views(root) diagnostics, subject = root-relative path: D010 view file missing, D011 view stale (bytes differ from its rendering), D012 an .md file under a docs view directory that the rendering does not produce. A root without :views gives ().
- Invariant: Test suite tests/data/t4/views: suite.tdg (header :contains ("f.tdg") :views ((view "F.md" :render features) (view "E.md" :render errata))); f.tdg holds two features in buckets a and b, one inventory-decision and one decision with :errata ("x" ("y")); F.md and E.md are created by write-views in the adapters' temp copies only.
  - `f-render-view`: render-view(model: Model, kind: str, checks: list[Diagnostic] = (), template: str|None = None) -> str|dict[str, str]; entry tests.adapters.derive:view-body
  - `f-write-views`: write-views(root: str) -> list[str]; entry tests.adapters.derive:write-views-tmp
  - `f-check-views`: check-views(root: str) -> list[Diagnostic]; entry tests.adapters.derive:check-views-tmp
  - `f-rendered`: rendered(root: str) -> tuple[dict[str, str], list[str]]; entry tests.adapters.derive:rendered-units

### c-freeze

- Owner: `c-freeze`, artifacts src/taskdagger/freeze.hy
- Signature: FreezeReport(contract: str, ok: bool, mode: str, diagnostics: tuple[Diagnostic], hash: HashResult|None) frozen; ok = no error after apply-mode; hash = hash-v2 of the contract, set only when ok (the caller stores it as :meta :hash with :hash-recipe-version 2)
- Invariant: The mode is a parameter; the caller passes get-setting(manifest, 'enforcement.mode') (dc-tier-direction).
- Invariant: Order: preconditions (incl. C206), cross-ref, abc, field-backing, fixture-form, filter, ports, libraries, conventions, review, satisfiable, own checks, then check-assembly diagnostics whose subject is this contract or one of its fields; all run; the result is sorted with sort-diags and holds at most one C209.
- Invariant: Modes (apply-mode): validated (default) keeps severities; enforced raises C260 and C271 to error, and C291 stays info; spec-only lowers every error to warning except C206, so spec-only never blocks on content but still refuses an illegal move.
- Invariant: Own checks (dc-fix6-A): every (check ...) of the contract's interface (c-lint-checks interface-checks) runs through c-base run-check; C285 error a check that does not hold (subject 'ID check NAME'), C286 error a predicate that raises (c-base X020; subject 'ID check NAME'). A contract's runnable predicates gate its freeze, so a false one never freezes.
- Invariant: freeze-check reports; it never changes maturity. Its legacy-object argument goes to check-fixture-form unchanged; a caller checking bridged legacy contracts passes the bridge's legacy-object? (dc-tier-direction).
- Invariant: Unique task artifacts are a plan check, not a freeze check.
- Invariant: Titles and remediations live in a table in freeze.hy; {field} in a remediation is the subject text after ':'.
- Invariant: Unknown contract id raises KeyError; a non-contract id raises TypeError.
  - `f-apply-mode`: apply-mode(diagnostics: list[Diagnostic], mode: 'spec-only'|'validated'|'enforced') -> list[Diagnostic]; entry tests.adapters.freeze:apply-mode-codes
  - `f-freeze-check`: freeze-check(model: Model, contract-id: str, evidence: list[Evidence]|None = None, registry: dict|None = None, mode: str = 'validated', legacy-object: Callable|None = None) -> FreezeReport; entry tests.adapters.freeze:freeze-report-text
  - `f-explain`: explain(diagnostics: list[Diagnostic]) -> str  ; one line per non-info diagnostic: 'SUBJECT: CODE TITLE. Fix: REMEDIATION', in sort-diags order; every C2xx and C1xx code has a fixed title and remediation; empty string when nothing to fix; entry tests.adapters.freeze:explain-triples

### c-gloss

- Owner: `c-gloss`, artifacts src/taskdagger/gloss.hy, tests/adapters/gloss.hy
- Signature: (-> (bundle :gloss Node :subject Str) (bundle :sentence Str :diagnostics DiagList))
- Invariant: A phrase is a symbol with each - replaced by a space, unless terms maps the symbol to a display phrase.
- Invariant: Sentence = capitalised subject phrase, space, verb clause, then one phrase per qualifier in source order, then a full stop.
- Invariant: Verb clause comes from a dispatch table with exactly one generator per verb in vocab gloss-verbs; the default generator gives 'VERB OBJECT'; contains gives 'contains OBJECT', gates gives 'gates OBJECT', maps gives 'maps OBJECT'; generators never emit a form of the verb be.
- Invariant: Qualifier phrases: via -> 'through V', for -> 'for V', when -> 'when V holds', unless -> 'unless V holds', from -> 'from V', to -> 'to V', within -> 'within V', at -> 'at V'.
- Invariant: Gloss codes use the GL prefix; the X prefix belongs to c-base and c-expand (dc-reneg-build1).
- Invariant: render-gloss raises GlossError: GL001 unknown verb, GL002 unknown qualifier, GL003 malformed gloss (not a list of verb, object symbol, then keyword-symbol pairs).
- Invariant: check-table returns GL004 (error, subject = verb) for every vocab verb without a generator and every generator without a vocab verb.
- Invariant: STE rules in ste-check, sentence subjects are 's1', 's2' ... by position: GL010 more than 20 whitespace-separated words (warning); GL011 passive voice: a word from (is are was were be been being) followed directly by a word ending in 'ed' or in the list (built done made given taken written known shown sent kept held run set read found chosen frozen drawn broken seen) (warning); GL012 a vague word from (various etc appropriate some several stuff things properly relevant simply just basically) (warning); GL013 a word whose meanings entry has two or more distinct meanings (error).
- Invariant: Words are compared lower-cased with leading and trailing punctuation stripped; one diagnostic per rule per sentence.
  - `f-render-gloss`: render-gloss(gloss: Node, subject: str, terms: dict[str,str]|None = None) -> str; entry tests.adapters.gloss:gloss-of-text
  - `f-check-table`: check-table(vocab: Vocab, table: dict[str, Callable]|None = None) -> list[Diagnostic]; None checks the shipped dispatch table; entry tests.adapters.gloss:check-gloss-table
  - `f-ste-check`: ste-check(sentences: list[str], meanings: dict[str, list[str]]|None = None) -> list[Diagnostic]; entry taskdagger.gloss:ste-check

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

### c-lint

- Owner: `c-lint`, artifacts src/taskdagger/lint.hy
- Signature: lint(model: Model, rules: tuple[str, ...]|None = None, reserved: tuple[str, ...] = ('chl',), load-diagnostics: list[Diagnostic] = (), root: str|None = None, generators: tuple = (), effects: dict|None = None) -> tuple[LintReport, list[Diagnostic]]
- Invariant: lint runs the rule sets, then calls integrity(diagnostics, model, load-diagnostics) for the report.
- Invariant: RULE-SETS is a dispatch table, in this order: refs -> lint-refs.check, layers -> lint-layers.check, terms -> lint-terms.check (given reserved), contract -> lint-contract.check, coverage -> lint-coverage.check, provenance -> lint-provenance.check, rules -> lint-rules.check, checks -> lint-checks.check (given effects; with none only check predicates run), comments -> lint-comments.check, expansion -> lint-expansion.check (given root and generators). comments and expansion read files, so both are skipped when root is None. rules None runs all. A code belongs to the rule set of its longest known prefix: L1 refs, L2 layers, L3 terms, L4 contract, L5 coverage, L52 provenance, L53 rules, L54 checks, L55 comments, L6 expansion.
- Invariant: An unknown rule-set name raises LintError with code L001 before any check runs.
- Invariant: Diagnostics are returned sorted with sort-diags; checks are pure, so the same model gives the same output.
- Invariant: LintReport(unsafe-refs: int, orphans: int, cycles: int, grammar-violations: int, forward-refs: int, categories: dict cat->count of declared terms, tags: dict tag->count of declared terms, by-rule: dict rule-set->count of its diagnostics) frozen; dict fields hold only non-zero counts.
- Invariant: unsafe-refs counts L101, orphans L104, cycles L408, forward-refs L103, grammar-violations counts load-diagnostics whose code starts with R, V or M; counts come from the rule sets that ran.
- Invariant: A clean suite has unsafe-refs, orphans, cycles and grammar-violations all 0.
  - `f-lint`: lint(model, rules=None, reserved=('chl',), load-diagnostics=(), root=None, generators=(), effects=None) -> tuple[LintReport, list[Diagnostic]]; entry tests.adapters.lint:lint-codes
  - `f-integrity`: integrity(diagnostics: list[Diagnostic], model: Model, load-diagnostics: list[Diagnostic]) -> LintReport; entry tests.adapters.lint:lint-report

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

### c-lint-expansion

- Owner: `c-lint-expansion`, artifacts src/taskdagger/lint_expansion.hy, tests/adapters/lint_expansion.hy, src/taskdagger/lint_comments.hy, tests/t2/test_lint_comments.py
- Signature: (-> (bundle :root Str :generators Tuple) (bundle :diagnostics DiagList))
- Invariant: check-expansion(root, generators=()) loads the suite from the root, runs c-expand collect-macros and expand-tree with the generators it is given (the caller passes them; t2 imports no generator), and compares every output path the expansion produces with the file at that path, and every file under EXP and under each directory an :outputs row names with the outputs. Subjects are root-relative paths.
- Invariant: Rows need their generators: with no generators given, the run produces only the core expansion, so it scans EXP alone and no row directory (a row's files cannot be reproduced, and calling them strays would be false; t2's own lint of design/ runs this way). With generators given, every row directory is scanned; the caller passes every generator the root's rows name (the command line passes all three).
- Invariant: expected-outputs(root, generators=()) -> (model, exp, outputs, dirs) is what check-expansion compares (dc-reneg-build6): ROOT's source model, EXP, the outputs (root-relative path -> text) of a fresh expansion run with the generators that no :interim row owns, and the directories scanned for strays. check-expansion is mixed-sources, then compare-outputs over those outputs, then strays over those directories; the CLI's expand command writes exactly those outputs, so what expand writes is what the check compares.
- Invariant: Codes: L601 file differs from re-expansion (edited by hand or stale; error), L602 output the expansion produces is missing (error), L603 file under EXP or an output directory that the expansion does not produce (error), L604 a reached :contains file lies under EXP (source and output mixed; error); a declared EXP that holds one is c-tree M012 instead and falls back to its default, so L604 is the default dir's case (dc-fix6-A). A view check restricted to view paths reports D010-D012 where this check reports L602, L601 and L603 on those paths.
- Invariant: c-lint runs this rule set last, passing root and generators; it is the one rule set that reads files.
- Invariant: Ownership: the core expansion output (everything under EXP) belongs to the :outputs row whose :generator is c-expand; an :outputs row that carries :interim (an interim writer, until its :until unit is built) is skipped, both its output paths and its directories, because the interim tool checks it; a row with :record true (a record written by a command, such as the freeze record, dc-migrate-source) is skipped the same way, because its own :check covers it and it is not expansion output; :path ":views" is a placeholder for the root's views and is not scanned here (the view check covers it).
- Invariant: Test suite tests/data/t2/expand: suite.tdg (header :contains ("m.tdg") :expansion (expansion :dir "gen") :outputs ((output work-orders :path "wo" :generator wo-gen :check "L601-L603"))), m.tdg holding one macro and one call; gen/ and wo/ are written by the adapter from a fresh expansion in a temp copy, with one injected fake generator that writes wo/f-a.md (a work-order section stand-in) and gen/stubs/f-a.py (a stub stand-in). Test suite tests/data/t2/expand-record is that suite plus a record row (output freeze-record :path "rec.txt" :generator wo-gen :check "verify-hashes" :record true) and the file rec.txt, which no generator writes.
- Invariant: Comments: the other rule set that reads files checks type 0's rule t0-no-comment-meaning (src/taskdagger/lint_comments.hy, tests tests/t2/test_lint_comments.py).
- Invariant: comments-of(text) -> list of (line, comment, whole-line): every ; comment in TEXT, outside string literals (backslash escapes honoured), its text after the leading semicolons stripped, and whether nothing but whitespace precedes it on its line. Lines count from 1.
- Invariant: A comment is allowed only when it is empty or a whole-line bare section label: four or more dashes, then plain words only (letters, digits, spaces, commas, apostrophes, slashes, dashes). Anything else, a trailing comment included, is L550 error 'a ; comment carries meaning; put it in the tree as data', subject 'FILE:LINE' (check-text(name, text)).
- Invariant: check(model) runs check-text over every file of model.files ending in .tdg that exists under model.root, read as UTF-8, in model.files order; files not on disk (an in-memory model) are skipped. c-lint runs it only with a root, as it reads files.
  - `f-check-expansion`: check-expansion(root: str, generators: tuple = ()) -> list[Diagnostic]; entry tests.adapters.lint_expansion:check-tmp
  - `f-comments-of`: comments-of(text: str) -> list[tuple[int, str, bool]]; entry taskdagger.lint_comments:comments-of
  - `f-comments-text`: check-text(name: str, text: str) -> list[Diagnostic]; entry taskdagger.lint_comments:check-text

### c-lint-refs

- Owner: `c-lint-refs`, artifacts src/taskdagger/lint_refs.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: Ref fields are read from the vocab, not listed here: every field typed id, (ref ...), (list id) or (list (ref ...)) at any nesting depth (today :for :of :phase :exercises :validates :applies-to :blocks, :parties :provider and :consumers, and the aar id fields), plus every id in contains, sequence (through par seq gate) and refs (bind from/to, merge-into to/from).
- Invariant: Load order is file order (Model.files) then position; a reference to an id that appears later in load order is a forward reference.
- Invariant: The vocab has no forward-reference marker, so an unsafe reference is exactly an unresolved one; a resolved forward reference is legal and only counted.
- Invariant: Roots are whys and contracts that no contains holds; orphans are contracts of level function, method or class that no contains holds.
- Invariant: L101 error unresolved id (subject 'HEAD ID :field' naming the referring node and its vocab field, such as :for, :phase, :hierarchy, :ordering or :references). An :outputs row's :generator naming one of the tool's own generators (TOOL-GENERATORS in lint_refs: the writers of the expansion, the views, the work orders, the stubs and the freeze record) resolves in every suite: they live in the tool, so a user suite that declares views or other outputs names them without defining them; any other unresolved generator is L101.
- Invariant: L102 error duplicate edge: the same id twice in one ref list, or the same bind stated twice in one refs (subject 'HEAD ID :field').
- Invariant: L103 info forward reference (subject 'HEAD ID :field'); counted in LintReport forward-refs.
- Invariant: L104 warning orphan contract (subject = contract id).
- Invariant: L105 info more than one root contract (subject = suite id); listing the roots in the message.
- Invariant: Multi-file suites are linted as one tree; ids need not follow any section numbering.
  - `f-refs-check`: check(model: Model) -> list[Diagnostic]; entry tests.adapters.lint_common:check-codes
  - `f-ref-edges`: ref-edges(model: Model) -> list[tuple[str, str, str]] of (source-id, field, target-id) in load order, duplicates kept; entry tests.adapters.lint_refs:ref-edges-text

### c-manifest

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: (-> (bundle :root Str :profile StrOrNil :cli Dict) (bundle :manifest Dict :diagnostics DiagList))
- Invariant: Manifest is a plain dict with kebab-case str keys mirroring vocab/manifest.tdg: version, environment, readiness, enforcement{mode chunk-gate start-on-observed drift-policy per-contract{id->mode}}, concurrency{max-chunks-building max-tasks-per-chunk global-max-in-progress}, retry{max backoff-seconds max-total-failures checkpoint-interval}, quality{threshold}, stubs{enabled languages output-path style include-fixtures overwrite}, fixture-runner{runner args timeout-seconds failure-behavior max-retries report-path}, wash{design blueprint executor worker record-path slot options}, design{sources recursion-depth-limit decomposition-mode}, drone{default-provider providers{name->{endpoint model timeout-seconds max-rounds}} eligible-tiers}, human-gates [{pattern approvers timeout-minutes}], task-overrides [{pattern settings}], file-index{enabled include entries{path->{identity purpose connections}}}.
- Invariant: Defaults: version 3, environment development, readiness parallel, enforcement mode validated, chunk-gate contract, start-on-observed false, drift-policy notify, concurrency 4/8/16, retry max 3 backoff-seconds 30 max-total-failures 10 checkpoint-interval 1, quality threshold 50, stubs enabled false output-path .taskdagger/stubs overwrite if-contract-changed, fixture-runner taskdagger timeout 120 fail-chunk max-retries 2 report-path .taskdagger/fixture-reports, wash design/blueprint/executor true worker false record-path .taskdagger/wash slot (preset v2-wash) options (), design sources ask recursion-depth-limit 3 decomposition-mode inline, drone none, no gates, no overrides, file-index disabled.
- Invariant: Override order, lowest first: defaults < base manifest < selected profile < per-task overrides (task-settings only) < CLI flags. Merge is a deep merge of dicts; lists and scalars replace; task-overrides and human-gates lists concatenate, later layers last.
- Invariant: sections log{sink}, secrets{resolve}, health-checks (list of name -> {entry before on-fail}), notify{sink on}, and per provider requests-per-minute and key. Defaults: log.sink records, secrets.resolve env, health-checks (), notify.sink none, notify.on (gate stuck failed), requests-per-minute 0 (no limit), health-check before dispatch on-fail halt. get-setting accepts log.sink, secrets.resolve, notify.sink, notify.on and drone.providers. A secret value never lands in the manifest, the tree or a record: a provider names its key by :key and the resolver returns it at call time. N011 error: a health-check entry or a program sink that is not a module:function string (subject = the name or section). N012 error: a provider :key while secrets.resolve is a program that cannot be imported (subject = provider).
- Invariant: the wash section is wash{design blueprint executor worker record-path slot options}; default slot (preset v2-wash), options (); closure-count, skepticism-after, emphasis-after, escalate-after and token-budget leave the core (they are v2-wash preset options, read only by that preset), so N003 no longer checks them. New section log{sink}, default records; get-setting accepts wash.slot, wash.options and log.sink.
- Invariant: the manifest layers are settings reached from the root: RECORDS is c-tree records-dir(ROOT) (default .taskdagger, cv-records), so the paths below read RECORDS/manifest.tdg and RECORDS/manifests/*.tdg.
- Invariant: load-manifest reads ROOT/.taskdagger/manifest.tdg and every ROOT/.taskdagger/manifests/*.tdg (sorted), checks forms with the vocabulary (V codes pass through), and never raises for user errors; a missing .taskdagger directory gives defaults with no diagnostics.
- Invariant: Every consumer reads settings through get-setting(manifest, 'a.b') with the dotted key paths of the layout above (dc-settings): readiness, enforcement.mode (spec-only|validated|enforced), enforcement.chunk-gate (contract|stub|verified), enforcement.start-on-observed (bool), enforcement.drift-policy, retry.max, retry.backoff-seconds, quality.threshold (int 0..100), stubs.*, wash.*, drone.*; an unknown key raises KeyError.
- Invariant: Human gates match task ids by fnmatch glob; a gated task must pass waiting-human and human-approve events before start (c-state S008).
- Invariant: List indexes in subjects are 0-based.
- Invariant: Diagnostic codes: N001 requested profile not found, N002 more than one base manifest, N003 value out of range (minimums: concurrency.* 1, retry.max 0, retry.backoff-seconds 0, retry.max-total-failures 1, retry.checkpoint-interval 1, fixture-runner.timeout-seconds 1, max-retries 0, design.recursion-depth-limit 1; quality.threshold 0..100), N004 max-tasks-per-chunk greater than global-max-in-progress, N005 duplicate manifest name, N006 empty gate or override pattern, N007 drone default-provider or per-task provider not declared, N008 file matching file-index include has no entry (warning), N009 absolute or home path in a path setting, N010 file-index entry names a missing file.
  - `f-defaults`: defaults() -> Manifest (a fresh dict each call); entry tests.adapters.manifest:manifest-defaults-pick
  - `f-get-setting`: get-setting(manifest: dict, key: str) -> value at the dotted key path; KeyError for an unknown key; entry tests.adapters.manifest:manifest-get-setting
  - `f-records-path`: records-path(root: str, value: str) -> str, ROOT-relative; entry taskdagger.manifest:records-path
  - `f-merge-layers`: merge-layers(layers: list[dict]) -> dict; never mutates its inputs; entry taskdagger.manifest:merge-layers
  - `f-load-manifest`: load-manifest(root: str, profile: str|None = None, cli: dict|None = None) -> tuple[Manifest, list[Diagnostic]]; entry tests.adapters.manifest:manifest-load-retry
  - `f-validate-manifest`: validate-manifest(manifest: dict) -> list[Diagnostic]; entry tests.adapters.manifest:manifest-validate-over-defaults
  - `f-task-settings`: task-settings(manifest: dict, task-id: str, cli: dict|None = None) -> dict, after matching task-overrides in order and then cli. Keys: readiness <- readiness, retry-max <- retry.max, wash <- wash.worker, drone <- false unless overridden, drone-provider <- drone.default-provider, drone-max-rounds <- that provider's max-rounds or nil, mode <- enforcement.per-contract[id] else enforcement.mode; task-overrides :settings use these same flat keys.; entry tests.adapters.manifest:manifest-task-settings
  - `f-human-gates`: human-gates(manifest: dict, task-ids: list[str]) -> list[str], sorted ids matching any gate pattern; entry tests.adapters.manifest:manifest-human-gates
  - `f-check-file-index`: check-file-index(manifest: dict, root: str) -> list[Diagnostic]; () when file-index is disabled; entry tests.adapters.manifest:manifest-file-index

### c-maturity

- Owner: `c-maturity`, artifacts src/taskdagger/maturity.hy
- Signature: Maturity in {observed, provisional, frozen, broken}; target may also be discarded (observed only)
- Invariant: Legal moves: observed->provisional (adopt), observed->frozen (promote only), observed->discarded, provisional->frozen (gate-ok required), frozen->broken (reason required), broken->provisional (reopen). Nothing else; frozen is otherwise immutable.
- Invariant: transition returns (new-maturity, diagnostics); on any error new-maturity equals current.
- Invariant: promote via fixtures needs at least one Evidence item and every item ok; via ratification needs a non-empty rationale and reviewer; either path alone suffices; the result records via, by, rationale and evidence count for provenance.
- Invariant: is-stale compares a recorded v2 full hash with hash-v2 of a re-extracted subset.
- Invariant: Diagnostic codes: C101 illegal transition, C102 no-op transition (warning), C103 freeze without passing gate, C104 break without reason, C110 promote from non-observed, C111 fixture evidence empty or failing, C112 ratification without rationale or reviewer, C120 touched parameter untyped in a skeleton.
- Invariant: Bad argument values (unknown maturity, unknown via) raise ValueError.
  - `f-transition`: transition(current: str, target: str, subject: str, gate-ok: bool = False, reason: str|None = None, via-promote: bool = False) -> tuple[str, list[Diagnostic]]; entry taskdagger.maturity:transition
  - `f-promote`: promote(current: str, subject: str, via: 'fixtures'|'ratification', evidence: list[Evidence]|None = None, rationale: str|None = None, by: str|None = None) -> tuple[str, dict, list[Diagnostic]]  ; dict = {via, by, rationale, evidence-count}; entry tests.adapters.maturity:promote-sample
  - `f-is-stale`: is-stale(recorded-full: str, current: HashSubset) -> bool; entry tests.adapters.maturity:is-stale-case
  - `f-extract-skeleton`: extract-skeleton(source: str, name: str, source-file: str, commit: str, at: str) -> Node  ; Python source only, via ast; entry tests.adapters.maturity:skeleton-text
  - `f-skeleton-complete`: skeleton-complete(signature: str, subject: str, touched: list[str]) -> list[Diagnostic]  ; complete when every touched parameter and the return ('return') are annotated; entry taskdagger.maturity:skeleton-complete
  - `f-retire-seam`: retire-seam(model: Model, contract-id: str, merged-into: str, reason: str) -> Node  ; the how-not recording that the seam existed and why it was removed; entry tests.adapters.maturity:retire-seam-text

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

### c-render

- Owner: `c-render`, artifacts src/taskdagger/render.hy, tests/adapters/render.hy
- Signature: (-> (bundle :model Model :audience Sym) (bundle :docs StrMap :diagnostics DiagList))
- Invariant: render-docs returns relative path -> text for exactly: mission.md, spec.md, contracts/TIER.md per tier chunk (TIER = the chunk id), plan.md, scenarios.md, walkthrough.md, glossary.md, decisions.md; a kind with no forms still gets its file with a 'None.' line.
- Invariant: Line 1 of every file is '<!-- generated by taskdagger from suite DIGEST; do not edit -->' where DIGEST is digest-forms of all suite forms sorted by canonical text; line 2 is empty.
- Invariant: Text uses \n line ends, no trailing spaces and ends with one newline; output depends only on the model and audience (no clock, no paths).
- Invariant: audience human renders every :gloss with render-gloss; audience agent prints the gloss canonical form instead; any other audience raises ValueError.
- Invariant: glossary.md body is '# Glossary', a blank line, then one line per term sorted by symbol: '- **SYM** (CAT): TEXT'.
- Invariant: decisions.md lists each decision with its chosen option and reason, then every rejected option with its reason.
- Invariant: Form mapping, each section titled by its head in the order listed, forms in source order: mission.md: suite, intent-brief, why, why-not, principle; spec.md: phase, term, what, what-not, how, how-not, decision, claim, convention, open-question, prior-art; scenarios.md: scenario; walkthrough.md: walk, sorted by :step.
- Invariant: plan.md uses derive-plan(model)[0]; plan diagnostics are not rendered; with no project contract the plan.md body is 'None.'. contracts/TIER.md lists each contract's signature, invariants and fixture labels.
- Invariant: write-docs writes each file with atomic-write under OUT-DIR and returns the sorted paths relative to OUT-DIR; the default OUT-DIR is ROOT/docs. write-docs and check-docs load the suite with c-expand load-expanded (dc-reneg-build6), so contracts written as project macro calls are rendered like any other.
- Invariant: check-docs diagnostics, subject = relative path: D001 missing generated file, D002 stale file (bytes differ), D003 extra .md file under OUT-DIR not in the rendered set; a missing OUT-DIR gives D001 for every file.
- Invariant: pack-suite returns one aimpack text (dc-aimpack, munpack-readable MIME): headers MIME-Version: 1.0 and Content-Type: multipart/mixed; boundary="B"; then one part per path of c-tree reached-files, in that order (the root walk, never a folder glob).
- Invariant: Boundary rule (deterministic): B = 'taskdagger-' + the first 16 hex of SHA-256 of all part contents joined in part order; while B occurs in any part, append '-N' with N = 1, 2, ... to the base until it does not.
- Invariant: Part body = the file bytes, then '\n' when they do not end in one, then the delimiter line '--B'; the last part is followed by '--B--'; X-Sha256 hashes the original file bytes.
- Invariant: Each part has Content-Type: text/plain; charset=utf-8, Content-Disposition: attachment; filename="RELATIVE-PATH", X-Sha256: hex sha256 of the file bytes, X-Timestamp: the injected now (UTC ISO 8601 Z), X-Author: the author argument; then a blank line and the file text unchanged.
  - `f-render-docs`: render-docs(model: Model, audience: str = "human") -> dict[str, str]; entry tests.adapters.render:render-docs-of-text
  - `f-write-docs`: write-docs(root: str, out-dir: str, audience: str = "human") -> list[str]; loads the suite at root, renders, writes; entry tests.adapters.render:write-docs-tmp
  - `f-check-docs`: check-docs(root: str, out-dir: str, audience: str = "human") -> list[Diagnostic]; entry tests.adapters.render:check-docs-tmp
  - `f-pack-suite`: pack-suite(root: str, author: str = 'taskdagger', now: str|None = None) -> str; None means utc-now(); entry tests.adapters.render:pack-part-paths

### c-state

- Owner: `c-state`, artifacts src/taskdagger/state.hy, tests/adapters/state.hy
- Signature: (-> (bundle :state Dict :event Dict :plan Plan :now Str) (bundle :state Dict :diagnostics DiagList))
- Invariant: block requires the event field reason; it adds the marker "manual" to blocked-by and records reason in the task's error; unblock clears the marker. S020 accepts "manual" as a blocker.
- Invariant: cascade blocking (exhausted fail, break-contract) never overwrites in_progress, waiting_human or partial tasks: they keep their status and each gets an S017 warning (subject task id) so the executor decides.
- Invariant: Event field types are checked before any change: ids are strings, window-seconds and check are ints (check 1..7), evidence-kind is a string; a wrong type is S014 and the state is unchanged.
- Invariant: The sync event (field contracts, the contract view id -> {maturity hash current}) runs sync-state(state, plan, contracts, now), which makes state follow the plan and the contract view: plan tasks missing from state are added pending; state tasks absent from the plan are removed when pending, ready or blocked, otherwise kept with an S027 warning; chunks are added, removed and their members, children, boundary and pool rewritten from the plan; contracts{id} maturity and hash are set from the contracts view (id -> {maturity hash}); a frozen contract whose current hash differs from its freeze hash is set broken with broken-reason "edited after freeze" and cascades; then roll-up and recompute; the sync event is appended like any other. f-apply-event fixtures with :base-suite build the state from that suite's plan and apply events to the plan of :suite, ending with a sync event carrying :sync-contracts (a view entry with :current unlike :hash means edited after freeze). Run state never invents maturity.
- Invariant: record-evidence takes task or chunk or contract, check (int 1..7 or nil), evidence-kind, ok, detail; report-done with an evidence field appends that evidence item for the task in the same event and refuses ok false (S018, state unchanged).
- Invariant: New codes: S017 cascade skipped an active task (warning), S018 report-done with failing evidence, S027 state task no longer in the plan (warning), S028 contract maturity in state differs from the contract view (verify-state, given the view).
- Invariant: State is a dict of plain data (to-data renders it; c-store writes it as one run-state form): schema 3, revision int (0 when new; c-store owns increments), created-at, updated-at, policy{readiness chunk-gate mode start-on-observed retry-max backoff-seconds drift-policy gated: sorted task ids}, halted bool, tasks{id->{status attempts started-at completed-at eligible-at error reported bool provenance blocked-by: sorted ids partial-artifacts approved bool dispatch{worker dispatched-at window-seconds last-signal}|null}}, chunks{id->{status members children parent boundary pool started-at verified-at held bool evidence: ids}}, contracts{id->{maturity stub observed-at provenance hash broken-reason}}, evidence[{id ev-N, task|chunk|contract, check int|null, kind (from the record-evidence event field evidence-kind, default fixture), ok, detail, at}], events[{seq at kind ...event fields}], metrics{by-status counts, attempts, failures, verified-pools, unverified-pools}.
- Invariant: Task states: pending ready in_progress completed failed blocked skipped waiting_human partial. Transitions (event: from -> to): start ready|partial -> in_progress; report-done in_progress -> in_progress (sets reported); dispatch ready -> ready, sets dispatch{worker dispatched-at=now window-seconds last-signal=now}; complete in_progress -> completed only when reported; fail in_progress -> ready while attempts < retry-max, else failed; partial in_progress -> partial; skip pending|ready|blocked|waiting_human|failed|partial -> skipped; retry failed -> ready; block pending|ready -> blocked; unblock blocked -> pending; waiting-human ready -> waiting_human; human-approve waiting_human -> ready. resume and complete clear dispatch. Recompute moves pending -> ready via ready-fn after every event. Any other move is S001 and leaves the state unchanged.
- Invariant: complete records provenance from the event: worker-reported (default), executor-verified (needs an ok evidence item for the task, else S009) or executor-authored. A task is never completed unreported (S005).
- Invariant: fail increments attempts and sets eligible-at = now + backoff-seconds * 2^(attempts-1) (advisory for dispatchers; start does not check it); at attempts = retry-max the task fails (S011 warning, assess its contract) and every transitive dependent not completed or skipped becomes blocked with the failed id in blocked-by. retry, skip or completion of a blocker removes it from every blocked-by; a task whose blocked-by empties becomes pending, then recompute.
- Invariant: start of a gated task that is not approved is S008; waiting-human then human-approve sets approved.
- Invariant: break-contract sets maturity broken; every task requiring it and not completed or skipped becomes blocked by the contract id; a chunk whose child chunk's boundary contract broke becomes blocked; drift-policy halt sets halted. freeze-contract (provisional|broken|observed -> frozen, records hash; an already frozen contract is S016 and leaves the state unchanged) removes the id from every blocked-by and recomputes; a blocked chunk returns to building or pending by roll-up.
- Invariant: Chunk states: pending building verifying verified failed blocked. Roll-up after every event: pending -> building when any member left pending/ready or any child chunk left pending (a chunk with only sub-chunks builds through them); building -> verifying when every member is completed or skipped and every child chunk is verified; a member failed -> failed. verified only by verify-chunk; fail-chunk verifying -> failed; restart-chunk failed -> building, clears its evidence and sets held; roll-up leaves a held chunk building, not moving it to verifying, until after a later event that changes a member's status or records evidence for that chunk, which clears held. Illegal chunk moves are S012.
- Invariant: verify-chunk needs status verifying (else S012), every boundary contract frozen (else S007, one per contract, by contract id) and an ok evidence item for that chunk for each check 1..7 (member suites, internal composition, boundary fixtures vs real, interaction, semantic alignment, metric, no undeclared boundaries; else one S006 naming the missing checks, emitted after the S007s); a chunk with pool ui also needs ok evidence of kind screenshot (else S013). Only then verified, and its outputs become visible (visible-outputs).
- Invariant: new-state fills policy from the manifest with c-manifest get-setting: readiness, enforcement.chunk-gate, enforcement.mode, enforcement.start-on-observed, retry.max, retry.backoff-seconds, enforcement.drift-policy, and gated = human-gates over the plan's task ids. Every contract starts with stub false.
- Invariant: Readiness is recomputed through the injected ready-fn(plan, state) -> list of task ids (default c-readiness ready-tasks), which reads only task status, contract maturity and stub, chunk status and policy.
- Invariant: record-stub sets contracts[id].stub = true for a frozen contract; a contract not frozen is S015 and leaves the state unchanged.
- Invariant: record-evidence appends an evidence item; it never changes a status. note appends an event with its timestamp; notes never overwrite.
- Invariant: apply-event never mutates its input state or the plan; the plan is immutable and never stored in state; events append in order with seq.
- Invariant: Diagnostic codes: S001 illegal task transition, S002 unknown task, S003 unknown chunk, S004 unknown contract, S005 complete without report-done, S006 chunk verification evidence missing, S007 boundary contract not frozen at verify, S008 start of an unapproved gated task, S009 executor-verified without evidence, S010 unknown event kind, S011 retries exhausted (warning), S012 illegal chunk transition, S013 ui pool without screenshot evidence, S014 event missing a required field, S015 record-stub on a contract that is not frozen, S016 freeze-contract on a contract already frozen. verify-state: S020 blocked with no broken contract or failed task in blocked-by, S021 chunk status disagrees with roll-up, S022 chunk member not in tasks, S023 in_progress without started-at, S024 completed without provenance, S025 schema version not 3, S026 plan task missing from state. reconcile: S030 in_progress task with now - dispatched-at > window-seconds and worker not in live-workers (warning). preflight: S040 no state, S042 boundary contract not frozen, S043 frozen contract without passing fixture evidence, S044 stub missing while stubs enabled; S042-S044 are errors in enforced mode and warnings otherwise.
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

### c-store

- Owner: `c-store`, artifacts src/taskdagger/store.hy, tests/adapters/store.hy
- Signature: (-> (bundle :root Str :state Dict :expected-revision IntOrNil) (bundle :revision Int))
- Invariant: Layout: RECORDS = c-tree records-dir(ROOT), default ROOT/.taskdagger (cv-records). It holds state.tdg, checkpoints.tdg, freezes.tdg and the directories stubs/, work-orders/, contract-archive/, fixture-reports/, manifests/, wash/; every path stays inside ROOT (resolve-in-root). No record is JSON.
- Invariant: state.tdg holds one form (run-state K V ...): write-canonical of to-data(state) with its plist after the head; load-state reads it with read-file and from-data.
- Invariant: Record keys and record ids are written through encode-key: a character a keyword cannot hold, and %, as %XX of its UTF-8 bytes; reading decodes them. So an id such as the bridge's project:NAME or edge:a:b is written and read back unchanged, and every key made only of keyword characters is written as before (dc-fix6-D, r6d-3).
- Invariant: save-state runs under fsutil locked on RECORDS/state.lock: it reads the revision on disk (None when there is no state.tdg); if it differs from expected-revision it raises StaleStateError with code T001 and writes nothing (a lost race is a caller retry, not a user diagnostic); else it writes the state with revision = expected + 1 (1 when None) by atomic-write and returns the new revision. The input dict is not mutated.
- Invariant: load-state raises FileNotFoundError when state.tdg is absent, StateError T003 when state.tdg has a ReadError or is not exactly one run-state form, StateError T002 when schema is not 3.
- Invariant: append-checkpoint hands each event to the log sink that get-setting(manifest, 'log.sink') names: records (default) appends one canonical (checkpoint :revision N :at T :event PLIST) line to RECORDS/checkpoints.tdg under the same lock, never rewriting a line; (program ENTRY) also calls ENTRY with the event form. With the events log in state, init plus checkpoints reconstructs state (replay-events).
- Invariant: Freeze record RECORDS/freezes.tdg (the freeze ledger), the one home of gate outcomes (dc-fix6-A, S1): one canonical (freeze ID :recipe 2 :hash FULL :content C [:broken REASON] :at T :by B) per line, sorted by id, rewritten whole by atomic-write under the same lock. :hash is the replay key exactly as v2 defines it (recipe v2 over signature, invariants, fixtures and side effects; c-expand contract-digest over expanded output); :content is c-expand content-digest of the whole expanded contract (S2), so any change to a frozen contract's expansion shows. It is design history, not run state: load-ledger returns {} when absent; save-ledger writes the whole ledger; init --force, sync and every state write leave it untouched. record-freeze(root, id, hash, by, now, content) adds or replaces ID's entry (a re-freeze after renegotiation drops :broken); record-break(root, id, reason, by, now) marks ID's entry :broken REASON and keeps its digests (history), KeyError when ID has no entry. Only freeze-contract, promote-contract to frozen and break-contract write it. For taskdagger's own design, tools/record_hashes.py writes it until the freeze-contract command replaces the tool (suite :outputs freeze-record).
- Invariant: Error codes: T001 stale revision, T002 schema mismatch, T003 unreadable state, T004 event without kind (StateError, a ValueError subclass).
  - `f-init-layout`: init-layout(root: str) -> dict[str, str] of name -> root-relative path; creates missing directories, idempotent; entry tests.adapters.store:store-init-dirs
  - `f-save-state`: save-state(root: str, state: dict, expected-revision: int|None) -> int; entry tests.adapters.store:store-save-sequence
  - `f-load-state`: load-state(root: str) -> dict; entry tests.adapters.store:store-load
  - `f-append-checkpoint`: append-checkpoint(root: str, revision: int, event: dict, now: str = utc-now()) -> int, the line count after appending; entry tests.adapters.store:store-checkpoints

### c-stubs

- Owner: `c-stubs`, artifacts src/taskdagger/stubs.hy, tests/adapters/stubs.hy
- Signature: (-> (bundle :model Model :contract Str :language Str) (bundle :text Str))
- Invariant: Python stub: one def named after the entry's function (hy-mangled), parameters from the fixtures' input keys in first-seen order, all keyword with default None; body compares the keyword arguments to each output fixture's from-data input and returns that fixture's from-data expected output; any other call raises NotImplementedError naming the contract id.
- Invariant: Hy stub: self-contained (imports nothing from taskdagger, so it runs wherever Hy runs): a defn named after the entry function with keyword-only parameters as for the Python stub, a literal fixture lookup table, and the same return and NotImplementedError behaviour. It uses Hy brackets, so it is verified by Hy's own reader (hy.read-many) and by importing it, never by read-hy (whose D2 grammar rejects brackets).
- Invariant: Error fixtures are not reproduced: a stub only returns.
- Invariant: The header comment carries the contract id and its signature-hash, so a stale stub is detectable.
- Invariant: write-stub(root, model, contract-id, language, manifest) writes ROOT/STUB-BASE/CONTRACT-ID.py or .hy (STUB-BASE = c-manifest records-path(root, get-setting(manifest, 'stubs.output-path')), default .taskdagger/stubs, so RECORDS/stubs) with atomic-write; overwrite policy get-setting(manifest, 'stubs.overwrite'): never, always or if-contract-changed (compare the header hash).
- Invariant: Callers pass the expanded model (c-expand load-expanded, dc-reneg-build6), so a contract written as a project macro call gets a stub like any other.
- Invariant: StubError(code) codes: K001 contract has no :entry, K002 unsupported language, K003 contract has no output fixture.
  - `f-generate-stub`: generate-stub(model: Model, contract-id: str, language: str = 'python') -> str; entry tests.adapters.stubs:stub-behaviour
  - `f-write-stub`: write-stub(root: str, model: Model, contract-id: str, language: str = 'python', manifest: Manifest|None = None) -> str|None root-relative path, None when the policy skipped it; entry tests.adapters.stubs:write-stub-tmp

### c-workorder

- Owner: `c-workorder`, artifacts src/taskdagger/workorder.hy, tests/adapters/workorder.hy
- Signature: (-> (bundle :model Model :plan Plan :task Str :manifest Manifest) (bundle :text Str))
- Invariant: Spec Citations carries, for each cited node, its id, each prose field it has (:text, a decision's :chose and :why, a convention's :rule, a template's :doc), its why chain (what -> why, how -> what -> why) and its cite urls, then the generated text of the walkthrough steps and scenarios that validate or exercise the task's whats; all of it is generated from the tree (F-workorder-11); no new H2 section. c-expand calls the section renderers as generators, so work-order sections are expansion outputs.
- Invariant: Self-containment: for every contract or function id that the task's contract text and emitted dependency signatures name (backquoted or bare, matched against the model's contract ids), and transitively for ids those contracts name, at any tier, the order carries that contract's signature and invariants under Referenced Contracts (a new H2 after Dependency Contracts, omitted when empty). Shared fixture data that the contract's fixtures name is described in the owning module contract's invariants and quoted there.
- Invariant: self-contained-check (O002) flags any known contract id (contract-ids, default known-ids; the CLI passes the model's contract ids) in the order text whose definition section is absent, and any src/ path the order does not carry, quoted or not; a backquoted id or citation must resolve among known-ids.
- Invariant: A path is carried when the order itself carries it: the task's own outputs (own-outputs and the Task section's Artifacts, Yours to create or modify and Shared, read only lines), the Write Safety, Files and Source Material sections, the artifacts lines of Dependency Contracts (deps and requires), the Owner lines of Referenced Contracts, and its test data (every path in the Fixtures section and in quoted Shared fixture data). O001 and O002 exempt exactly the carried paths, matched as whole tokens, so a worker never meets a path it cannot see; every other path is flagged.
- Invariant: One work-order format (dc-reneg-build7): this generator is the only writer of work orders, taskdagger's own build included, and every order carries every section v2's work-order template requires for a task (contract hash, task, acceptance criteria with how to verify, mode, provided and required contracts, semantic conventions, testing requirements, write safety, wash, chunk context, warm start, worker protocol) plus the redo's spec citations, why chain and how-nots.
- Invariant: H1 is '# Work Order: TASK-ID'. H2 sections appear in exactly this order, conditional ones omitted when their condition is false: Contract Hash, Task, Acceptance Criteria, Mode, Contract, Dependency Contracts, Referenced Contracts [non-empty], Fixtures, Semantic Conventions, How-Nots, Composability Requirements, Testing Requirements, Write Safety [an artifact path already exists under the project folder, or the task :writes-design, or the order is generated from the tree alone], Wash [task :wash true and get-setting(manifest, 'wash.worker') or the task override true], Drone Execution [task :drone true or the task's tier is in get-setting(manifest, 'drone.eligible-tiers')], Chunk Context [task in a chunk], Warm Start [c-archive archive-lookup verdict is hit_convention_mismatch, partial_warm_start:n/m or warm_start_candidate], Source Material [task kind docs], Files, Spec Citations, Completion Protocol.
- Invariant: Task lists ID, kind, description, the Artifacts line (the task's :artifacts), the line 'Yours to create or modify:' with the task's paths (its artifacts, its test path and every tests/data/ path its own contracts name, each once) that no task before it in plan order names, a 'Shared, read only' line with the paths an earlier task names (when any), then chunk and readiness when set.
- Invariant: Acceptance Criteria opens with 'Run every command from the project folder, the folder that holds SUITE/' (SUITE = the suite root's folder name) and lists, numbered: every fixture passes, with the command `taskdagger --suite SUITE contract-validate ID` and every own contract that has fixtures; the tests at the test path pass with the test command the Semantic Conventions give; for a task without :writes-design, SUITE/ is not edited and expand --check and lint report no errors, for a :writes-design task, writes under SUITE/ only to its own paths, then expand regenerates every :outputs row and expand --check and lint report no errors; code uses only the contracts listed under Dependency and Referenced Contracts, the standard library and what the conventions allow; only the paths listed as yours are created or modified.
- Invariant: Mode is one line, 'MODE: EXPLANATION', MODE = task-settings(manifest, task-id) mode: spec-only (the contracts are the specification; report which fixtures ran), validated (every fixture must pass before done), enforced (every fixture and test must pass, chunk verification gates on them, the report carries the acceptance commands' output).
- Invariant: Contract Hash gives hash-v2(hash-input-from-form(model, the contract Form)) -> HashResult, showing full and short; c-archive archive-lookup(archive, model, contract-id, conventions) -> Lookup(verdict, short-hash, matched) decides the archive sections; on verdict hit the section says to replay the archived implementation and the rest of the order is still generated.
- Invariant: Dependency Contracts lists only contracts of the task's direct deps: id, provider task, status, artifact paths, signature, then one line per other contract that dependency's build task holds (the id in backquotes, then its signature, then '; entry E' when it has an :entry). Referenced Contracts adds the same function lines to each referenced build-task contract, and the ids those dependency lines name join the referenced ids. Nothing else of the DAG appears.
- Invariant: Semantic Conventions lists every convention whose :applies-to names the task's contract, one of its own contracts or an ancestor contract (a convention on the project contract applies to every task, v2's applies_to '*'), or the sentence 'No semantic conventions apply to this contract.', followed by 'Where a convention and the contract disagree, the contract governs; the disagreement is a defect in one of them, so report STUCK rather than resolving it yourself.'
- Invariant: How-Nots lists every how-not whose :of is the contract, one of its :for whats or hows, or an ancestor contract, with reason; or 'No recorded how-nots apply.'
- Invariant: Composability Requirements is slot Composability Requirements/lines of the work-order template as bullets: type 0's composability rule (t0-composability).
- Invariant: Testing Requirements names the task's :test-path ('Test path: P') then slot Testing Requirements/lines as bullets: tests are part of the task and cover only its own artifacts ({artifacts}), then v2's testing rules from the tree (r-work-order-template-9, -10, -11).
- Invariant: Write Safety lists the artifacts that already exist (slot existing), the writes-design slot for a :writes-design task, and slot rules as bullets: v2's write-safety rules from the tree (r-work-order-template-12, -13, -14).
- Invariant: Wash carries tree-template slots throughout: intro (r-work-order-template-16), slot with get-setting(manifest, 'wash.slot'), then what the worker runs, so a worker with no skill and no taskdagger CLI can wash (v2 work-order template step 11): for (preset v2-wash) the preset's prompt text as a block quote, run as written for one generation; for (prompt PATH) that file's text under the suite root as a block quote (a missing file says so); for (skill NAME) the skill to load; for (program ENTRY) that the program runs it. It names no taskdagger command. groups-intro, groups (the wash doc's own A found, B ruled out and C not settled rules r-wash-6, r-wash-7 and t0-unsure-c) and own-patch follow, never a code copy.
- Invariant: Chunk Context lists chunk, members, boundary contracts, cross-chunk stubs consumed (each dependency outside the chunk with its stub path when enforcement.chunk-gate is stub, else none) and the verification task. Warm Start ends 'Patch the previous implementation to satisfy the current contract rather than rebuilding from scratch.' Source Material lists every file the suite reaches as SUITE/FILE, read whole, the .tdg files winning over any rendered view, and the artifacts of the plan's other docs tasks as read-only siblings.
- Invariant: Files is a table: path, line range, anchor, sha256 (full 64 hex of the file bytes) with its short hash (first 16 hex, dc-short-hash) shown alongside, UTC modification time; one row per artifact and per dependency artifact that exists. Artifact paths are relative to the project folder, the folder that holds the suite root (the folder the Acceptance Criteria run from, cv-build-paths), so existence and the Files rows resolve there, never under the suite root.
- Invariant: generate-work-order(..., read-files=True): with read-files false the order is generated from the tree alone and reads no file: Files says so in one line and Write Safety is always carried, because the same order serves a first build and a rebuild (v2 carries write safety whenever a task may modify existing files).
- Invariant: Spec Citations also carries, for every node in a why chain tagged :by type0, its :source and :quote, and for every (cite ...) form its URL or PATH:LINE and its quote, so the worker gets type 0's words and where they were said (type 0, chat 94999792 t44.2). The worker gets this order and nothing else, so the order holds everything task-specific.
- Invariant: Completion Protocol asks for exactly one of: DONE with a summary and the tests run and their result, or STUCK with every blocker found, not just the first; mode enforced adds pasting the acceptance commands' output; a Wash section adds washing before reporting, DONE or STUCK alike; drone orders also ask for mode and round trips; it ends 'If the Semantic Conventions name a report file, write the report there.'
- Invariant: Work-order prose lives in the tree (type 0, 2026-12-23 09:48 and 09:52; dc-fix6-b): every sentence an order carries is a block of the work-order template, the rendered text of template t-work-order (design/skill/work-order.tdg), whose '## ' headings are the order's sections and whose '### KEY' headings are slots; the code adds only data (ids, paths, signatures, hashes, field labels). {name} in a block marks a value the generator puts in (suite, task-id, test-path, fixture-ids, artifacts, paths, slot, verdict, entry, mode); other brace text stays as written. generate-work-order(..., template) takes that text: callers pass c-derive template-text(model, 't-work-order') when the root holds the template, else the shipped copy, templates/work-order.md beside the module (a view of taskdagger's own t-work-order, package data), is read. A section renderer called directly with no template in its context uses the shipped parsed template; a supplied template without a slot the order needs raises KeyError.
- Invariant: Prompt context follows get-setting(manifest, 'enforcement.chunk-gate'): contract quotes the signature only, stub mode adds the stub path, verified mode adds dependency evidence status.
- Invariant: Callers pass the expanded model (c-expand load-expanded, dc-reneg-build6), so a contract written as a project macro call gets an order like any other.
- Invariant: Uses c-plan's Plan as defined there: Plan.tasks id->Task (deps, requires, chunk, wash, drone, tier), Plan.chunks id->Chunk; settings only through c-manifest get-setting.
- Invariant: Generation is pure apart from reading artifact files for the Files table and Write Safety (none with read-files false); the clock is injected.
- Invariant: split-adversarial returns (implementation, tests): implementation keeps every section of the full order (Chunk Context included when the task has a chunk) except Fixtures and Testing Requirements; tests keeps Contract Hash, Task, Acceptance Criteria, Contract, Fixtures, Semantic Conventions, Testing Requirements, Spec Citations, Completion Protocol; both keep the H1.
- Invariant: write-work-order writes RECORDS/work-orders/TASK-ID.md with atomic-write and returns the root-relative path. The c-workorder generator (registered by the caller with the other generators) emits every order as expansion output under the path the root's :outputs row work-orders names, so a hand edit to an order is L601 (c-lint-expansion) and every order is in the expansion digest.
- Invariant: work-orders(model, plan, manifest) -> dict[str, str] is that generator's content (dc-reneg-build6): one order per plan task at TIER/TASK-ID.md (TIER = the task's tier, 'unplaced' when it has none) plus index.md, which starts with c-expand's generated-by line for .md outputs and has one table row per order (tier, the unit linked to its order, kind, the order's short sha256, owned artifacts), tiers in plan order and each tier's tasks in plan order. Each order is generate-work-order stamped 'suite DIGEST' (c-expand suite-digest), never the clock, with read-files false, so the same tree gives the same bytes whatever the checkout holds; the caller joins each path to the row's path. This is the layout of build/workorders, so retiring the interim writer leaves no stray file (L603). TypeError when MODEL is not a Model.
- Invariant: Diagnostic codes: O001 skill reference path in the text (references/, SKILL.md, skills/ or a path into the skill bundle), O002 unresolved id in a backquoted id or Spec Citations entry, O003 required section missing, O004 sections out of order, O005 Testing Requirements without a test path (malformed order), O010 gate S7: no fixture can fail a stub that returns nil (every expected output is nil or the empty list and there is no error fixture), O011 gate S8: inert mechanism (function contract without :entry, so nothing can run it), O012 gate S9: an inverse pair (read/write, encode/decode, parse/serialize, load/save, to/from) exists with no integration contract containing both.
- Invariant: self-contained-check requires Task, Testing Requirements and Completion Protocol (O003, subject = section name); O005 (subject Testing Requirements) when that section has no line starting 'Test path: '; O001 subject = the matched path token, which is the whole path as written (its leading folders included, so skill/references/wash.md is one token), except a carried path (a docs or package task is meant to write skill files; its :artifacts are passed as own-outputs); O002 subject = the unresolved id; a cited node's quoted :chose, :why, :rule or :doc line is a quotation of the tree, so ids, src/ paths and skill paths inside it are neither O001 nor O002 (dc-fix6-b); an Invariant line is also quoted tree text, whose skill-path-shaped examples are not O001 file references, although contract ids in it still join the referenced ids; O004 subject = the first out-of-order section.
- Invariant: O001-O005 are errors; O010-O012 are warnings.
  - `f-generate-work-order`: generate-work-order(model: Model, plan: Plan, task-id: str, manifest: Manifest, archive: str|None = None, now=utc-now, read-files: bool = True, template: str|None = None) -> str; entry tests.adapters.workorder:work-order-headings
  - `f-split-adversarial`: split-adversarial(text: str) -> tuple[str, str] (implementation brief, test-authoring brief); entry tests.adapters.workorder:split-headings
  - `f-self-contained-check`: self-contained-check(text: str, known-ids: frozenset[str] = frozenset(), own-outputs: frozenset[str] = frozenset(), contract-ids: frozenset[str]|None = None) -> list[Diagnostic]; entry taskdagger.workorder:self-contained-check
  - `f-gate-questions`: gate-questions(model: Model, contract-id: str) -> list[Diagnostic] for S7, S8, S9; entry tests.adapters.workorder:gate-question-codes
  - `f-write-work-order`: write-work-order(root: str, task-id: str, text: str) -> str root-relative path; entry tests.adapters.workorder:write-work-order-tmp
  - `f-work-orders`: work-orders(model: Model, plan: Plan, manifest: Manifest) -> dict[str, str]; entry tests.adapters.workorder:work-order-paths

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

### f-apply-mode

- Owner: `c-freeze`, artifacts src/taskdagger/freeze.hy
- Signature: apply-mode(diagnostics: list[Diagnostic], mode: 'spec-only'|'validated'|'enforced') -> list[Diagnostic]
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

### f-archive-paths

- Owner: `c-cli`, artifacts src/taskdagger/cli.hy, src/taskdagger/__main__.py, scripts/taskdagger-cli.py, src/taskdagger/commands/purposes.hy, tests/adapters/cli.hy, tests/data/t5/make_minis.py
- Signature: archive-paths(root: str, flags: list[str], env: dict) -> tuple[str]
- Invariant: []

### f-archive-reindex

- Owner: `c-archive`, artifacts src/taskdagger/archive.hy, tests/adapters/archive.hy
- Signature: archive-reindex(archive: str) -> int, entries indexed; rewrites index.tdg atomically
- Invariant: []

### f-archive-save

- Owner: `c-archive`, artifacts src/taskdagger/archive.hy, tests/adapters/archive.hy
- Signature: archive-save(archive: str, model: Model, contract-id: str, evidence: list[Evidence], conventions: list[str] = (), work-order: str = '', implementation-ref: str = '', executor-authored: bool = False, force: bool = False, now: str = utc-now()) -> str short hash
- Invariant: []

### f-base-env

- Owner: `c-base`, artifacts src/taskdagger/base.hy, tests/adapters/base.hy
- Signature: base-env(macros: MacroTable|None = None, effects: dict|None = None) -> Env
- Invariant: []

### f-build-request

- Owner: `c-cite`, artifacts src/taskdagger/cite.hy, tests/adapters/cite.hy
- Signature: build-request(url: str) -> urllib.request.Request; raises ValueError unless the scheme is http or https
- Invariant: []

### f-bundle-fields

- Owner: `c-lint-contract`, artifacts src/taskdagger/lint_contract.hy
- Signature: bundle-fields(signature: Node, side: 'in'|'out') -> list[str]|None; None when the signature is not (-> (bundle ...) (bundle ...)); the row variable after | is not a field
- Invariant: []

### f-check-contract-json

- Owner: `c-aliases`, artifacts src/taskdagger/aliases.hy, tests/adapters/aliases.hy
- Signature: check-contract-json(contract: dict) -> list[Diagnostic]; run on a normalised contract
- Invariant: []

### f-check-docs

- Owner: `c-render`, artifacts src/taskdagger/render.hy, tests/adapters/render.hy
- Signature: check-docs(root: str, out-dir: str, audience: str = "human") -> list[Diagnostic]
- Invariant: []

### f-check-env

- Owner: `c-commands-common`, artifacts src/taskdagger/commands/common.hy, src/taskdagger/commands/__init__.hy, tests/adapters/commands_common.hy
- Signature: check-env(env) -> dict
- Invariant: []

### f-check-expansion

- Owner: `c-lint-expansion`, artifacts src/taskdagger/lint_expansion.hy, tests/adapters/lint_expansion.hy, src/taskdagger/lint_comments.hy, tests/t2/test_lint_comments.py
- Signature: check-expansion(root: str, generators: tuple = ()) -> list[Diagnostic]
- Invariant: []

### f-check-file-index

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: check-file-index(manifest: dict, root: str) -> list[Diagnostic]; () when file-index is disabled
- Invariant: []

### f-check-form

- Owner: `c-vocab`, artifacts src/taskdagger/vocab.hy
- Signature: check-form(vocab: Vocab, node: Node, allowed: frozenset[str]|None = None, path: str = '') -> list[Diagnostic]
- Invariant: []

### f-check-plan

- Owner: `c-plan-check`, artifacts src/taskdagger/plan_check.hy, tests/adapters/plan_check.hy
- Signature: check-plan(model: Model, plan: Plan, manifest: Manifest|None = None) -> list[Diagnostic]
- Invariant: []

### f-check-table

- Owner: `c-gloss`, artifacts src/taskdagger/gloss.hy, tests/adapters/gloss.hy
- Signature: check-table(vocab: Vocab, table: dict[str, Callable]|None = None) -> list[Diagnostic]; None checks the shipped dispatch table
- Invariant: []

### f-check-value

- Owner: `c-vocab`, artifacts src/taskdagger/vocab.hy
- Signature: check-value(vocab: Vocab, type: Type, node: Node, path: str) -> list[Diagnostic]
- Invariant: []

### f-check-views

- Owner: `c-derive`, artifacts src/taskdagger/derive.hy, tests/adapters/derive.hy
- Signature: check-views(root: str) -> list[Diagnostic]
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

### f-comments-of

- Owner: `c-lint-expansion`, artifacts src/taskdagger/lint_expansion.hy, tests/adapters/lint_expansion.hy, src/taskdagger/lint_comments.hy, tests/t2/test_lint_comments.py
- Signature: comments-of(text: str) -> list[tuple[int, str, bool]]
- Invariant: []

### f-comments-text

- Owner: `c-lint-expansion`, artifacts src/taskdagger/lint_expansion.hy, tests/adapters/lint_expansion.hy, src/taskdagger/lint_comments.hy, tests/t2/test_lint_comments.py
- Signature: check-text(name: str, text: str) -> list[Diagnostic]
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

### f-contract-handlers

- Owner: `c-commands-contract`, artifacts src/taskdagger/commands/contract.hy, tests/adapters/commands_contract.hy
- Signature: sorted(HANDLERS) of the contract module
- Invariant: []

### f-contract-to-form

- Owner: `c-bridge`, artifacts src/taskdagger/bridge.hy, tests/adapters/bridge.hy
- Signature: contract-to-form(contract: dict) -> tuple[SList, list[Diagnostic]]
- Invariant: []

### f-coverage-check

- Owner: `c-lint-coverage`, artifacts src/taskdagger/lint_coverage.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: []

### f-critical-path

- Owner: `c-graph`, artifacts src/taskdagger/graph.hy
- Signature: critical-path(nodes, edges, weights=None) -> dict(path: list[str], length: int)
- Invariant: []

### f-default-fetch

- Owner: `c-cite`, artifacts src/taskdagger/cite.hy, tests/adapters/cite.hy
- Signature: default-fetch(url: str, timeout: int = 20, opener: Callable = urllib.request.urlopen) -> tuple[int, str]; sends build-request(url)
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

### f-emit

- Owner: `c-cli`, artifacts src/taskdagger/cli.hy, src/taskdagger/__main__.py, scripts/taskdagger-cli.py, src/taskdagger/commands/purposes.hy, tests/adapters/cli.hy, tests/data/t5/make_minis.py
- Signature: emit(result: Result, as-sexp: bool, view: Callable|None, stdout, stderr) -> int (final exit code)
- Invariant: []

### f-eval-form

- Owner: `c-base`, artifacts src/taskdagger/base.hy, tests/adapters/base.hy
- Signature: eval-form(node: Node, env: Env) -> Any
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

### f-explain

- Owner: `c-freeze`, artifacts src/taskdagger/freeze.hy
- Signature: explain(diagnostics: list[Diagnostic]) -> str  ; one line per non-info diagnostic: 'SUBJECT: CODE TITLE. Fix: REMEDIATION', in sort-diags order; every C2xx and C1xx code has a fixed title and remediation; empty string when nothing to fix
- Invariant: []

### f-extract-skeleton

- Owner: `c-maturity`, artifacts src/taskdagger/maturity.hy
- Signature: extract-skeleton(source: str, name: str, source-file: str, commit: str, at: str) -> Node  ; Python source only, via ast
- Invariant: Result is (contract f-NAME :level function :maturity observed :interface (interface :signature SIG :side-effects (unknown)) :provenance (provenance :source-file F :commit C :extractor "taskdagger.maturity:extract-skeleton" :extracted-at AT)); SIG = name + '(' + ast.unparse(args) + ')' + (' -> ' + ast.unparse(returns) when present); the id is f- plus name with _ replaced by -.

### f-field

- Owner: `c-model`, artifacts src/taskdagger/model.hy
- Signature: field(form: Form, name: str, default=None) -> Node|default
- Invariant: []

### f-find-cycle

- Owner: `c-graph`, artifacts src/taskdagger/graph.hy
- Signature: find-cycle(nodes, edges) -> list[str]|None
- Invariant: []

### f-freeze-check

- Owner: `c-freeze`, artifacts src/taskdagger/freeze.hy
- Signature: freeze-check(model: Model, contract-id: str, evidence: list[Evidence]|None = None, registry: dict|None = None, mode: str = 'validated', legacy-object: Callable|None = None) -> FreezeReport
- Invariant: []

### f-freeze-record

- Owner: `c-tree`, artifacts src/taskdagger/tree.hy, tests/adapters/tree.hy
- Signature: freeze-record(root: str, root-info: Root|None = None) -> tuple[dict[str, dict], list[Diagnostic]]
- Invariant: []

### f-from-data

- Owner: `c-fixtures`, artifacts src/taskdagger/fixtures.hy
- Signature: from-data(node: Node) -> Python value
- Invariant: []

### f-gate-questions

- Owner: `c-workorder`, artifacts src/taskdagger/workorder.hy, tests/adapters/workorder.hy
- Signature: gate-questions(model: Model, contract-id: str) -> list[Diagnostic] for S7, S8, S9
- Invariant: []

### f-generate-stub

- Owner: `c-stubs`, artifacts src/taskdagger/stubs.hy, tests/adapters/stubs.hy
- Signature: generate-stub(model: Model, contract-id: str, language: str = 'python') -> str
- Invariant: []

### f-generate-work-order

- Owner: `c-workorder`, artifacts src/taskdagger/workorder.hy, tests/adapters/workorder.hy
- Signature: generate-work-order(model: Model, plan: Plan, task-id: str, manifest: Manifest, archive: str|None = None, now=utc-now, read-files: bool = True, template: str|None = None) -> str
- Invariant: []

### f-get-setting

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: get-setting(manifest: dict, key: str) -> value at the dotted key path; KeyError for an unknown key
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

### f-integrity

- Owner: `c-lint`, artifacts src/taskdagger/lint.hy
- Signature: integrity(diagnostics: list[Diagnostic], model: Model, load-diagnostics: list[Diagnostic]) -> LintReport
- Invariant: []

### f-is-stale

- Owner: `c-maturity`, artifacts src/taskdagger/maturity.hy
- Signature: is-stale(recorded-full: str, current: HashSubset) -> bool
- Invariant: []

### f-json-to-tree

- Owner: `c-bridge`, artifacts src/taskdagger/bridge.hy, tests/adapters/bridge.hy
- Signature: json-to-tree(dag: dict) -> tuple[list[SList], list[Diagnostic]]
- Invariant: []

### f-k-break

- Owner: `c-commands-contract`, artifacts src/taskdagger/commands/contract.hy, tests/adapters/commands_contract.hy
- Signature: k-break(args, ctx) -> Result
- Invariant: []

### f-k-freeze

- Owner: `c-commands-contract`, artifacts src/taskdagger/commands/contract.hy, tests/adapters/commands_contract.hy
- Signature: k-freeze(args, ctx) -> Result
- Invariant: []

### f-k-lint

- Owner: `c-commands-contract`, artifacts src/taskdagger/commands/contract.hy, tests/adapters/commands_contract.hy
- Signature: k-lint(args, ctx) -> Result(data: LintReport counts, diagnostics)
- Invariant: []

### f-layers-check

- Owner: `c-lint-layers`, artifacts src/taskdagger/lint_layers.hy
- Signature: check(model: Model) -> list[Diagnostic]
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

### f-lint

- Owner: `c-lint`, artifacts src/taskdagger/lint.hy
- Signature: lint(model, rules=None, reserved=('chl',), load-diagnostics=(), root=None, generators=(), effects=None) -> tuple[LintReport, list[Diagnostic]]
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

### f-load-model

- Owner: `c-commands-common`, artifacts src/taskdagger/commands/common.hy, src/taskdagger/commands/__init__.hy, tests/adapters/commands_common.hy
- Signature: load-model(ctx: Ctx) -> tuple[Model, list[Diagnostic]]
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

### f-main

- Owner: `c-cli`, artifacts src/taskdagger/cli.hy, src/taskdagger/__main__.py, scripts/taskdagger-cli.py, src/taskdagger/commands/purposes.hy, tests/adapters/cli.hy, tests/data/t5/make_minis.py
- Signature: main(argv, env, stdout) -> int
- Invariant: []

### f-make-ctx

- Owner: `c-cli`, artifacts src/taskdagger/cli.hy, src/taskdagger/__main__.py, scripts/taskdagger-cli.py, src/taskdagger/commands/purposes.hy, tests/adapters/cli.hy, tests/data/t5/make_minis.py
- Signature: make-ctx(ns: Namespace, env: dict) -> (Ctx, list[Diagnostic])
- Invariant: []

### f-match-quote

- Owner: `c-cite`, artifacts src/taskdagger/cite.hy, tests/adapters/cite.hy
- Signature: match-quote(quote: str, text: str) -> bool
- Invariant: []

### f-merge-layers

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: merge-layers(layers: list[dict]) -> dict; never mutates its inputs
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

### f-now-of

- Owner: `c-commands-common`, artifacts src/taskdagger/commands/common.hy, src/taskdagger/commands/__init__.hy, tests/adapters/commands_common.hy
- Signature: now-of(env) -> str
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

### f-pack-check

- Owner: `c-pack`, artifacts src/taskdagger/pack.hy, tests/adapters/pack.hy
- Signature: pack-check(root: str) -> list[Diagnostic]
- Invariant: []

### f-pack-suite

- Owner: `c-render`, artifacts src/taskdagger/render.hy, tests/adapters/render.hy
- Signature: pack-suite(root: str, author: str = 'taskdagger', now: str|None = None) -> str; None means utc-now()
- Invariant: []

### f-pack-tree

- Owner: `c-pack`, artifacts src/taskdagger/pack.hy, tests/adapters/pack.hy
- Signature: pack-tree(root: str, vocab: Vocab|None = None) -> str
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

### f-promote

- Owner: `c-maturity`, artifacts src/taskdagger/maturity.hy
- Signature: promote(current: str, subject: str, via: 'fixtures'|'ratification', evidence: list[Evidence]|None = None, rationale: str|None = None, by: str|None = None) -> tuple[str, dict, list[Diagnostic]]  ; dict = {via, by, rationale, evidence-count}
- Invariant: []

### f-provenance-check

- Owner: `c-lint-provenance`, artifacts src/taskdagger/lint_provenance.hy
- Signature: check(model: Model) -> list[Diagnostic]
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

### f-ref-edges

- Owner: `c-lint-refs`, artifacts src/taskdagger/lint_refs.hy
- Signature: ref-edges(model: Model) -> list[tuple[str, str, str]] of (source-id, field, target-id) in load order, duplicates kept
- Invariant: []

### f-refs-check

- Owner: `c-lint-refs`, artifacts src/taskdagger/lint_refs.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: []

### f-render-docs

- Owner: `c-render`, artifacts src/taskdagger/render.hy, tests/adapters/render.hy
- Signature: render-docs(model: Model, audience: str = "human") -> dict[str, str]
- Invariant: []

### f-render-gloss

- Owner: `c-gloss`, artifacts src/taskdagger/gloss.hy, tests/adapters/gloss.hy
- Signature: render-gloss(gloss: Node, subject: str, terms: dict[str,str]|None = None) -> str
- Invariant: []

### f-render-view

- Owner: `c-derive`, artifacts src/taskdagger/derive.hy, tests/adapters/derive.hy
- Signature: render-view(model: Model, kind: str, checks: list[Diagnostic] = (), template: str|None = None) -> str|dict[str, str]
- Invariant: []

### f-rendered

- Owner: `c-derive`, artifacts src/taskdagger/derive.hy, tests/adapters/derive.hy
- Signature: rendered(root: str) -> tuple[dict[str, str], list[str]]
- Invariant: []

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

### f-retire-seam

- Owner: `c-maturity`, artifacts src/taskdagger/maturity.hy
- Signature: retire-seam(model: Model, contract-id: str, merged-into: str, reason: str) -> Node  ; the how-not recording that the seam existed and why it was removed
- Invariant: []

### f-rules-check

- Owner: `c-lint-rules`, artifacts src/taskdagger/lint_rules.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: []

### f-run-check

- Owner: `c-base`, artifacts src/taskdagger/base.hy, tests/adapters/base.hy
- Signature: run-check(check: Node, model: Model, env: Env) -> dict|Diagnostic
- Invariant: []

### f-run-contract

- Owner: `c-fixtures`, artifacts src/taskdagger/fixtures.hy
- Signature: run-contract(model: Model, contract-id: str, ...) -> list[Evidence], one per fixture in order; contracts without an :entry give one failed item 'no entry'
- Invariant: []

### f-run-fixture

- Owner: `c-fixtures`, artifacts src/taskdagger/fixtures.hy
- Signature: run-fixture(model: Model, contract: Form, fixture: Node, resolve=import-entry, now=utc-now) -> Evidence
- Invariant: []

### f-save-state

- Owner: `c-store`, artifacts src/taskdagger/store.hy, tests/adapters/store.hy
- Signature: save-state(root: str, state: dict, expected-revision: int|None) -> int
- Invariant: []

### f-schema-check

- Owner: `c-aliases`, artifacts src/taskdagger/aliases.hy, tests/adapters/aliases.hy
- Signature: schema-check(dag: dict, allow-conflict: bool = False) -> SchemaReport(tasks: int, with-contract-ids: tuple[int, int], contract-ready: tuple[int, int], mapped: dict[str, int], conflicts: int, diagnostics: list[Diagnostic]); pairs are (before, after)
- Invariant: []

### f-self-contained-check

- Owner: `c-workorder`, artifacts src/taskdagger/workorder.hy, tests/adapters/workorder.hy
- Signature: self-contained-check(text: str, known-ids: frozenset[str] = frozenset(), own-outputs: frozenset[str] = frozenset(), contract-ids: frozenset[str]|None = None) -> list[Diagnostic]
- Invariant: []

### f-short-hash

- Owner: `c-hashing`, artifacts src/taskdagger/hashing.hy
- Signature: short-hash(full: str) -> str  = first 16 chars; full must be 64 lowercase hex
- Invariant: []

### f-signature-hash

- Owner: `c-hashing`, artifacts src/taskdagger/hashing.hy
- Signature: signature-hash(contract: HashSubset, recipe: int) -> HashResult
- Invariant: []

### f-skeleton-complete

- Owner: `c-maturity`, artifacts src/taskdagger/maturity.hy
- Signature: skeleton-complete(signature: str, subject: str, touched: list[str]) -> list[Diagnostic]  ; complete when every touched parameter and the return ('return') are annotated
- Invariant: []

### f-split-adversarial

- Owner: `c-workorder`, artifacts src/taskdagger/workorder.hy, tests/adapters/workorder.hy
- Signature: split-adversarial(text: str) -> tuple[str, str] (implementation brief, test-authoring brief)
- Invariant: []

### f-ste-check

- Owner: `c-gloss`, artifacts src/taskdagger/gloss.hy, tests/adapters/gloss.hy
- Signature: ste-check(sentences: list[str], meanings: dict[str, list[str]]|None = None) -> list[Diagnostic]
- Invariant: []

### f-task-settings

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: task-settings(manifest: dict, task-id: str, cli: dict|None = None) -> dict, after matching task-overrides in order and then cli. Keys: readiness <- readiness, retry-max <- retry.max, wash <- wash.worker, drone <- false unless overridden, drone-provider <- drone.default-provider, drone-max-rounds <- that provider's max-rounds or nil, mode <- enforcement.per-contract[id] else enforcement.mode; task-overrides :settings use these same flat keys.
- Invariant: []

### f-terms-check

- Owner: `c-lint-terms`, artifacts src/taskdagger/lint_terms.hy
- Signature: check(model: Model, reserved: tuple[str, ...] = ('chl',)) -> list[Diagnostic]
- Invariant: []

### f-to-data

- Owner: `c-fixtures`, artifacts src/taskdagger/fixtures.hy
- Signature: to-data(x) -> Node
- Invariant: []

### f-topo-order

- Owner: `c-graph`, artifacts src/taskdagger/graph.hy
- Signature: topo-order(nodes, edges) -> dict(order: list[str], cycle: list[str]|None)
- Invariant: []

### f-transition

- Owner: `c-maturity`, artifacts src/taskdagger/maturity.hy
- Signature: transition(current: str, target: str, subject: str, gate-ok: bool = False, reason: str|None = None, via-promote: bool = False) -> tuple[str, list[Diagnostic]]
- Invariant: []

### f-tree-to-json

- Owner: `c-bridge`, artifacts src/taskdagger/bridge.hy, tests/adapters/bridge.hy
- Signature: tree-to-json(model: Model) -> dict
- Invariant: []

### f-unpack-tree

- Owner: `c-pack`, artifacts src/taskdagger/pack.hy, tests/adapters/pack.hy
- Signature: unpack-tree(text: str, out-dir: str) -> list[str]
- Invariant: []

### f-validate-manifest

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: validate-manifest(manifest: dict) -> list[Diagnostic]
- Invariant: []

### f-verify-claims

- Owner: `c-cite`, artifacts src/taskdagger/cite.hy, tests/adapters/cite.hy
- Signature: verify-claims(model: Model, fetch: Callable = default-fetch, cache: str|None = None, now: str|None = None) -> tuple[list[CiteResult], list[Diagnostic]]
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

### f-work-orders

- Owner: `c-workorder`, artifacts src/taskdagger/workorder.hy, tests/adapters/workorder.hy
- Signature: work-orders(model: Model, plan: Plan, manifest: Manifest) -> dict[str, str]
- Invariant: []

### f-write-canonical

- Owner: `c-writer`, artifacts src/taskdagger/writer.hy
- Signature: write-canonical(node: Node) -> str
- Invariant: []

### f-write-docs

- Owner: `c-render`, artifacts src/taskdagger/render.hy, tests/adapters/render.hy
- Signature: write-docs(root: str, out-dir: str, audience: str = "human") -> list[str]; loads the suite at root, renders, writes
- Invariant: []

### f-write-pretty

- Owner: `c-writer`, artifacts src/taskdagger/writer.hy
- Signature: write-pretty(nodes: list[Node], width: int = 100) -> str: forms separated by a blank line; a list that fits in width stays on one line, otherwise head and first arg on the first line and each keyword field on its own line indented two spaces
- Invariant: []

### f-write-source

- Owner: `c-writer`, artifacts src/taskdagger/writer.hy
- Signature: write-source(node: Node) -> str
- Invariant: []

### f-write-stub

- Owner: `c-stubs`, artifacts src/taskdagger/stubs.hy, tests/adapters/stubs.hy
- Signature: write-stub(root: str, model: Model, contract-id: str, language: str = 'python', manifest: Manifest|None = None) -> str|None root-relative path, None when the policy skipped it
- Invariant: []

### f-write-views

- Owner: `c-derive`, artifacts src/taskdagger/derive.hy, tests/adapters/derive.hy
- Signature: write-views(root: str) -> list[str]
- Invariant: []

### f-write-work-order

- Owner: `c-workorder`, artifacts src/taskdagger/workorder.hy, tests/adapters/workorder.hy
- Signature: write-work-order(root: str, task-id: str, text: str) -> str root-relative path
- Invariant: []

### i-t0

- Owner: `i-t0`, artifacts tests/t0/test_integration.py
- Signature: (no signature)
- Invariant: Runs against the real files, not fixtures.


## Fixtures
Every fixture must pass.

Contract `f-checks-check`:
```lisp
(fixture "check holds" :input (:texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-a :level function :interface (interface :checks ((check always :of c-a true))))")) :expected-output ())
(fixture "check does not hold" :input (:texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-a :level function :interface (interface :checks ((check never :of c-a false))))")) :expected-output ((Diagnostic :code "L541" :severity error :subject "check never")))
(fixture "predicate raises" :input (:texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-a :level function :interface (interface :checks ((check bad :of c-a (/ 1 0)))))")) :expected-output ((Diagnostic :code "L540" :severity error :subject "check bad")))
(fixture "not a model" :input (:raw 5) :expected-error TypeError :notes "adapter passes :raw straight to check")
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
No recorded how-nots apply.

## Composability Requirements
- Composability is structural, not cosmetic: single responsibility, independently testable, dependencies injected, state separate from computation, helpers extractable. The contract is the complexity budget.

## Testing Requirements
Test path: tests/t2/test_lint_checks.py
- Tests are part of this task, not a follow-up: the task is not done until they pass. They cover only this task's own artifacts (src/taskdagger/lint_checks.hy, tests/adapters/lint_checks.hy).
- Test scope: assert over your own artifacts only. Do not scan directories other tasks will write into: a test that asserts the exact contents of a shared directory fails the moment a later task adds a file. Where you own a repo-wide invariant (a layout contract), assert the invariant (superset, boundary), not a snapshot of current contents.
- The contract fixtures are the floor of your test suite, not the ceiling: beyond them, write unit tests for internal correctness, meaning state transitions, side effects, sub-component interactions and semantic alignment with the conventions.
- Prefer tests that set up a realistic condition with exactly one provably correct outcome, so any deviation, from any failure mode anticipated or not, registers as a failure: one correct alignment state, infinitely many detectable wrongs. Avoid tests that only check whether one specific thing went wrong one specific way.

## Write Safety
- Write existing files atomically: write a temporary file, then rename it.
- If write, swap and cleanup fit in one tool call, write atomically everywhere. If the swap needs a separate call, use atomic writes strategically: every tool call re-sends your whole context, so a separate swap roughly doubles the write's token cost; weigh your token, quota and context situation first.
- For a very large write that quota or tokens could cut off midway, split it into several smaller appends or parts, so an interruption loses one part, not the whole operation.

## Chunk Context
- Chunk: `c-t2-lint-trust`
- Members: `c-lint-checks`, `c-lint-expansion`, `c-lint-provenance`, `c-lint-rules`
- Boundary contracts: none
- Cross-chunk stubs consumed: none
- Verification task: none

## Files
This order is generated from the tree alone, so it lists no file: read each artifact before you change it.

## Spec Citations
- wt-lint
  text: Check the tree: references resolve, ids and terms are declared once, nothing cycles, every what serves a why and every how a what, every not has a reason and a revisit condition and is not silently reintroduced, contract structure follows the design/13 rules, scenarios and the walkthrough cover the spec, and names follow the naming rule.
  why chain: wt-lint -> w-checkable -> w-why-survives -> w-design-first
- w-checkable
  text: Specs fail quietly when their statements cannot be checked: undefined terms, dangling references, claims with no source, prose that names fields the schema lacks. Every statement in the tree is addressable and every reference is checked by code.
- w-why-survives
  text: The what is derived from the why, and the how from the what. With the reasons intact, a lost design or a lost plan can be rebuilt; without them nothing can. Reasons, rejected options and their revisit conditions are recorded as first-class parts of the tree and are never generated.
  type 0 source: claude.ai chat 94999792 (Spec linter for citation verification) t24, 2026-10-17
  type 0 quote: "the how is derived from the what, and the what is derived from the why ... with the why, everything else can be rederived"
- w-design-first
  text: Building without a settled design turns every misunderstanding into rework. Each part's purpose, interface and failure behaviour is decided and checked before any code for it is written.
- wt-base
  text: Ship the base language as Hy macros and a runtime: every tree form is code; citations are functions, glosses symbols or macros, predicates runnable checks; effects (files, network, clock) reach a form only through injected names.
  why chain: wt-base -> w-one-source -> w-checkable -> w-agent-first
  type 0 source: this channel, 2026-12-23 09:41
  type 0 quote: "THE POINT IS HOMOICONICITY. THIS IS FUCKING CODE DEVELOPMENT."
- w-one-source
  text: When the design, the contracts and the build plan live in separate documents they drift apart, and nothing notices. One tree holds all three, so the plan is derived from the design and cannot disagree with it.
  type 0 source: cbtdag session Session handoff setup, 2026-09-08
  type 0 quote: "writing multiple versions of the data is stupid, it should be one conceptual object which can be traversed"
- w-agent-first
  text: Almost every file this system reads or writes is read by an agent, not a person. Formats are built for exact parsing and low token cost; human-facing documents are generated from them.
  type 0 source: type 0 saved memory (stated)
  type 0 quote: "Formats agents read/write optimized for token efficiency and AI ergonomics, not humans"
- wt-cite
  text: Check that every claim's quote appears verbatim at its url or local file, with cached verdicts and an explicit verdict for sites that refuse scripts. A citation is a function call: evaluating it runs its own check.
  why chain: wt-cite -> w-checkable
- cv-build-paths
  why: w-portable (no home paths); one creator per test data path keeps ownership single, and later tasks read it.
  rule: Paths are relative to the project folder that holds the suite root and the package. Test data lives under tests/data/tN/ (N the tier) and is created by the first task whose fixtures name it. No file contains an absolute or home path.
- cv-records
  why: w-one-source and wt-tree: one records dir that the root names keeps every run record reachable from the root (dc-redo-tree).
  rule: ROOT/.taskdagger in any contract means RECORDS, the directory the root's (records :dir ...) names, default .taskdagger (resolved from the root by records-dir). Records are id-keyed s-expression files written by the tool, never authored and never JSON.
- dc-aimpack
  chose: minimal-mime-pack
  why: pack-suite writes a multipart/mixed MIME text, one text/plain part per file with name, sha256, timestamp and author headers, readable by munpack.
- dc-cite-freshness
  chose: always-refetch
  why: cite-verify fetches every url each run when a fetcher is available; the cache only supplies the last known text and verdict when the fetch fails, reported as unreachable with that detail.
- dc-diag-multiset
  chose: diagnostics-as-multisets
  why: When a fixture's expected output is a list made only of Diagnostic forms, the runner compares it with the actual list as sorted multisets.
- dc-dogfood
  chose: dogfood-in-scope
  why: Dogfooding is in scope: taskdagger's own design is its regression suite. F-out-11 is now in scope and covered by i-t1, which loads, checks, packs and unpacks design/ through the root.
  type 0 source: claude.ai chat 94999792 (Spec linter for citation verification) t28, 2026-10-17
  type 0 quote: "I'm leaning towards dogfooding"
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
- dc-migrate-source
  chose: contracts-compiled-from-macro-calls
  why: m-contracts-to-source, 2026-12-24 (executor): contract source moves from design/contracts/*.tdg to design/modules/*.tdg as calls of the project macros in design/macros.tdg (fn-contract, tier, build-module, integration, doc-unit); the root reaches macros.tdg and modules/*.tdg and declares (expansion :dir "contracts"); design/contracts/ is deleted and regenerated by taskdagger expand, never edited. Re-expansion reproduces the recorded recipe v2 hash of every contract that existed before the move: 0 hashes changed by the move. Two hashes changed in this decision for another reason: c-lint-expansion and f-check-expansion gained the record-row rule (renegotiated frozen, broken, re-frozen, below). 16 build modules (and c-lint-expansion) list :covers after :for in their expanded text now, because build-module emits one field order; field order is not hash-bearing (recipe v2 hashes signature, invariants, side effects and fixtures). The freeze record is re-recorded over expanded output, which ends the bootstrap freeze (dc-redo-r5).
- dc-redo-core
  chose: executable-homoiconic-core
  why: Renegotiated 2026-12-23 on type 0's rulings (frozen, broken, re-frozen): 09:41 'THE POINT IS HOMOICONICITY', 09:43 'IT FUCKING CUT MACROS?!', 09:48 contracts 'COMPILE DIRECTLY TO FUCKING CONTRACTS', 09:52 human docs generated from the spec, 09:38 wash as a hot-swappable plugin and 'why wouldn't it be sexpr?'. (1) The tree is Hy code. The base language (vocab files plus c-base macros and runtime) is the only tool-side part; project forms are (macro NAME (PARAM ...) BODY) definitions in the tree, reached from the root. (2) Pipeline (c-expand): load by walking from the root, collect macros, macro-expand every reached form to base forms, and compile every contract with fixtures, fixture stub, work-order section and generated doc from the expansion into the expansion dir; nothing there is hand-written. (3) Identity: canonical serializer plus SHA-256 over expanded output only; the freeze hashes expanded output; c-lint-expansion (L601-L604) fails when output differs from re-expansion. (4) Never-eval reversed: hn-eval becomes hn-inert-specs, xn-exec-dags removed, dc-hy and dc-vocab-data rewritten; citations evaluate to verdicts, glosses to sentences, (check ...) predicates run. Hy reads and evaluates; the in-house reader stays as the dual check of canonical text and the user-selectable reader (dc-reader-choice), because type 0 asked for the choice and a token comparison, and a second reader catches grammar drift; it never decides evaluation. (5) Migration: taskdagger's own design/contracts/*.tdg stay the interim source until c-expand is built; unit m-contracts-to-source then moves them to design/modules/ as macro calls with design/macros.tdg, and design/contracts/ becomes generated, checked output. (6) Wash is a slot (c-wash): prompt, program, skill, preset or none, chosen by manifest wash.slot; presets v2-wash (type 0's v2 prompt with its own two-empty-passes rule, in preset code only) and none (c-wash-presets); the core holds no stop criterion; the washing machine stays shelved. (7) Generated docs only: README, walkthrough, scenarios, prose view, plan summary, status and summary docs come from gloss and template nodes; t44.3 'plain prose or generated or both' narrows to generated only. (8) JSON finished: multiedit edit input, --sexp CLI output, evidence files, cite cache and schema export are s-expressions; dag.json stays an import/export format through the bridge. (9) Out-of-scope recheck: F-out-12 (log sink), F-out-15, F-out-20, F-out-21, F-out-35 back in scope; verdicts in build/review/audit-revisions-and-sessions.md. Interpretations (base macro per base head, form-of constructors, expansion dir default, cycle detection with no depth number, slot syntax, preset option names) are the executor's.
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
- dc-reneg-build7
  chose: one-work-order-format
  why: Build conventions apply to the project contract, so every work order carries them, as v2's applies_to "*" did. Executor decision 2026-12-24: there is one work-order format, the product's own generator (c-workorder generate-work-order and work-orders), because taskdagger builds itself with its own output (dc-dogfood, type 0) and an interim tool's format must not outlive its job. Compared section by section with v2's work-order template (cbtdag references/work_order_template.md, type 0's design) and with tools/workorder.py's output, the generator lacked acceptance criteria with how to verify, the mode, the required modules' function signatures, the build conventions, the owned and shared paths, v2's testing, write-safety, wash and worker-protocol text, cross-chunk stubs, the warm-start suggestion and the docs tasks' source material; all are added, generated from the tree. The work-orders :outputs row loses :interim, so expand writes build/workorders and the expansion lint checks it.
- dc-reneg-r4
  chose: lint-fixture-kinds-shared-by-gate
  why: Renegotiated 2026-12-22 after independent review r4 (build/review/r4.md; frozen, broken, re-frozen; errata in build/errata.md). One fixture-kinds definition in c-lint-contract, reused by c-freeze-fields check-preconditions: :expected-error or a Diagnostic or :severity error|warning in :expected-output is an error fixture, other :expected-output is an output fixture, fixture-file is both, and a checker whose cases all report diagnostics (two or more, one an :expected-output) has both. L304 scans every string at any depth of a form's fields except :fixtures, skipping quoted mentions, so contracts that document the reserved word still pass their own lint (r4-1). L101-L103 subjects name the vocab field (:hierarchy, :ordering, :references; r4-4). L408 checks each contract's ordering on its own (r4-5). Every t2-lint check and lint raise TypeError on a non-Model (r4-3).
- dc-settings
  chose: dotted-settings-from-c-manifest
  why: Settings are read only through c-manifest get-setting(manifest, 'a.b'); keys: readiness, enforcement.mode (spec-only|validated|enforced, default validated), enforcement.chunk-gate (default contract), enforcement.start-on-observed (default false), quality.threshold (int 0..100, default 50, from v2's 0.5).
- dc-short-hash
  chose: sixteen-hex-everywhere
  why: Displayed and recorded short hashes are the first 16 hex of SHA-256; comparisons against a short hash compare that prefix.
- dc-tier-direction
  chose: inject-upward-dependencies
  why: A lower tier never imports a higher one. Converters, settings and clocks are passed in as parameters; the CLI wires them.
- dc-tiers
  chose: contains-children-are-tiers
  why: Every module contract in the project contract's :contains is a tier and a chunk; ordering only adds edges.
- r-wash-6
  text: A, stuff you actually found: real findings, things actually wrong. A made-up finding is worse than useless: it sends the next pass chasing a ghost. If you cannot name what breaks and where, it is not an A.
- r-wash-7
  text: B, stuff you looked at and ruled out: an actual decision, you looked and concluded no. Recording it means nobody chases it twice, and it shows the sweep really ran.
- r-work-order-template-12
  text: Write existing files atomically: write a temporary file, then rename it.
- r-work-order-template-16
  text: Worker wash: passing tests is not finished; sort into A, B, C; stay inside your own patch; a hunch about anything beyond it is a C.
- r-work-order-template-6
  text: Where a convention and a contract in the work order disagree, the contract governs, and the disagreement is a defect in one of them: report stuck rather than resolving it yourself, because a silent resolution hides the defect until integration.
- r-work-order-template-9
  text: Test scope: assert over your own artifacts only. Do not scan directories other tasks will write into: a test that asserts the exact contents of a shared directory fails the moment a later task adds a file. Where you own a repo-wide invariant (a layout contract), assert the invariant (superset, boundary), not a snapshot of current contents.
- t-work-order
  doc: The worker-facing wording of every work order (c-workorder), generated into the package so any project's orders use it (dc-fix6-b). Each ## section is a work-order section; each ### heading names one slot the generator fills; {name} marks a value the generator puts in.
- t0-composability
  text: Composability is structural, not cosmetic: single responsibility, independently testable, dependencies injected, state separate from computation, helpers extractable. The contract is the complexity budget.
  type 0 source: claude.ai chat aad05add (Python LSP integration) 2026-10-26, via the Taskdagger Revisions artifact
  type 0 quote: "rock solid clean code which is endlessly reusable"
- t0-no-comment-meaning
  text: In s-expression files, never store semantic content in ; comments: that shatters homoiconicity. All meaning lives in the tree as data. A comment may only be a bare section label.
  type 0 source: type 0 saved memory, code-style, [stated] line (memory paraphrase, not a chat turn)
  type 0 quote: "In s-expression files, never store semantic content in ';' comments: that shatters homoiconicity. All meaning lives in the tree as data."
- t0-unsure-c
  text: C, stuff you could not settle, and anything else worth recording. Unsure goes in C, never in B and never on the floor: C is the queue for a fresh agent, a stronger model or a human.
  type 0 source: session cbtdag skill packaging setup, 2026-08-02 05:25
  type 0 quote: "unsure should go in C not B"
- wt-archive
  text: Store fulfilled contracts by hash with their evidence and look them up with exact, convention-mismatch, partial and near-miss verdicts.
  why chain: wt-archive -> w-durable
- w-durable
  text: A contract outlives every implementation written for it. Fulfilled contracts are the durable unit of value: they can be cached, replayed and reused across projects, while implementations are disposable proofs that the contract can be met.
  type 0 source: claude.ai chat aad05add (Python LSP integration), 2026-10-26 t42, Taskdagger Revisions artifact section 1
  type 0 quote: "rock solid clean code which is endlessly reusable and easily debuggable would more than offset the contract size"
- wt-bridge
  text: Map legacy dag.json and contracts losslessly to and from the tree, normalising field aliases and the orchestrator contract shape, and migrate tdag DAGs.
  why chain: wt-bridge -> w-portable -> w-durable
- w-portable
  text: Work must be movable and reusable anywhere: no hard-coded home paths, every unit self-contained, every dependency declared.
  type 0 source: type 0 saved memory (stated)
  type 0 quote: "Portability always: no hardcoded home paths, self-contained units"
- wt-cli
  text: Expose every capability as a command with --sexp output (one canonical s-expression), one dispatcher, and modules that stay importable.
  why chain: wt-cli -> w-agent-first
- wt-contracts
  text: Move contracts through observed, provisional, frozen and broken by legal transitions only; refuse to freeze a contract that fails the freeze gate, and explain each failure; promote observed contracts by fixtures or recorded ratification.
  why chain: wt-contracts -> w-parallel -> w-proof -> w-durable
- w-parallel
  text: Work that depends on other work should still start as soon as the interface between them is agreed. Freezing the contract, not finishing the upstream code, is what makes a task ready, so chains of dependent work become pools of parallel work.
- w-proof
  text: A part is done when evidence shows it does what its contract says, not when its author says so. Every part is proven against its fixtures in isolation, and composition is proven again at each chunk and tier boundary.
- wt-docs
  text: Generate every human-facing document (README, walkthrough, scenarios, prose view, plan summary, status and summary docs) and diagram view by expanding gloss and template nodes of the tree; readable prose comes from nowhere else; detect stale or hand-edited output byte for byte.
  why chain: wt-docs -> w-agent-first -> w-one-source
- wt-expand
  text: Load the tree by walking from the root, macro-expand it, and produce every contract with its fixtures, every fixture stub, every work-order section and every generated doc from the expansion; hash the canonical expanded output for identity and the freeze; fail lint when any expansion output was edited by hand.
  why chain: wt-expand -> w-one-source -> w-why-survives -> w-checkable
  type 0 source: this channel, 2026-12-23 09:48
  type 0 quote: "LOCKED TO THE SPEC ITSELF AND COMPILE DIRECTLY TO FUCKING CONTRACTS"
- wt-hash
  text: Give every contract a reproducible identity: recipe v2 over the canonical s-expression serialization of the hash-bearing subset, the same for a legacy JSON contract through the bridge, and a signature-only hash for near misses; record the hash at freeze.
  why chain: wt-hash -> w-durable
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
- wt-ready
  text: Compute which tasks may start under parallel, sequential or hybrid readiness and the contract, stub or verified chunk gate.
  why chain: wt-ready -> w-parallel
- wt-skill
  text: Tell the agent how to run each phase: concise, modular reference files, procedure only where tools cannot enforce it.
  why chain: wt-skill -> w-design-first -> w-isolation -> w-surface
- w-isolation
  text: A worker that sees only its own contract, the contracts it depends on and its fixtures cannot couple its code to things it cannot see. Isolation enforces composability without a style guide.
  type 0 source: claude.ai chat aad05add (Python LSP integration), 2026-10-26 t40, Taskdagger Revisions artifact section 2
  type 0 quote: "give the task of writing each function to a separate, isolated subagent"
- w-surface
  text: Items that were noticed once and never written down are the ones that break a build late. At each gate the working context is swept for anything not yet surfaced, and the sweep stops when it runs dry.
  type 0 source: type 0 saved memory (stated)
  type 0 quote: "Context wash stops when it runs dry"
- wt-state
  text: Track task and chunk status through legal transitions only, with roll-up, contract break cascades, retries, evidence-backed verification, locked persistence and a consistency check.
  why chain: wt-state -> w-proof -> w-parallel
- wt-stubs
  text: Generate stubs from a frozen contract's signature and fixtures so consumers can build before the provider exists.
  why chain: wt-stubs -> w-parallel
- wt-tree
  text: Hold a suite as one tree reached from one root form: load it by walking from the root, report any file the root does not reach, pack the whole tree into one literal s-expression file and unpack it back, render every human-facing view from it, and keep run records as id-keyed s-expressions the root points to.
  why chain: wt-tree -> w-one-source -> w-why-survives -> w-agent-first
  type 0 source: cbtdag session Session handoff setup, 2026-09-08
  type 0 quote: "writing multiple versions of the data is stupid, it should be one conceptual object which can be traversed"
- wt-vocab
  text: Define the base language: every base form, its positional arguments and its typed fields, shipped with the tool, with a base macro per form; check any node against a type. Project forms are macro definitions in the tree.
  why chain: wt-vocab -> w-checkable -> w-one-source
- wt-workorder
  text: Generate one self-contained work order per task holding only its contract, the contracts it depends on, fixtures, conventions, relevant how-nots, composability requirements, its test path and cited spec nodes.
  why chain: wt-workorder -> w-isolation -> w-learn
- w-learn
  text: A fix without a safeguard against its next occurrence is half a fix. Each failure is recorded and, where it can be, compiled into a check that runs before the next gate.
- wk-01
  text: The example project is a two-module greeter: one module formats a name, the other prints a greeting. The agent reads the skill doc (t-skill), sees it is in phase 0, and runs 'taskdagger scaffold brief.tdg greeter/'. The command refuses a non-empty directory and writes suite.tdg, mission.tdg with the brief and one draft why per success criterion, and spec.tdg with phases.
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
- wk-07
  text: 'taskdagger work-order f-print-greeting' emits a self-contained brief: its contract, the f-format-name contract it depends on, both fixtures, the how-not on concatenation, the composability requirements and the test path tests/test_print.py. The self-containment check finds no skill paths.
- wk-08
  text: Fixture runs are recorded as evidence. verify-chunk on c-format succeeds only after the chunk verification evidence S006 requires exists; archive-save stores f-format-name by hash with its evidence, and a later project's lookup returns hit.
- wk-09
  text: render-docs writes Markdown for mission, spec, contracts and glossary with each gloss rendered as one controlled-English sentence; check-docs is clean; cite-verify confirms the one claim's quote in its local file; schema-export writes the JSON Schema.
- wk-11
  text: A colleague's v2 dag.json for a third module is loaded with --dag; aliases are normalised, and tree-to-json gives back byte-identical canonical JSON.
- wk-12
  text: Every step above was one 'taskdagger' command with --sexp output. Finally 'taskdagger package --check' builds the skill bundle, refusing reserved terms and home paths, and multiedit applied the last batch of doc edits in one call with a dry-run diff first.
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
- sc-claim-rot
  text: A cited page changes its wording after the spec was written. cite-verify refetches the page on every run (dc-cite-freshness) and reports a mismatch on the refreshed fetch instead of trusting the cached ok, and a site that answers a script with a bot page is reported as blocked, not as a mismatch.
- sc-docs-drift
  text: Someone edits a generated Markdown document by hand. check-docs reports the file as stale byte for byte; regenerating restores it, and the edit is made in the tree instead.
- sc-stray-file
  text: A contributor drops notes.tdg into design/ without adding it to the root. The loader walks from design/suite.tdg, never sees notes.tdg as a member, and reports M010 naming it; nothing in it joins the tree silently. The contributor adds it to :contains or moves it out. Later the whole suite is packed into one file for review, unpacked into a scratch folder, and repacked to the same bytes; render-views --check confirms FEATURES.md and the errata still match the tree.
- sc-spec-compiles
  text: A project defines a macro for its repeated checker contracts in its tree and writes each checker as one short call. Expansion compiles every call into a full contract with fixtures, and the work orders and docs come out of the same expansion. A builder edits a generated contract by hand to make a test pass; lint re-expands the tree, finds the bytes differ and fails, so the fix has to go into the tree, where the contract is locked to the spec.
- t-skill
  doc: Skill doc skill/SKILL.md, generated (dc-redo-rules).

## Completion Protocol
Report exactly one of:
- DONE: a summary of what you built, the tests you ran and their result.
- STUCK: every blocker you found, not just the first, each with what you tried.
If the Semantic Conventions name a report file, write the report there.

