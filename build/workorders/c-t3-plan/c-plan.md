# Work Order: c-plan

Generated: suite 63a295f467619c3b

## Contract Hash
Full: 0cdbec9d1c3f6e14249f5f6fda7c9d308a44f553d2e9041b11b43d5933aa2208
Short: 0cdbec9d1c3f6e14
Archive: not consulted; build from scratch.

## Task
- ID: `c-plan`
- Kind: build
- Description: Derives the build plan from the project contract. The spec is the plan: no separate dag file.
- Artifacts: src/taskdagger/plan.hy, tests/adapters/plan.hy
- Yours to create or modify: src/taskdagger/plan.hy, tests/adapters/plan.hy, tests/t3/test_plan.py, tests/data/t3/plan-basic, tests/data/t3/plan-build-module, tests/data/t3/plan-gate, tests/data/t3/plan-orphan, tests/data/t3/plan-none, tests/data/t3/plan-cycle
- Shared, read only (an earlier task creates them; if one is absent when you need it, report STUCK): tests/data/t1/macro-contracts
- Chunk: `c-t3-plan`

## Acceptance Criteria
Run every command from the project folder, the folder that holds design/.
1. Every fixture passes: `taskdagger --suite design contract-validate ID` reports every fixture ok for each of f-derive-plan, f-plan-critical-path, f-plan-to-data.
2. The tests at tests/t3/test_plan.py pass, run with the test command the Semantic Conventions give; they include every fixture above plus tests of your own.
3. You do not edit design/: `taskdagger --suite design expand --check` and `taskdagger --suite design lint` still report no errors.
4. Your code uses only the contracts listed under Dependency Contracts and Referenced Contracts, the standard library and what the Semantic Conventions allow.
5. You create or modify only the paths listed as yours under Task.

## Mode
validated: every fixture of the contracts above must pass before you report done.

## Contract
Frozen. Implement exactly these; they are the whole specification.

```lisp
(contract c-plan
  :level module
  :maturity frozen
  :type schema
  :for (wt-plan)
  :covers ("F-dag-01" "F-dag-02" "F-dag-03" "F-dag-10" "F-dag-14" "F-dag-19" "F-dag-23" "F-dag-25")
  :interface (interface
               :description "Derives the build plan from the project contract. The spec is the plan: no separate dag file."
               :signature "Plan(project: str, tasks: dict id->Task, edges: tuple[Edge], chunks: dict id->Chunk, tiers: tuple[str], gates: tuple[GateRecord], deferred: tuple[str]) frozen; Edge(src: str, dst: str, kind: 'order'|'bind'|'contract') frozen, dst depends on src; Task(id, kind, test-path, artifacts: tuple[str], deps: tuple[str], requires: tuple[str], chunk: str|None, pool: str|None, tier: str|None, readiness: 'parallel'|'sequential'|'hybrid'|None, phase: str|None, effort: int|None, shared-resources: tuple[str], human-gate: bool, drone: bool, wash: bool) frozen; Chunk(id, members: tuple[str], children: tuple[str], boundary-contracts: tuple[str], internal-contracts: tuple[str], parent: str|None, pool: str|None, verification-task: str|None, quality-metric: int) frozen; GateRecord(at: str, condition: str, branch: bool) frozen"
               :invariants ("The chunk listing views (plan, chunks) show members plus the verification-task, labelled, so every task of the chunk appears." "The project contract is the one contract with :level project, or the one named by project-id; its :ordering steps are its sub-contracts."
                             "Tiers (dc-tiers): every module contract in the project contract's :hierarchy contains is a tier and a chunk; Plan.tiers lists them in contains order; ordering only adds edges. A module contract nested deeper is a chunk whose parent is the enclosing chunk (sub-chunk), unless it has its own :task: then it is one build unit (a task whose function contracts are its internals) and no chunk, so plan never makes a chunk that holds no task (v2 chunks.md: a chunk's members are tasks, each task in exactly one chunk)."
                             "A contract with a :task is a task; Task.id is the contract id, other fields copy the task form, absent bools are false, absent lists are ()."
                             "A task form whose :test-path is the empty string (legacy tasks via the bridge) gives Task.test-path None; dependencies encoded as project binds (from DEP :port done) give bind edges like any other bind."
                             "Task.chunk is the innermost enclosing chunk; Task.tier the enclosing tier; Task.phase the contract's :phase id; Task.pool the task form's :pool, else None."
                             "Task.requires is the sorted unique ids of the contracts bound into the task: the contract ids of its dep tasks plus every non-task contract it binds to; c-readiness reads maturity of exactly these."
                             "Chunk.children is the sorted ids of its direct sub-chunks; Chunk.pool is the common pool of its member tasks, else None."
                             "A module's leaves are the tasks reachable through its :hierarchy; a step's leaves are its own task or its module's leaves."
                             "(sequence|seq A B ...) adds an order edge from every leaf of each step to every leaf of the next step; (par ...) adds none; nested orderings inside a module apply within that module."
                             "A chunk's verification-task is the member task of kind integration or verification named in its hierarchy; it is removed from members (chunk invariant)."
                             "(gate COND body...) is evaluated once at derivation: (maturity ID STATE) is true when ID's :maturity equals STATE; (manifest KEY+) is true when get-setting(manifest, the dotted key path) is true; all/any combine. Each evaluation is a GateRecord; a false gate places its body leaves in deferred, never drops them, with P107 info."
                             "Each (bind (from A :port p) (to B :port q)) in any contract's :references adds a bind edge from the task of A to the task of B; a dependency on a contract without a task that is :maturity observed (brownfield external provider) adds no edge and no diagnostic."
                             "deps of a task are the sorted unique srcs of its incoming edges plus any unknown id a bind into it names (kept with P103 so check-plan reports it as P202 dangling)."
                             "Chunk scope: for chunk C count each bind whose source task is a member of C: internal when its destination is a member of C, boundary otherwise; the bound contract is the source task's contract. quality-metric = internal*100//(internal+boundary), 100 when both are 0. Chunk.boundary-contracts / internal-contracts are the sorted source contract ids so counted."
                             "critical-path uses c-graph critical-path with weight = effort, defaulting to 1 when effort is absent; ties prefer the lexicographically smaller predecessor (c-graph rule); it never fails for missing metadata."
                             "plan-to-data returns canonical data (to-data) only; the command line emits it as one canonical s-expression (no JSON); no bridge call."
                             "P101/P102 return an empty Plan (project nil, empty collections) with the diagnostic."
                             "Never drops a node: every contract with a task appears in tasks or deferred; one that no ordering reaches is still a task, gets no order edges and a P104 warning."
                             "derive-plan reads the Model it is given; callers pass the expanded model (c-expand load-expanded, dc-reneg-build6), so a contract written as a project macro call is a task like any other."
                             "Diagnostic codes: P101 no project contract, P102 several project contracts and no project-id, P103 ordering or bind names an unknown id, P104 task not reached by any ordering, P105 malformed gate condition, P106 bind endpoint has no task and is not observed, P107 gate false, body deferred (info).")
               :side-effects (none))
  :hierarchy (contains f-derive-plan f-plan-critical-path f-plan-to-data)
  :task (task
          :kind build
          :test-path "tests/t3/test_plan.py"
          :artifacts ("src/taskdagger/plan.hy" "tests/adapters/plan.hy")))
(contract f-derive-plan
  :level function
  :maturity frozen
  :interface (interface
               :signature "derive-plan(model: Model, project-id: str|None = None, manifest: dict|None = None) -> tuple[Plan, list[Diagnostic]]"
               :side-effects (none)
               :entry "tests.adapters.plan:plan-summary")
  :fixtures ((fixture "sequence of two tiers" :input (:root "tests/data/t3/plan-basic") :expected-output (:chunks ("c-m1" "c-m2") :deferred () :diagnostics () :edges (("f-a" "f-c" order) ("f-b" "f-c" order) ("i-m1" "f-c" order)) :tasks ("f-a" "f-b" "f-c" "i-m1") :tiers ("c-m1" "c-m2")) :notes "adapter loads the suite with c-expand load-expanded, calls derive-plan, returns (:chunks sorted ids :deferred :diagnostics codes :edges sorted (src dst kind) :tasks sorted ids :tiers in order). Suite: suite header; contract c-p :level project :ordering (sequence c-m1 c-m2); c-m1 :level module :hierarchy (contains f-a f-b i-m1) :ordering (sequence (par f-a f-b)); f-a and f-b build tasks; i-m1 integration task; c-m2 :level module :hierarchy (contains f-c); f-c build task. i-m1 is c-m1's verification task, so it is not ordered after f-a/f-b inside the par, and every leaf of c-m1 precedes f-c.") (fixture "build module is a task, not a chunk"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                :input (:root "tests/data/t3/plan-build-module")
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                :expected-output (:chunks ("c-m1")
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                   :deferred ()
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                   :diagnostics ()
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                   :edges (("c-b" "i-m1" order))
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                   :tasks ("c-b" "i-m1")
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                   :tiers ("c-m1"))
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                :notes "Suite: c-p project :ordering (sequence c-m1); c-m1 module contains c-b and i-m1, :ordering (sequence c-b i-m1); c-b :level module with a build :task and :hierarchy (contains f-x f-y), two function contracts without tasks; i-m1 integration task. c-b is a member task of c-m1, not an empty sub-chunk (dc-fix6-b).")
              (fixture "contracts written as macro calls"
                :input (:root "tests/data/t1/macro-contracts")
                :expected-output (:chunks ("c-m")
                                   :deferred ()
                                   :diagnostics ()
                                   :edges (("f-a" "f-b" order))
                                   :tasks ("f-a" "f-b")
                                   :tiers ("c-m"))
                :notes "every contract of that suite exists only as a project macro call; the expanded model (load-expanded) holds them, so the plan derives them like any other (dc-reneg-build6)")
              (fixture "gate false defers"
                :input (:root "tests/data/t3/plan-gate")
                :expected-output (:chunks ("c-m1")
                                   :deferred ("f-b")
                                   :diagnostics ("P107")
                                   :edges ()
                                   :tasks ("f-a")
                                   :tiers ("c-m1"))
                :notes "Suite: c-p project :ordering (sequence c-m1); c-m1 module contains f-a f-b with :ordering (sequence f-a (gate (maturity f-a frozen) f-b)); f-a is provisional.")
              (fixture "unreached task kept"
                :input (:root "tests/data/t3/plan-orphan")
                :expected-output (:chunks ("c-m1")
                                   :deferred ()
                                   :diagnostics ("P104")
                                   :edges ()
                                   :tasks ("f-a" "f-z")
                                   :tiers ("c-m1"))
                :notes "Suite as plan-gate without the gate: c-m1 contains f-a only; f-z is a top-level function contract with a task that no hierarchy or ordering names.")
              (fixture "no project contract"
                :input (:root "tests/data/t3/plan-none")
                :expected-output (:chunks ()
                                   :deferred ()
                                   :diagnostics ("P101")
                                   :edges ()
                                   :tasks ()
                                   :tiers ())
                :notes "suite header and one function contract f-a with a build task, no project contract")
              (fixture "model must be a Model"
                :input (:model "x")
                :expected-error TypeError
                :notes "adapter passes the string straight to derive-plan")))
(contract f-plan-critical-path
  :level function
  :maturity frozen
  :interface (interface
               :signature "critical-path(plan: Plan) -> tuple[list[str], int]: task ids on the heaviest path and its total effort"
               :side-effects (none)
               :entry "tests.adapters.plan:plan-critical-path")
  :fixtures ((fixture "effort absent defaults to 1" :input (:root "tests/data/t3/plan-basic") :expected-output (("f-a" "f-c") 2) :notes "no task in plan-basic sets :effort; ties broken by smallest id") (fixture "cyclic plan"
                                                                                                                                                                                                            :input (:root "tests/data/t3/plan-cycle")
                                                                                                                                                                                                            :expected-error (GraphError "G002")
                                                                                                                                                                                                            :notes "plan-cycle (see f-check-plan); c-graph critical-path raises G002 on a cycle")))
(contract f-plan-to-data
  :level function
  :maturity frozen
  :interface (interface
               :signature "plan-to-data(plan: Plan) -> Node"
               :side-effects (none)
               :entry "tests.adapters.plan:plan-data-head")
  :fixtures ((fixture "canonical data" :input (:root "tests/data/t3/plan-basic") :expected-output (Plan ("f-a" "f-b" "f-c" "i-m1")) :notes "adapter returns the head symbol of plan-to-data and the sorted task ids") (fixture "not a plan"
                                                                                                                                                                                                                        :input (:plan 3)
                                                                                                                                                                                                                        :expected-error TypeError)))
```

## Dependency Contracts
- `c-freeze`: provider task `c-freeze`, status frozen
  - artifacts: src/taskdagger/freeze.hy
  - signature: FreezeReport(contract: str, ok: bool, mode: str, diagnostics: tuple[Diagnostic], hash: HashResult|None) frozen; ok = no error after apply-mode; hash = hash-v2 of the contract, set only when ok (the caller stores it as :meta :hash with :hash-recipe-version 2)
  - `f-apply-mode`: apply-mode(diagnostics: list[Diagnostic], mode: 'spec-only'|'validated'|'enforced') -> list[Diagnostic]; entry tests.adapters.freeze:apply-mode-codes
  - `f-freeze-check`: freeze-check(model: Model, contract-id: str, evidence: list[Evidence]|None = None, registry: dict|None = None, mode: str = 'validated', legacy-object: Callable|None = None) -> FreezeReport; entry tests.adapters.freeze:freeze-report-text
  - `f-explain`: explain(diagnostics: list[Diagnostic]) -> str  ; one line per non-info diagnostic: 'SUBJECT: CODE TITLE. Fix: REMEDIATION', in sort-diags order; every C2xx and C1xx code has a fixed title and remediation; empty string when nothing to fix; entry tests.adapters.freeze:explain-triples
- `c-freeze-assembly`: provider task `c-freeze-assembly`, status frozen
  - artifacts: src/taskdagger/freeze_assembly.hy
  - signature: check-assembly(model: Model) -> list[Diagnostic]; governing(constraints, subject) -> tuple[dict|None, list[Diagnostic]]; mock-table(model, contract-id) -> list[dict]
  - `f-check-assembly`: check-assembly(model: Model) -> list[Diagnostic]  ; whole-suite assembly validators: C296 a consumer 'requires field F' bound downstream of a producer chain whose field sets drop F, C297 'requires field F' where the producer says 'transient F'; entry tests.adapters.freeze_assembly:assembly-codes
  - `f-governing`: governing(constraints: list[dict(kind: 'frozen-contract'|'convention'|'label', source: str, key: str, value: str)], subject: str) -> tuple[dict|None, list[Diagnostic]]  ; precedence frozen-contract > convention > label; labels never constrain; frozen-contract vs convention on one key with different values is C299 and no winner; entry taskdagger.freeze_assembly:governing
  - `f-mock-table`: mock-table(model: Model, contract-id: str) -> list[dict(input, output|error)]  ; mocks for cross-pool consumers derived from the shared contract fixtures, in fixture order, never hand-rolled; entry tests.adapters.freeze_assembly:mock-table-text
- `c-freeze-context`: provider task `c-freeze-context`, status frozen
  - artifacts: src/taskdagger/freeze_context.hy
  - signature: check-NAME(model: Model, contract: Form, ...) -> list[Diagnostic]
  - `f-check-abc`: check-abc(model: Model, contract: Form, registry: dict[str, list[str]]|None) -> list[Diagnostic]  ; method names must occur as symbols or keywords anywhere in the signature; entry tests.adapters.freeze_context:freeze-check-text
  - `f-check-libraries`: check-libraries(model: Model, contract: Form) -> list[Diagnostic]  ; each 'external NAME' invariant needs a (library NAME :version :verified-at) entry (C260 warning); entry tests.adapters.freeze_context:freeze-check-text
  - `f-check-conventions`: check-conventions(model: Model, contract: Form) -> list[Diagnostic]  ; C290 for applies-to ids that do not resolve, C291 info per convention applying to this contract; entry tests.adapters.freeze_context:freeze-check-text
  - `f-check-review`: check-review(model: Model, contract: Form) -> list[Diagnostic]  ; :review required (C280); review by equal to the :meta :parties provider is C281; the default reviewer is a consuming party; entry tests.adapters.freeze_context:freeze-check-text
  - `f-check-satisfiable`: check-satisfiable(model: Model, contract: Form, evidence: list[Evidence]|None) -> list[Diagnostic]  ; None gives C271 info; any failing item for this contract gives C270 naming its label; entry tests.adapters.freeze_context:freeze-check-text
- `c-freeze-fields`: provider task `c-freeze-fields`, status frozen
  - artifacts: src/taskdagger/freeze_fields.hy
  - signature: check-NAME(model: Model, contract: Form) -> list[Diagnostic]; field-set(contract: Form) -> list[str]|None (public, reused by c-freeze-assembly)
  - `f-check-preconditions`: check-preconditions(model: Model, contract: Form) -> list[Diagnostic]  ; C201-C206; entry tests.adapters.freeze_fields:freeze-check-text
  - `f-check-fixture-form`: check-fixture-form(model: Model, contract: Form) -> list[Diagnostic]  ; structural only, never executes (C240-C242); entry tests.adapters.freeze_fields:freeze-check-text
  - `f-check-cross-ref`: check-cross-ref(model: Model, contract: Form) -> list[Diagnostic]  ; C209 C210 C211; entry tests.adapters.freeze_fields:freeze-check-text
  - `f-check-field-backing`: check-field-backing(model: Model, contract: Form) -> list[Diagnostic]  ; C209 C230; entry tests.adapters.freeze_fields:freeze-check-text
  - `f-check-filter`: check-filter(model: Model, contract: Form) -> list[Diagnostic]  ; producer field set must be a subset of the filter's accepts set (C250 C251); entry tests.adapters.freeze_fields:freeze-check-text
  - `f-check-ports`: check-ports(model: Model, contract: Form) -> list[Diagnostic]  ; every bind naming this contract: a from port must be in its OUT field set, a to port in its IN field set (C255); reuses c-lint-contract bundle-fields; entry tests.adapters.freeze_fields:freeze-check-text
- `c-graph`: provider task `c-graph`, status frozen
  - artifacts: src/taskdagger/graph.hy
  - signature: nodes: list[str]; edges: list[tuple[str, str]]; weights: dict[str, int]|None
  - `f-topo-order`: topo-order(nodes, edges) -> dict(order: list[str], cycle: list[str]|None); entry taskdagger.graph:topo-order
  - `f-find-cycle`: find-cycle(nodes, edges) -> list[str]|None; entry taskdagger.graph:find-cycle
  - `f-levels`: levels(nodes, edges) -> dict(levels: dict[str, int], unplaced: list[str]); entry taskdagger.graph:levels
  - `f-critical-path`: critical-path(nodes, edges, weights=None) -> dict(path: list[str], length: int); entry taskdagger.graph:critical-path
  - `f-reachable`: reachable(nodes, edges, start: str) -> list[str]; entry taskdagger.graph:reachable
  - `f-communities`: communities(nodes, edges) -> list[list[str]]; entry taskdagger.graph:communities
- `c-hashing`: provider task `c-hashing`, status frozen
  - artifacts: src/taskdagger/hashing.hy
  - signature: HashResult(full: str, short: str, recipe: int) frozen; RECIPES = {2}
  - `f-hash-input-from-form`: hash-input-from-form(model: Model, contract: Form) -> HashSubset; entry tests.adapters.hashing:subset-text-from-tdg
  - `f-hash-input-from-json`: hash-input-from-json(contract: dict, to-form: Callable[[dict], tuple[Node, list[Diagnostic]]]) -> HashSubset; to-form is injected (the caller passes the legacy bridge's contract-to-form); entry tests.adapters.hashing:subset-text-from-json
  - `f-hash-v2`: hash-v2(subset: HashSubset) -> HashResult; entry tests.adapters.hashing:hash-v2-compare
  - `f-signature-hash`: signature-hash(contract: HashSubset, recipe: int) -> HashResult; entry tests.adapters.hashing:signature-hash-json
  - `f-short-hash`: short-hash(full: str) -> str  = first 16 chars; full must be 64 lowercase hex; entry taskdagger.hashing:short-hash
- `c-maturity`: provider task `c-maturity`, status frozen
  - artifacts: src/taskdagger/maturity.hy
  - signature: Maturity in {observed, provisional, frozen, broken}; target may also be discarded (observed only)
  - `f-transition`: transition(current: str, target: str, subject: str, gate-ok: bool = False, reason: str|None = None, via-promote: bool = False) -> tuple[str, list[Diagnostic]]; entry taskdagger.maturity:transition
  - `f-promote`: promote(current: str, subject: str, via: 'fixtures'|'ratification', evidence: list[Evidence]|None = None, rationale: str|None = None, by: str|None = None) -> tuple[str, dict, list[Diagnostic]]  ; dict = {via, by, rationale, evidence-count}; entry tests.adapters.maturity:promote-sample
  - `f-is-stale`: is-stale(recorded-full: str, current: HashSubset) -> bool; entry tests.adapters.maturity:is-stale-case
  - `f-extract-skeleton`: extract-skeleton(source: str, name: str, source-file: str, commit: str, at: str) -> Node  ; Python source only, via ast; entry tests.adapters.maturity:skeleton-text
  - `f-skeleton-complete`: skeleton-complete(signature: str, subject: str, touched: list[str]) -> list[Diagnostic]  ; complete when every touched parameter and the return ('return') are annotated; entry taskdagger.maturity:skeleton-complete
  - `f-retire-seam`: retire-seam(model: Model, contract-id: str, merged-into: str, reason: str) -> Node  ; the how-not recording that the seam existed and why it was removed; entry tests.adapters.maturity:retire-seam-text
- `i-t2-contracts`: provider task `i-t2-contracts`, status frozen
  - artifacts: tests/t2/test_contracts_integration.py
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

### f-apply-mode

- Owner: `c-freeze`, artifacts src/taskdagger/freeze.hy
- Signature: apply-mode(diagnostics: list[Diagnostic], mode: 'spec-only'|'validated'|'enforced') -> list[Diagnostic]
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

### f-checks-check

- Owner: `c-lint-checks`, artifacts src/taskdagger/lint_checks.hy, tests/adapters/lint_checks.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: []

### f-children

- Owner: `c-model`, artifacts src/taskdagger/model.hy
- Signature: children(model: Model, contract-id: str) -> list[Form]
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

### f-coverage-check

- Owner: `c-lint-coverage`, artifacts src/taskdagger/lint_coverage.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: []

### f-critical-path

- Owner: `c-graph`, artifacts src/taskdagger/graph.hy
- Signature: critical-path(nodes, edges, weights=None) -> dict(path: list[str], length: int)
- Invariant: []

### f-defaults

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: defaults() -> Manifest (a fresh dict each call)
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

### f-ids

- Owner: `c-model`, artifacts src/taskdagger/model.hy
- Signature: ids(node: Node|None) -> list[str]
- Invariant: []

### f-init-layout

- Owner: `c-store`, artifacts src/taskdagger/store.hy, tests/adapters/store.hy
- Signature: init-layout(root: str) -> dict[str, str] of name -> root-relative path; creates missing directories, idempotent
- Invariant: []

### f-is-stale

- Owner: `c-maturity`, artifacts src/taskdagger/maturity.hy
- Signature: is-stale(recorded-full: str, current: HashSubset) -> bool
- Invariant: []

### f-layers-check

- Owner: `c-lint-layers`, artifacts src/taskdagger/lint_layers.hy
- Signature: check(model: Model) -> list[Diagnostic]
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

### f-mock-table

- Owner: `c-freeze-assembly`, artifacts src/taskdagger/freeze_assembly.hy
- Signature: mock-table(model: Model, contract-id: str) -> list[dict(input, output|error)]  ; mocks for cross-pool consumers derived from the shared contract fixtures, in fixture order, never hand-rolled
- Invariant: []

### f-ordering-steps

- Owner: `c-lint-contract`, artifacts src/taskdagger/lint_contract.hy
- Signature: ordering-steps(sequence: Node) -> list[list[str]], the ids of each top-level step in order (a par step lists all its ids; seq and gate steps are flattened in order; a gate step contributes its rest items, never its condition)
- Invariant: []

### f-orphans

- Owner: `c-tree`, artifacts src/taskdagger/tree.hy, tests/adapters/tree.hy
- Signature: orphans(root: str, root-info: Root) -> list[Diagnostic]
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

### f-records-dir

- Owner: `c-tree`, artifacts src/taskdagger/tree.hy, tests/adapters/tree.hy
- Signature: records-dir(root: str) -> str
- Invariant: []

### f-refs-check

- Owner: `c-lint-refs`, artifacts src/taskdagger/lint_refs.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: []

### f-retire-seam

- Owner: `c-maturity`, artifacts src/taskdagger/maturity.hy
- Signature: retire-seam(model: Model, contract-id: str, merged-into: str, reason: str) -> Node  ; the how-not recording that the seam existed and why it was removed
- Invariant: []

### f-rules-check

- Owner: `c-lint-rules`, artifacts src/taskdagger/lint_rules.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: []

### f-save-state

- Owner: `c-store`, artifacts src/taskdagger/store.hy, tests/adapters/store.hy
- Signature: save-state(root: str, state: dict, expected-revision: int|None) -> int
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

### f-wash-start

- Owner: `c-wash`, artifacts src/taskdagger/wash.hy, tests/adapters/wash.hy
- Signature: start(phase: str, about: str, washer: str, slot: Slot, kind='session-sweep', existing: tuple[str] = ()) -> WashRecord
- Invariant: []


## Fixtures
Every fixture must pass.

Contract `f-derive-plan`:
```lisp
(fixture "sequence of two tiers" :input (:root "tests/data/t3/plan-basic") :expected-output (:chunks ("c-m1" "c-m2") :deferred () :diagnostics () :edges (("f-a" "f-c" order) ("f-b" "f-c" order) ("i-m1" "f-c" order)) :tasks ("f-a" "f-b" "f-c" "i-m1") :tiers ("c-m1" "c-m2")) :notes "adapter loads the suite with c-expand load-expanded, calls derive-plan, returns (:chunks sorted ids :deferred :diagnostics codes :edges sorted (src dst kind) :tasks sorted ids :tiers in order). Suite: suite header; contract c-p :level project :ordering (sequence c-m1 c-m2); c-m1 :level module :hierarchy (contains f-a f-b i-m1) :ordering (sequence (par f-a f-b)); f-a and f-b build tasks; i-m1 integration task; c-m2 :level module :hierarchy (contains f-c); f-c build task. i-m1 is c-m1's verification task, so it is not ordered after f-a/f-b inside the par, and every leaf of c-m1 precedes f-c.")
(fixture "build module is a task, not a chunk" :input (:root "tests/data/t3/plan-build-module") :expected-output (:chunks ("c-m1") :deferred () :diagnostics () :edges (("c-b" "i-m1" order)) :tasks ("c-b" "i-m1") :tiers ("c-m1")) :notes "Suite: c-p project :ordering (sequence c-m1); c-m1 module contains c-b and i-m1, :ordering (sequence c-b i-m1); c-b :level module with a build :task and :hierarchy (contains f-x f-y), two function contracts without tasks; i-m1 integration task. c-b is a member task of c-m1, not an empty sub-chunk (dc-fix6-b).")
(fixture "contracts written as macro calls" :input (:root "tests/data/t1/macro-contracts") :expected-output (:chunks ("c-m") :deferred () :diagnostics () :edges (("f-a" "f-b" order)) :tasks ("f-a" "f-b") :tiers ("c-m")) :notes "every contract of that suite exists only as a project macro call; the expanded model (load-expanded) holds them, so the plan derives them like any other (dc-reneg-build6)")
(fixture "gate false defers" :input (:root "tests/data/t3/plan-gate") :expected-output (:chunks ("c-m1") :deferred ("f-b") :diagnostics ("P107") :edges () :tasks ("f-a") :tiers ("c-m1")) :notes "Suite: c-p project :ordering (sequence c-m1); c-m1 module contains f-a f-b with :ordering (sequence f-a (gate (maturity f-a frozen) f-b)); f-a is provisional.")
(fixture "unreached task kept" :input (:root "tests/data/t3/plan-orphan") :expected-output (:chunks ("c-m1") :deferred () :diagnostics ("P104") :edges () :tasks ("f-a" "f-z") :tiers ("c-m1")) :notes "Suite as plan-gate without the gate: c-m1 contains f-a only; f-z is a top-level function contract with a task that no hierarchy or ordering names.")
(fixture "no project contract" :input (:root "tests/data/t3/plan-none") :expected-output (:chunks () :deferred () :diagnostics ("P101") :edges () :tasks () :tiers ()) :notes "suite header and one function contract f-a with a build task, no project contract")
(fixture "model must be a Model" :input (:model "x") :expected-error TypeError :notes "adapter passes the string straight to derive-plan")
```

Contract `f-plan-critical-path`:
```lisp
(fixture "effort absent defaults to 1" :input (:root "tests/data/t3/plan-basic") :expected-output (("f-a" "f-c") 2) :notes "no task in plan-basic sets :effort; ties broken by smallest id")
(fixture "cyclic plan" :input (:root "tests/data/t3/plan-cycle") :expected-error (GraphError "G002") :notes "plan-cycle (see f-check-plan); c-graph critical-path raises G002 on a cycle")
```

Contract `f-plan-to-data`:
```lisp
(fixture "canonical data" :input (:root "tests/data/t3/plan-basic") :expected-output (Plan ("f-a" "f-b" "f-c" "i-m1")) :notes "adapter returns the head symbol of plan-to-data and the sorted task ids")
(fixture "not a plan" :input (:plan 3) :expected-error TypeError)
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
- `hn-silent-graph`: v2 accepted cycles, dangling dependencies and duplicate ids and then stalled or dropped nodes (BG-006 to BG-009).

## Composability Requirements
- Composability is structural, not cosmetic: single responsibility, independently testable, dependencies injected, state separate from computation, helpers extractable. The contract is the complexity budget.

## Testing Requirements
Test path: tests/t3/test_plan.py
- Tests are part of this task, not a follow-up: the task is not done until they pass. They cover only this task's own artifacts (src/taskdagger/plan.hy, tests/adapters/plan.hy).
- Test scope: assert over your own artifacts only. Do not scan directories other tasks will write into: a test that asserts the exact contents of a shared directory fails the moment a later task adds a file. Where you own a repo-wide invariant (a layout contract), assert the invariant (superset, boundary), not a snapshot of current contents.
- The contract fixtures are the floor of your test suite, not the ceiling: beyond them, write unit tests for internal correctness, meaning state transitions, side effects, sub-component interactions and semantic alignment with the conventions.
- Prefer tests that set up a realistic condition with exactly one provably correct outcome, so any deviation, from any failure mode anticipated or not, registers as a failure: one correct alignment state, infinitely many detectable wrongs. Avoid tests that only check whether one specific thing went wrong one specific way.

## Write Safety
- Write existing files atomically: write a temporary file, then rename it.
- If write, swap and cleanup fit in one tool call, write atomically everywhere. If the swap needs a separate call, use atomic writes strategically: every tool call re-sends your whole context, so a separate swap roughly doubles the write's token cost; weigh your token, quota and context situation first.
- For a very large write that quota or tokens could cut off midway, split it into several smaller appends or parts, so an interruption loses one part, not the whole operation.

## Chunk Context
- Chunk: `c-t3-plan`
- Members: `c-plan`, `c-plan-check`, `c-readiness`, `c-seams`
- Boundary contracts: none
- Cross-chunk stubs consumed: none
- Verification task: `i-t3-plan`

## Files
This order is generated from the tree alone, so it lists no file: read each artifact before you change it.

## Spec Citations
- wt-plan
  text: Derive tasks, dependency edges, chunks and tiers from the project contract's ordering and bindings, and validate the plan: no cycles, every task has a test path and unique artifacts, every tier has an integration task, chunk invariants hold, phases never depend on later phases.
  why chain: wt-plan -> w-one-source -> w-parallel
- w-one-source
  text: When the design, the contracts and the build plan live in separate documents they drift apart, and nothing notices. One tree holds all three, so the plan is derived from the design and cannot disagree with it.
  type 0 source: cbtdag session Session handoff setup, 2026-09-08
  type 0 quote: "writing multiple versions of the data is stupid, it should be one conceptual object which can be traversed"
- w-parallel
  text: Work that depends on other work should still start as soon as the interface between them is agreed. Freezing the contract, not finishing the upstream code, is what makes a task ready, so chains of dependent work become pools of parallel work.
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
- wt-contracts
  text: Move contracts through observed, provisional, frozen and broken by legal transitions only; refuse to freeze a contract that fails the freeze gate, and explain each failure; promote observed contracts by fixtures or recorded ratification.
  why chain: wt-contracts -> w-parallel -> w-proof -> w-durable
- w-proof
  text: A part is done when evidence shows it does what its contract says, not when its author says so. Every part is proven against its fixtures in isolation, and composition is proven again at each chunk and tier boundary.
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
- wt-hash
  text: Give every contract a reproducible identity: recipe v2 over the canonical s-expression serialization of the hash-bearing subset, the same for a legacy JSON contract through the bridge, and a signature-only hash for near misses; record the hash at freeze.
  why chain: wt-hash -> w-durable
- wt-lint
  text: Check the tree: references resolve, ids and terms are declared once, nothing cycles, every what serves a why and every how a what, every not has a reason and a revisit condition and is not silently reintroduced, contract structure follows the design/13 rules, scenarios and the walkthrough cover the spec, and names follow the naming rule.
  why chain: wt-lint -> w-checkable -> w-why-survives -> w-design-first
- w-design-first
  text: Building without a settled design turns every misunderstanding into rework. Each part's purpose, interface and failure behaviour is decided and checked before any code for it is written.
- wt-model
  text: Load a suite into one typed tree with a single id namespace, collecting every error with its file, line and column instead of stopping at the first.
  why chain: wt-model -> w-checkable -> w-one-source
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

