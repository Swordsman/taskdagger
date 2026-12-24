# Work Order: c-views

Generated: suite 63a295f467619c3b

## Contract Hash
Full: 9ff074518f26ab446237d90abe0db68b0dc03fd437bc6aed408e460fde3e3aed
Short: 9ff074518f26ab44
Archive: not consulted; build from scratch.

## Task
- ID: `c-views`
- Kind: build
- Description: Graph views of the model or plan in Mermaid, DOT and ASCII, sharing node ids across views.
- Artifacts: src/taskdagger/views.hy, tests/adapters/views.hy
- Yours to create or modify: src/taskdagger/views.hy, tests/adapters/views.hy, tests/t4/test_views.py
- Chunk: `c-t4-docs`

## Acceptance Criteria
Run every command from the project folder, the folder that holds design/.
1. Every fixture passes: `taskdagger --suite design contract-validate ID` reports every fixture ok for each of f-graph-of, f-mermaid, f-dot, f-ascii.
2. The tests at tests/t4/test_views.py pass, run with the test command the Semantic Conventions give; they include every fixture above plus tests of your own.
3. You do not edit design/: `taskdagger --suite design expand --check` and `taskdagger --suite design lint` still report no errors.
4. Your code uses only the contracts listed under Dependency Contracts and Referenced Contracts, the standard library and what the Semantic Conventions allow.
5. You create or modify only the paths listed as yours under Task.

## Mode
validated: every fixture of the contracts above must pass before you report done.

## Contract
Frozen. Implement exactly these; they are the whole specification.

```lisp
(contract c-views
  :level module
  :maturity frozen
  :for (wt-docs)
  :covers ("F-gloss-07")
  :interface (interface
               :description "Graph views of the model or plan in Mermaid, DOT and ASCII, sharing node ids across views."
               :signature (-> (bundle :source ModelOrPlan :view Sym) (bundle :text Str))
               :invariants ("Nodes = every form of the view's heads (contract for contract-hierarchy; why, what, how, contract for why-chain; Plan tasks for build-dag), with or without edges." "Views: contract-hierarchy (edge parent -> child from :hierarchy contains), build-dag (nodes are the keys of Plan.tasks; edge src -> dst for each Edge of Plan.edges, dst depending on src; tasks grouped in one subgraph per Task.chunk; Plan as c-plan defines it), why-chain (edge node -> each id in its :for, over why, what, how and contract forms)."
                             "graph-of(source, view) -> Graph(nodes: tuple[str] sorted, edges: tuple[(str,str)] sorted, groups: tuple[(str, tuple[str])] sorted); the three renderers only format a Graph."
                             "Node id = the form id with every character outside [A-Za-z0-9_] replaced by _; the label is the original id; the same form gets the same node id in every view."
                             "Two ids mapping to one node id: graph-of raises ViewError VW001 (subject = node id)."
                             "build-dag uses the Plan given; adapters pass derive-plan(...)[0]."
                             "Unknown view or wrong source type for the view raises ValueError."
                             "mermaid: 'graph TD', then '  NODE[\"LABEL\"]' per node, '  subgraph G' ... '  end' per group, '  A --> B' per edge; dot: 'digraph VIEW {' with VIEW's - as _, '  NODE [label=\"LABEL\"];', '  subgraph cluster_G { ... }', '  A -> B;', '}'; ascii: depth-first indented tree, two spaces per level, roots sorted, a node seen again printed as 'LABEL (see above)'. Every output ends with one newline.")
               :side-effects (none))
  :hierarchy (contains f-graph-of f-mermaid f-dot f-ascii)
  :task (task
          :kind build
          :test-path "tests/t4/test_views.py"
          :artifacts ("src/taskdagger/views.hy" "tests/adapters/views.hy")))
(contract f-graph-of
  :level function
  :maturity frozen
  :for (wt-docs)
  :interface (interface
               :signature "graph-of(source: Model|Plan, view: str) -> Graph"
               :side-effects (none)
               :entry "tests.adapters.views:graph-of-text"
               :description "adapter loads :text with load-texts (derive-plan(...)[0] when view is build-dag) and returns the Graph")
  :fixtures ((fixture "why chain" :input (:text "(why w :term a :text \"x\") (what t :term b :for (w) :text \"y\")" :view "why-chain") :expected-output (Graph :nodes ("t" "w") :edges (("t" "w")) :groups ())) (fixture "unknown view"
                                                                                                                                                                                                                  :input (:text "(why w :term a :text \"x\")"
                                                                                                                                                                                                                           :view "pie")
                                                                                                                                                                                                                  :expected-error ValueError)))
(contract f-mermaid
  :level function
  :maturity frozen
  :for (wt-docs)
  :interface (interface
               :signature "mermaid(source: Model|Plan, view: str) -> str"
               :side-effects (none)
               :entry "tests.adapters.views:view-of-text"
               :description "adapter loads :text and calls the renderer named by :fmt (default mermaid)")
  :fixtures ((fixture "hierarchy" :input (:text "(contract c-a :level module :maturity provisional :hierarchy (contains f-b)) (contract f-b :level function :maturity provisional)" :view "contract-hierarchy") :expected-output "graph TD\n  c_a[\"c-a\"]\n  f_b[\"f-b\"]\n  c_a --> f_b\n") (fixture "id collision"
                                                                                                                                                                                                                                                                                                :input (:text "(why a-b :term x :text \"x\") (why a_b :term y :text \"y\")"
                                                                                                                                                                                                                                                                                                         :view "why-chain")
                                                                                                                                                                                                                                                                                                :expected-error (ViewError "VW001"))))
(contract f-dot
  :level function
  :maturity frozen
  :for (wt-docs)
  :interface (interface
               :signature "dot(source: Model|Plan, view: str) -> str"
               :side-effects (none)
               :entry "tests.adapters.views:view-of-text")
  :fixtures ((fixture "hierarchy" :input (:fmt "dot" :text "(contract c-a :level module :maturity provisional :hierarchy (contains f-b)) (contract f-b :level function :maturity provisional)" :view "contract-hierarchy") :expected-output "digraph contract_hierarchy {\n  c_a [label=\"c-a\"];\n  f_b [label=\"f-b\"];\n  c_a -> f_b;\n}\n") (fixture "plan view on a model"
                                                                                                                                                                                                                                                                                                                                                  :input (:fmt "dot"
                                                                                                                                                                                                                                                                                                                                                           :text "(why w :term a :text \"x\")"
                                                                                                                                                                                                                                                                                                                                                           :view "build-dag"
                                                                                                                                                                                                                                                                                                                                                           :no-plan true)
                                                                                                                                                                                                                                                                                                                                                  :expected-error ValueError
                                                                                                                                                                                                                                                                                                                                                  :notes "adapter passes the Model itself, not a Plan")))
(contract f-ascii
  :level function
  :maturity frozen
  :for (wt-docs)
  :interface (interface
               :signature "ascii(source: Model|Plan, view: str) -> str"
               :side-effects (none)
               :entry "tests.adapters.views:view-of-text")
  :fixtures ((fixture "hierarchy" :input (:fmt "ascii" :text "(contract c-a :level module :maturity provisional :hierarchy (contains f-b)) (contract f-b :level function :maturity provisional)" :view "contract-hierarchy") :expected-output "c-a\n  f-b\n") (fixture "unknown view"
                                                                                                                                                                                                                                                                :input (:fmt "ascii"
                                                                                                                                                                                                                                                                         :text "(why w :term a :text \"x\")"
                                                                                                                                                                                                                                                                         :view "pie")
                                                                                                                                                                                                                                                                :expected-error ValueError)))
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

### f-check-value

- Owner: `c-vocab`, artifacts src/taskdagger/vocab.hy
- Signature: check-value(vocab: Vocab, type: Type, node: Node, path: str) -> list[Diagnostic]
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

### f-contract-digest

- Owner: `c-expand`, artifacts src/taskdagger/expand.hy, tests/adapters/expand.hy
- Signature: contract-digest(expansion: Expansion, id: str, hasher: Callable[[Node], str]) -> str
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

### f-new-state

- Owner: `c-state`, artifacts src/taskdagger/state.hy, tests/adapters/state.hy
- Signature: new-state(plan: Plan, model: Model, manifest: dict|None = None, now: str = utc-now(), ready-fn = ready-tasks (called as ready-fn(plan, state))) -> dict
- Invariant: []

### f-newly-ready

- Owner: `c-state`, artifacts src/taskdagger/state.hy, tests/adapters/state.hy
- Signature: newly-ready(before: dict, after: dict) -> list[str], sorted ids ready in after and not ready in before (BG-003)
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

### f-task-settings

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: task-settings(manifest: dict, task-id: str, cli: dict|None = None) -> dict, after matching task-overrides in order and then cli. Keys: readiness <- readiness, retry-max <- retry.max, wash <- wash.worker, drone <- false unless overridden, drone-provider <- drone.default-provider, drone-max-rounds <- that provider's max-rounds or nil, mode <- enforcement.per-contract[id] else enforcement.mode; task-overrides :settings use these same flat keys.
- Invariant: []

### f-topo-order

- Owner: `c-graph`, artifacts src/taskdagger/graph.hy
- Signature: topo-order(nodes, edges) -> dict(order: list[str], cycle: list[str]|None)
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


## Fixtures
Every fixture must pass.

Contract `f-graph-of`:
```lisp
(fixture "why chain" :input (:text "(why w :term a :text \"x\") (what t :term b :for (w) :text \"y\")" :view "why-chain") :expected-output (Graph :nodes ("t" "w") :edges (("t" "w")) :groups ()))
(fixture "unknown view" :input (:text "(why w :term a :text \"x\")" :view "pie") :expected-error ValueError)
```

Contract `f-mermaid`:
```lisp
(fixture "hierarchy" :input (:text "(contract c-a :level module :maturity provisional :hierarchy (contains f-b)) (contract f-b :level function :maturity provisional)" :view "contract-hierarchy") :expected-output "graph TD\n  c_a[\"c-a\"]\n  f_b[\"f-b\"]\n  c_a --> f_b\n")
(fixture "id collision" :input (:text "(why a-b :term x :text \"x\") (why a_b :term y :text \"y\")" :view "why-chain") :expected-error (ViewError "VW001"))
```

Contract `f-dot`:
```lisp
(fixture "hierarchy" :input (:fmt "dot" :text "(contract c-a :level module :maturity provisional :hierarchy (contains f-b)) (contract f-b :level function :maturity provisional)" :view "contract-hierarchy") :expected-output "digraph contract_hierarchy {\n  c_a [label=\"c-a\"];\n  f_b [label=\"f-b\"];\n  c_a -> f_b;\n}\n")
(fixture "plan view on a model" :input (:fmt "dot" :text "(why w :term a :text \"x\")" :view "build-dag" :no-plan true) :expected-error ValueError :notes "adapter passes the Model itself, not a Plan")
```

Contract `f-ascii`:
```lisp
(fixture "hierarchy" :input (:fmt "ascii" :text "(contract c-a :level module :maturity provisional :hierarchy (contains f-b)) (contract f-b :level function :maturity provisional)" :view "contract-hierarchy") :expected-output "c-a\n  f-b\n")
(fixture "unknown view" :input (:fmt "ascii" :text "(why w :term a :text \"x\")" :view "pie") :expected-error ValueError)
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
- `hn-agent-explains`: An agent explaining the spec to the user inserts a dice roll that will misrepresent the project somewhere; human-facing prose comes only from gloss and template nodes in the tree.
- `hn-edit-generated`: Hand edits to generated prose drift from the tree; the generator output is overwritten and checked byte for byte.

## Composability Requirements
- Composability is structural, not cosmetic: single responsibility, independently testable, dependencies injected, state separate from computation, helpers extractable. The contract is the complexity budget.

## Testing Requirements
Test path: tests/t4/test_views.py
- Tests are part of this task, not a follow-up: the task is not done until they pass. They cover only this task's own artifacts (src/taskdagger/views.hy, tests/adapters/views.hy).
- Test scope: assert over your own artifacts only. Do not scan directories other tasks will write into: a test that asserts the exact contents of a shared directory fails the moment a later task adds a file. Where you own a repo-wide invariant (a layout contract), assert the invariant (superset, boundary), not a snapshot of current contents.
- The contract fixtures are the floor of your test suite, not the ceiling: beyond them, write unit tests for internal correctness, meaning state transitions, side effects, sub-component interactions and semantic alignment with the conventions.
- Prefer tests that set up a realistic condition with exactly one provably correct outcome, so any deviation, from any failure mode anticipated or not, registers as a failure: one correct alignment state, infinitely many detectable wrongs. Avoid tests that only check whether one specific thing went wrong one specific way.

## Write Safety
- Write existing files atomically: write a temporary file, then rename it.
- If write, swap and cleanup fit in one tool call, write atomically everywhere. If the swap needs a separate call, use atomic writes strategically: every tool call re-sends your whole context, so a separate swap roughly doubles the write's token cost; weigh your token, quota and context situation first.
- For a very large write that quota or tokens could cut off midway, split it into several smaller appends or parts, so an interruption loses one part, not the whole operation.

## Chunk Context
- Chunk: `c-t4-docs`
- Members: `c-cite`, `c-derive`, `c-gloss`, `c-render`, `c-schema-export`, `c-views`
- Boundary contracts: none
- Cross-chunk stubs consumed: none
- Verification task: `i-t4-docs`

## Files
This order is generated from the tree alone, so it lists no file: read each artifact before you change it.

## Spec Citations
- wt-docs
  text: Generate every human-facing document (README, walkthrough, scenarios, prose view, plan summary, status and summary docs) and diagram view by expanding gloss and template nodes of the tree; readable prose comes from nowhere else; detect stale or hand-edited output byte for byte.
  why chain: wt-docs -> w-agent-first -> w-one-source
- w-agent-first
  text: Almost every file this system reads or writes is read by an agent, not a person. Formats are built for exact parsing and low token cost; human-facing documents are generated from them.
  type 0 source: type 0 saved memory (stated)
  type 0 quote: "Formats agents read/write optimized for token efficiency and AI ergonomics, not humans"
- w-one-source
  text: When the design, the contracts and the build plan live in separate documents they drift apart, and nothing notices. One tree holds all three, so the plan is derived from the design and cannot disagree with it.
  type 0 source: cbtdag session Session handoff setup, 2026-09-08
  type 0 quote: "writing multiple versions of the data is stupid, it should be one conceptual object which can be traversed"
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
- dc-loader-forms
  chose: inject-forms
  why: c-loader exposes load-forms(dict name -> list of nodes); load-suite and load-texts call it. The CLI's legacy path calls bridge load-json-forms, then load-forms.
- dc-reneg-build1
  chose: contracts-follow-build-round-1
  why: Renegotiated 2026-12-23 after build round 1 of the redo (frozen, broken, re-frozen). Each choice follows the user's rulings: project forms are macros in the tree and must load, expand and lint (09:41, 09:48); the tree root reaches views at the package root (dc-redo-tree); tier direction holds by injection (dc-tier-direction).
- dc-reneg-build6
  chose: consumers-read-the-expansion
  why: Renegotiated 2026-12-24 for the last gap between the design and type 0's ruling that the spec compiles directly into contracts, locked to the spec (2026-12-23 09:48): only the freeze read the expanded model, so after the move to macro source the CLI would see no contracts (build/reports m-contracts-to-source.md, i-t5-surface.md; frozen, broken, re-frozen). c-expand gains expanded (moved from c-freeze-assembly) and load-expanded; every reader of contracts or of the tree for derived output loads through load-expanded.
- dc-settings
  chose: dotted-settings-from-c-manifest
  why: Settings are read only through c-manifest get-setting(manifest, 'a.b'); keys: readiness, enforcement.mode (spec-only|validated|enforced, default validated), enforcement.chunk-gate (default contract), enforcement.start-on-observed (default false), quality.threshold (int 0..100, default 50, from v2's 0.5).
- dc-tier-direction
  chose: inject-upward-dependencies
  why: A lower tier never imports a higher one. Converters, settings and clocks are passed in as parameters; the CLI wires them.
- dc-tiers
  chose: contains-children-are-tiers
  why: Every module contract in the project contract's :contains is a tier and a chunk; ordering only adds edges.
- wt-archive
  text: Store fulfilled contracts by hash with their evidence and look them up with exact, convention-mismatch, partial and near-miss verdicts.
  why chain: wt-archive -> w-durable
- w-durable
  text: A contract outlives every implementation written for it. Fulfilled contracts are the durable unit of value: they can be cached, replayed and reused across projects, while implementations are disposable proofs that the contract can be met.
  type 0 source: claude.ai chat aad05add (Python LSP integration), 2026-10-26 t42, Taskdagger Revisions artifact section 1
  type 0 quote: "rock solid clean code which is endlessly reusable and easily debuggable would more than offset the contract size"
- wt-expand
  text: Load the tree by walking from the root, macro-expand it, and produce every contract with its fixtures, every fixture stub, every work-order section and every generated doc from the expansion; hash the canonical expanded output for identity and the freeze; fail lint when any expansion output was edited by hand.
  why chain: wt-expand -> w-one-source -> w-why-survives -> w-checkable
  type 0 source: this channel, 2026-12-23 09:48
  type 0 quote: "LOCKED TO THE SPEC ITSELF AND COMPILE DIRECTLY TO FUCKING CONTRACTS"
- w-why-survives
  text: The what is derived from the why, and the how from the what. With the reasons intact, a lost design or a lost plan can be rebuilt; without them nothing can. Reasons, rejected options and their revisit conditions are recorded as first-class parts of the tree and are never generated.
  type 0 source: claude.ai chat 94999792 (Spec linter for citation verification) t24, 2026-10-17
  type 0 quote: "the how is derived from the what, and the what is derived from the why ... with the why, everything else can be rederived"
- w-checkable
  text: Specs fail quietly when their statements cannot be checked: undefined terms, dangling references, claims with no source, prose that names fields the schema lacks. Every statement in the tree is addressable and every reference is checked by code.
- wt-manifest
  text: Load and validate manifests with defaults, profiles and an override order; expose enforcement mode, limits, human gates and providers.
  why chain: wt-manifest -> w-portable -> w-proof
- w-portable
  text: Work must be movable and reusable anywhere: no hard-coded home paths, every unit self-contained, every dependency declared.
  type 0 source: type 0 saved memory (stated)
  type 0 quote: "Portability always: no hardcoded home paths, self-contained units"
- w-proof
  text: A part is done when evidence shows it does what its contract says, not when its author says so. Every part is proven against its fixtures in isolation, and composition is proven again at each chunk and tier boundary.
- wt-model
  text: Load a suite into one typed tree with a single id namespace, collecting every error with its file, line and column instead of stopping at the first.
  why chain: wt-model -> w-checkable -> w-one-source
- wt-plan
  text: Derive tasks, dependency edges, chunks and tiers from the project contract's ordering and bindings, and validate the plan: no cycles, every task has a test path and unique artifacts, every tier has an integration task, chunk invariants hold, phases never depend on later phases.
  why chain: wt-plan -> w-one-source -> w-parallel
- w-parallel
  text: Work that depends on other work should still start as soon as the interface between them is agreed. Freezing the contract, not finishing the upstream code, is what makes a task ready, so chains of dependent work become pools of parallel work.
- wt-read
  text: Read .tdg files into position-tagged nodes under one grammar both an in-house reader and Hy's reader accept, and write any node back in canonical form whose SHA-256 is its identity. Reading never decides whether a form may be evaluated: every form is code that Hy can evaluate and macro-expand.
  why chain: wt-read -> w-one-source -> w-agent-first -> w-checkable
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
- wk-05
  text: plan.tdg holds the project contract with (sequence c-format c-print). derive-plan gives two tiers with integration tasks i-format and i-print; check-plan is clean; the manifest sets enforcement.mode validated and quality.threshold 50, and get-setting reads them.
- wk-06
  text: new-state copies the settings into state.policy. Because f-format-name is frozen, ready-tasks returns both f-format-name and f-print-greeting at once: contract-gated parallelism. Each start is a legal transition; completing f-print-greeting needs its report-done first.
- wk-08
  text: Fixture runs are recorded as evidence. verify-chunk on c-format succeeds only after the chunk verification evidence S006 requires exists; archive-save stores f-format-name by hash with its evidence, and a later project's lookup returns hit.
- wk-09
  text: render-docs writes Markdown for mission, spec, contracts and glossary with each gloss rendered as one controlled-English sentence; check-docs is clean; cite-verify confirms the one claim's quote in its local file; schema-export writes the JSON Schema.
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
- sc-docs-drift
  text: Someone edits a generated Markdown document by hand. check-docs reports the file as stale byte for byte; regenerating restores it, and the edit is made in the tree instead.
- sc-stray-file
  text: A contributor drops notes.tdg into design/ without adding it to the root. The loader walks from design/suite.tdg, never sees notes.tdg as a member, and reports M010 naming it; nothing in it joins the tree silently. The contributor adds it to :contains or moves it out. Later the whole suite is packed into one file for review, unpacked into a scratch folder, and repacked to the same bytes; render-views --check confirms FEATURES.md and the errata still match the tree.
- sc-spec-compiles
  text: A project defines a macro for its repeated checker contracts in its tree and writes each checker as one short call. Expansion compiles every call into a full contract with fixtures, and the work orders and docs come out of the same expansion. A builder edits a generated contract by hand to make a test pass; lint re-expands the tree, finds the bytes differ and fails, so the fix has to go into the tree, where the contract is locked to the spec.

## Completion Protocol
Report exactly one of:
- DONE: a summary of what you built, the tests you ran and their result.
- STUCK: every blocker you found, not just the first, each with what you tried.
If the Semantic Conventions name a report file, write the report there.

