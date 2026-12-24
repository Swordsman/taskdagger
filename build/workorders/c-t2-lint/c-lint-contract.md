# Work Order: c-lint-contract

Generated: suite a54b79e97f4d82c0

## Contract Hash
Full: f0641e0ccfaf8af310fff2fa1290102f82e1b4c563e0a9a7c0fac35c3573ca75
Short: f0641e0ccfaf8af3
Archive: not consulted; build from scratch.

## Task
- ID: `c-lint-contract`
- Kind: build
- Description: Contract validation: design/13 rules 1-8, fan-in, provenance, fixture obligations, task placement, id shape and size bands.
- Artifacts: src/taskdagger/lint_contract.hy
- Yours to create or modify: src/taskdagger/lint_contract.hy, tests/t2/test_lint_contract.py
- Chunk: `c-t2-lint-tree`

## Acceptance Criteria
Run every command from the project folder, the folder that holds design/.
1. Every fixture passes: `taskdagger --suite design contract-validate ID` reports every fixture ok for each of f-contract-check, f-level-rank, f-bundle-fields, f-ordering-steps.
2. The tests at tests/t2/test_lint_contract.py pass, run with the test command the Semantic Conventions give; they include every fixture above plus tests of your own.
3. You do not edit design/: `taskdagger --suite design expand --check` and `taskdagger --suite design lint` still report no errors.
4. Your code uses only the contracts listed under Dependency Contracts and Referenced Contracts, the standard library and what the Semantic Conventions allow.
5. You create or modify only the paths listed as yours under Task.

## Mode
validated: every fixture of the contracts above must pass before you report done.

## Contract
Frozen. Implement exactly these; they are the whole specification.

```lisp
(contract c-lint-contract
  :level module
  :maturity frozen
  :for (wt-lint wt-contracts)
  :covers ("F-lint-01" "F-lint-02"
            "F-lint-03"
            "F-lint-04"
            "F-lint-05"
            "F-lint-06"
            "F-lint-07"
            "F-lint-08"
            "F-lint-09"
            "F-lint-26")
  :interface (interface
               :description "Contract validation: design/13 rules 1-8, fan-in, provenance, fixture obligations, task placement, id shape and size bands."
               :signature "check(model: Model) -> list[Diagnostic]"
               :invariants ("Subject is the contract id unless stated." "L401 error rule 1: an id in :ordering or :references is neither in the contract's contains nor the contract's own id (subject 'ID :ordering' or 'ID :references')."
                             "L402 error rule 2: with a non-empty ordering, a contains child is missing from it or appears more than once."
                             "L403 error rule 3: a bind from-port is not a field of the source's output bundle, or a to-port is not a field of the target's input bundle; checked only when the signature is (-> (bundle ...) (bundle ...)), a string signature skips the check; uses bundle-fields. This is the only port check; c-freeze-checks check-ports reuses bundle-fields and maps findings to C255 (subject = the contract holding the bind)."
                             "L404 error observed contract without :provenance."
                             "L405 error frozen function or method contract lacking an output fixture or an error fixture, unless its provenance has :ratification; module, class and project contracts take their fixture obligation from their children and integration contracts and are never reported here."
                             "Fixture kinds (dc-reneg-r4; public fixture-kinds(form) -> (has-output, has-error), the one definition L405 and the freeze gate C204/C205 share): a fixture with :expected-error, or whose :expected-output holds a Diagnostic form or a :severity error or warning entry at any depth, is an error fixture; any other fixture with :expected-output is an output fixture; a (fixture-file PATH) counts as both; a contract with no output fixture and two or more error fixtures, at least one of them an :expected-output, has both kinds (a checker whose every case reports diagnostics)."
                             "L406 error rule 5: a child's level is not strictly finer (project 4 > module 3 > class 2 > method = function 1), except that a module may contain modules (tier, group, build unit)."
                             "L407 error rule 6: the parent has :row-var and a child's input bundle drops a named field of the parent's input bundle (subject = child id)."
                             "L408 error rule 7: a cycle through contains, or one id ordered before itself by nested sequence steps of one contract's ordering (each ordering is checked on its own; two contracts ordering shared ids differently is no cycle); reported once per cycle (subject = its first contract in load order)."
                             "L409 error rule 8: a bind whose source comes after its target in the ordering. L410 warning: a bind between two members of the same par group."
                             "L411 error fan-in: two or more binds to the same (target, port) without a merge-into for it."
                             "L412 error a :task on a contract that is not a build unit; a build unit is a contract none of whose contains children has contains children of its own (a leaf, or a module of leaf contracts)."
                             "L413 warning row unification: a child's input field is bound by nothing, absent from the parent's input bundle, and the parent has no :row-var (subject 'CHILD :field')."
                             "L414 warning a contract id that is not lowercase kebab-case (letters, digits, single hyphens)."
                             "L415 warning size band: a module or project contract with more than 10 contains children, or a grouping contract (one with a module child) with fewer than 2; a build unit may hold 0 or 1 children (a types-only module, or one function).")
               :side-effects (none))
  :hierarchy (contains f-contract-check f-level-rank f-bundle-fields f-ordering-steps)
  :task (task
          :kind build
          :test-path "tests/t2/test_lint_contract.py"
          :artifacts ("src/taskdagger/lint_contract.hy")))
(contract f-contract-check
  :level function
  :maturity frozen
  :interface (interface
               :signature "check(model: Model) -> list[Diagnostic]"
               :entry "tests.adapters.lint_common:check-codes")
  :fixtures ((fixture "clean module" :input (:module "lint_contract" :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-m :level module :maturity provisional :hierarchy (contains f-a f-b) :ordering (sequence f-a f-b)) (contract f-a :level function :maturity provisional) (contract f-b :level function :maturity provisional)")) :expected-output ()) (fixture "ordering names stranger"
                                                                                                                                                                                                                                                                                                                                                                                            :input (:module "lint_contract"
                                                                                                                                                                                                                                                                                                                                                                                                     :only ("L401")
                                                                                                                                                                                                                                                                                                                                                                                                     :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-m :level module :maturity provisional :hierarchy (contains f-a f-b) :ordering (sequence f-a f-b f-z)) (contract f-a :level function :maturity provisional) (contract f-b :level function :maturity provisional) (contract f-z :level function :maturity provisional)"))
                                                                                                                                                                                                                                                                                                                                                                                            :expected-output ((Diagnostic :code "L401" :severity error :subject "c-m :ordering")))
              (fixture "observed without provenance"
                :input (:module "lint_contract"
                         :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract f-a :level function :maturity observed)"))
                :expected-output ((Diagnostic :code "L404" :severity error :subject "f-a")))
              (fixture "frozen without error fixture"
                :input (:module "lint_contract"
                         :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract f-a :level function :maturity frozen :fixtures ((fixture \"ok\" :input () :expected-output 1)))"))
                :expected-output ((Diagnostic :code "L405" :severity error :subject "f-a")))
              (fixture "diagnostics output is the error case"
                :input (:module "lint_contract"
                         :only ("L405")
                         :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract f-a :level function :maturity frozen :fixtures ((fixture \"ok\" :input (:x 1) :expected-output ()) (fixture \"bad\" :input (:x 2) :expected-output ((Diagnostic :code \"X\" :severity error)))))"))
                :expected-output ())
              (fixture "fixture-file counts as both"
                :input (:module "lint_contract"
                         :only ("L405")
                         :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract f-a :level function :maturity frozen :fixtures ((fixture-file \"fx/f-a.tdg\")))"))
                :expected-output ())
              (fixture "orderings of two parents are no cycle"
                :input (:module "lint_contract"
                         :only ("L408")
                         :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-m :level module :maturity provisional :hierarchy (contains f-a f-b) :ordering (sequence f-a f-b)) (contract c-n :level module :maturity provisional :hierarchy (contains f-a f-b) :ordering (sequence f-b f-a)) (contract f-a :level function :maturity provisional) (contract f-b :level function :maturity provisional)"))
                :expected-output ())
              (fixture "level not finer"
                :input (:module "lint_contract"
                         :only ("L406")
                         :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-m :level module :maturity provisional :hierarchy (contains c-p f-b)) (contract c-p :level project :maturity provisional) (contract f-b :level function :maturity provisional)"))
                :expected-output ((Diagnostic :code "L406" :severity error :subject "c-p")))
              (fixture "module nests module"
                :input (:module "lint_contract"
                         :only ("L406")
                         :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-t :level module :maturity provisional :hierarchy (contains c-n c-o)) (contract c-n :level module :maturity provisional :hierarchy (contains f-a)) (contract c-o :level module :maturity provisional) (contract f-a :level function :maturity provisional)"))
                :expected-output ())
              (fixture "fan-in without merge"
                :input (:module "lint_contract"
                         :only ("L411")
                         :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-m :level module :maturity provisional :hierarchy (contains f-a f-b f-c) :ordering (sequence (par f-a f-b) f-c) :references (refs (bind (from f-a :port x) (to f-c :port y)) (bind (from f-b :port x) (to f-c :port y)))) (contract f-a :level function :maturity provisional) (contract f-b :level function :maturity provisional) (contract f-c :level function :maturity provisional)"))
                :expected-output ((Diagnostic :code "L411" :severity error :subject "c-m")))
              (fixture "backward binding"
                :input (:module "lint_contract"
                         :only ("L409")
                         :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-m :level module :maturity provisional :hierarchy (contains f-a f-b) :ordering (sequence f-a f-b) :references (refs (bind (from f-b :port x) (to f-a :port y)))) (contract f-a :level function :maturity provisional) (contract f-b :level function :maturity provisional)"))
                :expected-output ((Diagnostic :code "L409" :severity error :subject "c-m")))
              (fixture "task on a grouping module"
                :input (:module "lint_contract"
                         :only ("L412")
                         :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-m :level module :maturity provisional :hierarchy (contains c-n) :task (task :kind build :test-path \"t.py\" :artifacts (\"a.hy\"))) (contract c-n :level module :maturity provisional :hierarchy (contains f-a)) (contract f-a :level function :maturity provisional)"))
                :expected-output ((Diagnostic :code "L412" :severity error :subject "c-m")))
              (fixture "task on a build unit"
                :input (:module "lint_contract"
                         :only ("L412")
                         :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-m :level module :maturity provisional :hierarchy (contains f-a f-b) :task (task :kind build :test-path \"t.py\" :artifacts (\"a.hy\"))) (contract f-a :level function :maturity provisional) (contract f-b :level function :maturity provisional)"))
                :expected-output ())
              (fixture "child missing from ordering"
                :input (:module "lint_contract"
                         :only ("L402")
                         :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-m :level module :maturity provisional :hierarchy (contains f-a f-b) :ordering (sequence f-a)) (contract f-a :level function :maturity provisional) (contract f-b :level function :maturity provisional)"))
                :expected-output ((Diagnostic :code "L402" :severity error :subject "c-m")))
              (fixture "bind port not in bundle"
                :input (:module "lint_contract"
                         :only ("L403")
                         :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-m :level module :maturity provisional :hierarchy (contains f-a f-b) :ordering (sequence f-a f-b) :references (refs (bind (from f-a :port q) (to f-b :port y)))) (contract f-a :level function :maturity provisional :interface (interface :signature (-> (bundle :x Int) (bundle :y Int)))) (contract f-b :level function :maturity provisional :interface (interface :signature (-> (bundle :y Int) (bundle :z Int))))"))
                :expected-output ((Diagnostic :code "L403" :severity error :subject "c-m")))
              (fixture "row variable drops a field"
                :input (:module "lint_contract"
                         :only ("L407")
                         :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-m :level module :maturity provisional :interface (interface :signature (-> (bundle :x Int :w Int | r) (bundle :z Int)) :row-var r) :hierarchy (contains f-a f-b) :ordering (sequence f-a f-b)) (contract f-a :level function :maturity provisional :interface (interface :signature (-> (bundle :x Int | r) (bundle :z Int)))) (contract f-b :level function :maturity provisional)"))
                :expected-output ((Diagnostic :code "L407" :severity error :subject "f-a")))
              (fixture "contains cycle"
                :input (:module "lint_contract"
                         :only ("L408")
                         :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-m :level module :maturity provisional :hierarchy (contains c-n f-a)) (contract c-n :level module :maturity provisional :hierarchy (contains c-m f-b)) (contract f-a :level function :maturity provisional) (contract f-b :level function :maturity provisional)"))
                :expected-output ((Diagnostic :code "L408" :severity error :subject "c-m")))
              (fixture "bind inside one par group"
                :input (:module "lint_contract"
                         :only ("L410")
                         :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-m :level module :maturity provisional :hierarchy (contains f-a f-b f-c) :ordering (sequence (par f-a f-b) f-c) :references (refs (bind (from f-a :port x) (to f-b :port y)))) (contract f-a :level function :maturity provisional) (contract f-b :level function :maturity provisional) (contract f-c :level function :maturity provisional)"))
                :expected-output ((Diagnostic :code "L410" :severity warning :subject "c-m")))
              (fixture "unbound child input"
                :input (:module "lint_contract"
                         :only ("L413")
                         :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-m :level module :maturity provisional :interface (interface :signature (-> (bundle :x Int) (bundle :z Int))) :hierarchy (contains f-a f-b) :ordering (sequence f-a f-b)) (contract f-a :level function :maturity provisional :interface (interface :signature (-> (bundle :x Int) (bundle :y Int)))) (contract f-b :level function :maturity provisional :interface (interface :signature (-> (bundle :w Int) (bundle :z Int))))"))
                :expected-output ((Diagnostic :code "L413" :severity warning :subject "f-b :w")))
              (fixture "id not kebab-case"
                :input (:module "lint_contract"
                         :only ("L414")
                         :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c_m :level function :maturity provisional)"))
                :expected-output ((Diagnostic :code "L414" :severity warning :subject "c_m")))
              (fixture "size band"
                :input (:module "lint_contract"
                         :only ("L415")
                         :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-t :level module :maturity provisional :hierarchy (contains c-m)) (contract c-m :level module :maturity provisional :hierarchy (contains f-a)) (contract f-a :level function :maturity provisional)"))
                :expected-output ((Diagnostic :code "L415" :severity warning :subject "c-t"))
                :notes "c-t groups one module (warned); c-m is a build unit with one function (allowed)")))
(contract f-level-rank
  :level function
  :maturity frozen
  :interface (interface
               :signature "level-rank(level: str) -> int; project 4, module 3, class 2, method 1, function 1"
               :entry "taskdagger.lint_contract:level-rank")
  :fixtures ((fixture "method equals function" :input (:level "method") :expected-output 1) (fixture "unknown level"
                                                                                              :input (:level "galaxy")
                                                                                              :expected-error KeyError)))
(contract f-bundle-fields
  :level function
  :maturity frozen
  :interface (interface
               :signature "bundle-fields(signature: Node, side: 'in'|'out') -> list[str]|None; None when the signature is not (-> (bundle ...) (bundle ...)); the row variable after | is not a field"
               :entry "tests.adapters.lint_contract:bundle-fields-text")
  :fixtures ((fixture "input fields" :input (:text "(-> (bundle :a Int :b Str | r) (bundle :c Int))" :side "in") :expected-output ("a" "b")) (fixture "string signature"
                                                                                                                                               :input (:text "\"f(x) -> y\""
                                                                                                                                                        :side "out")
                                                                                                                                               :expected-output nil)
              (fixture "bad side"
                :input (:text "(-> (bundle) (bundle))" :side "up")
                :expected-error ValueError)))
(contract f-ordering-steps
  :level function
  :maturity frozen
  :interface (interface
               :signature "ordering-steps(sequence: Node) -> list[list[str]], the ids of each top-level step in order (a par step lists all its ids; seq and gate steps are flattened in order; a gate step contributes its rest items, never its condition)"
               :entry "tests.adapters.lint_contract:ordering-steps-text")
  :fixtures ((fixture "par grouped" :input (:text "(sequence a (par b c) d)") :expected-output (("a") ("b" "c") ("d"))) (fixture "not a sequence"
                                                                                                                          :input (:text "(contains a)")
                                                                                                                          :expected-error ValueError)))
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
- `c-lint-terms`: provider task `c-lint-terms`, status frozen
  - artifacts: src/taskdagger/lint_terms.hy
  - signature: check(model: Model, reserved: tuple[str, ...] = ('chl',)) -> list[Diagnostic]
  - `f-terms-check`: check(model: Model, reserved: tuple[str, ...] = ('chl',)) -> list[Diagnostic]; entry tests.adapters.lint_common:check-codes
  - `f-term-parts`: term-parts(term: str) -> list[str] split on hyphens; entry taskdagger.lint_terms:term-parts
  - `f-contains-term`: contains-term?(term: str, other: str) -> bool; true when other's parts are a contiguous run of term's parts and term != other; entry taskdagger.lint_terms:contains-term?
  - `f-reserved-hits`: reserved-hits(text: str, reserved: tuple[str, ...]) -> list[str] reserved words found as tokens, in reserved order; entry taskdagger.lint_terms:reserved-hits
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
### f-base-env

- Owner: `c-base`, artifacts src/taskdagger/base.hy, tests/adapters/base.hy
- Signature: base-env(macros: MacroTable|None = None, effects: dict|None = None) -> Env
- Invariant: []

### f-check-form

- Owner: `c-vocab`, artifacts src/taskdagger/vocab.hy
- Signature: check-form(vocab: Vocab, node: Node, allowed: frozenset[str]|None = None, path: str = '') -> list[Diagnostic]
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

### f-contains-term

- Owner: `c-lint-terms`, artifacts src/taskdagger/lint_terms.hy
- Signature: contains-term?(term: str, other: str) -> bool; true when other's parts are a contiguous run of term's parts and term != other
- Invariant: []

### f-contract-digest

- Owner: `c-expand`, artifacts src/taskdagger/expand.hy, tests/adapters/expand.hy
- Signature: contract-digest(expansion: Expansion, id: str, hasher: Callable[[Node], str]) -> str
- Invariant: []

### f-coverage-check

- Owner: `c-lint-coverage`, artifacts src/taskdagger/lint_coverage.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: []

### f-digest

- Owner: `c-writer`, artifacts src/taskdagger/writer.hy
- Signature: digest(node: Node) -> str  (64 hex chars)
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

### f-field

- Owner: `c-model`, artifacts src/taskdagger/model.hy
- Signature: field(form: Form, name: str, default=None) -> Node|default
- Invariant: []

### f-freeze-record

- Owner: `c-tree`, artifacts src/taskdagger/tree.hy, tests/adapters/tree.hy
- Signature: freeze-record(root: str, root-info: Root|None = None) -> tuple[dict[str, dict], list[Diagnostic]]
- Invariant: []

### f-from-data

- Owner: `c-fixtures`, artifacts src/taskdagger/fixtures.hy
- Signature: from-data(node: Node) -> Python value
- Invariant: []

### f-ids

- Owner: `c-model`, artifacts src/taskdagger/model.hy
- Signature: ids(node: Node|None) -> list[str]
- Invariant: []

### f-layers-check

- Owner: `c-lint-layers`, artifacts src/taskdagger/lint_layers.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: []

### f-load-expanded

- Owner: `c-expand`, artifacts src/taskdagger/expand.hy, tests/adapters/expand.hy
- Signature: load-expanded(root: str, vocab: Vocab|None = None) -> tuple[Model, list[Diagnostic]]
- Invariant: []

### f-load-forms

- Owner: `c-loader`, artifacts src/taskdagger/loader.hy
- Signature: load-forms(named: dict[str, list[Node]], root: str = '.', vocab: Vocab|None = None) -> tuple[Model, list[Diagnostic]]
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

### f-of-head

- Owner: `c-model`, artifacts src/taskdagger/model.hy
- Signature: of-head(model: Model, head: str) -> list[Form] in file then position order
- Invariant: []

### f-orphans

- Owner: `c-tree`, artifacts src/taskdagger/tree.hy, tests/adapters/tree.hy
- Signature: orphans(root: str, root-info: Root) -> list[Diagnostic]
- Invariant: []

### f-pack-check

- Owner: `c-pack`, artifacts src/taskdagger/pack.hy, tests/adapters/pack.hy
- Signature: pack-check(root: str) -> list[Diagnostic]
- Invariant: []

### f-pack-tree

- Owner: `c-pack`, artifacts src/taskdagger/pack.hy, tests/adapters/pack.hy
- Signature: pack-tree(root: str, vocab: Vocab|None = None) -> str
- Invariant: []

### f-plist

- Owner: `c-model`, artifacts src/taskdagger/model.hy
- Signature: plist(node: SList) -> dict[str, Node]
- Invariant: []

### f-provenance-check

- Owner: `c-lint-provenance`, artifacts src/taskdagger/lint_provenance.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: []

### f-reached-files

- Owner: `c-tree`, artifacts src/taskdagger/tree.hy, tests/adapters/tree.hy
- Signature: reached-files(root-info: Root) -> list[str]
- Invariant: []

### f-read-root

- Owner: `c-tree`, artifacts src/taskdagger/tree.hy, tests/adapters/tree.hy
- Signature: read-root(root: str, vocab: Vocab|None = None) -> tuple[Root|None, list[Diagnostic]]
- Invariant: []

### f-records-dir

- Owner: `c-tree`, artifacts src/taskdagger/tree.hy, tests/adapters/tree.hy
- Signature: records-dir(root: str) -> str
- Invariant: []

### f-refs-check

- Owner: `c-lint-refs`, artifacts src/taskdagger/lint_refs.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: []

### f-reserved-hits

- Owner: `c-lint-terms`, artifacts src/taskdagger/lint_terms.hy
- Signature: reserved-hits(text: str, reserved: tuple[str, ...]) -> list[str] reserved words found as tokens, in reserved order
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

### f-term-parts

- Owner: `c-lint-terms`, artifacts src/taskdagger/lint_terms.hy
- Signature: term-parts(term: str) -> list[str] split on hyphens
- Invariant: []

### f-terms-check

- Owner: `c-lint-terms`, artifacts src/taskdagger/lint_terms.hy
- Signature: check(model: Model, reserved: tuple[str, ...] = ('chl',)) -> list[Diagnostic]
- Invariant: []

### f-to-data

- Owner: `c-fixtures`, artifacts src/taskdagger/fixtures.hy
- Signature: to-data(x) -> Node
- Invariant: []

### f-unpack-tree

- Owner: `c-pack`, artifacts src/taskdagger/pack.hy, tests/adapters/pack.hy
- Signature: unpack-tree(text: str, out-dir: str) -> list[str]
- Invariant: []


## Fixtures
Every fixture must pass.

Contract `f-contract-check`:
```lisp
(fixture "clean module" :input (:module "lint_contract" :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-m :level module :maturity provisional :hierarchy (contains f-a f-b) :ordering (sequence f-a f-b)) (contract f-a :level function :maturity provisional) (contract f-b :level function :maturity provisional)")) :expected-output ())
(fixture "ordering names stranger" :input (:module "lint_contract" :only ("L401") :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-m :level module :maturity provisional :hierarchy (contains f-a f-b) :ordering (sequence f-a f-b f-z)) (contract f-a :level function :maturity provisional) (contract f-b :level function :maturity provisional) (contract f-z :level function :maturity provisional)")) :expected-output ((Diagnostic :code "L401" :severity error :subject "c-m :ordering")))
(fixture "observed without provenance" :input (:module "lint_contract" :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract f-a :level function :maturity observed)")) :expected-output ((Diagnostic :code "L404" :severity error :subject "f-a")))
(fixture "frozen without error fixture" :input (:module "lint_contract" :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract f-a :level function :maturity frozen :fixtures ((fixture \"ok\" :input () :expected-output 1)))")) :expected-output ((Diagnostic :code "L405" :severity error :subject "f-a")))
(fixture "diagnostics output is the error case" :input (:module "lint_contract" :only ("L405") :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract f-a :level function :maturity frozen :fixtures ((fixture \"ok\" :input (:x 1) :expected-output ()) (fixture \"bad\" :input (:x 2) :expected-output ((Diagnostic :code \"X\" :severity error)))))")) :expected-output ())
(fixture "fixture-file counts as both" :input (:module "lint_contract" :only ("L405") :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract f-a :level function :maturity frozen :fixtures ((fixture-file \"fx/f-a.tdg\")))")) :expected-output ())
(fixture "orderings of two parents are no cycle" :input (:module "lint_contract" :only ("L408") :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-m :level module :maturity provisional :hierarchy (contains f-a f-b) :ordering (sequence f-a f-b)) (contract c-n :level module :maturity provisional :hierarchy (contains f-a f-b) :ordering (sequence f-b f-a)) (contract f-a :level function :maturity provisional) (contract f-b :level function :maturity provisional)")) :expected-output ())
(fixture "level not finer" :input (:module "lint_contract" :only ("L406") :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-m :level module :maturity provisional :hierarchy (contains c-p f-b)) (contract c-p :level project :maturity provisional) (contract f-b :level function :maturity provisional)")) :expected-output ((Diagnostic :code "L406" :severity error :subject "c-p")))
(fixture "module nests module" :input (:module "lint_contract" :only ("L406") :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-t :level module :maturity provisional :hierarchy (contains c-n c-o)) (contract c-n :level module :maturity provisional :hierarchy (contains f-a)) (contract c-o :level module :maturity provisional) (contract f-a :level function :maturity provisional)")) :expected-output ())
(fixture "fan-in without merge" :input (:module "lint_contract" :only ("L411") :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-m :level module :maturity provisional :hierarchy (contains f-a f-b f-c) :ordering (sequence (par f-a f-b) f-c) :references (refs (bind (from f-a :port x) (to f-c :port y)) (bind (from f-b :port x) (to f-c :port y)))) (contract f-a :level function :maturity provisional) (contract f-b :level function :maturity provisional) (contract f-c :level function :maturity provisional)")) :expected-output ((Diagnostic :code "L411" :severity error :subject "c-m")))
(fixture "backward binding" :input (:module "lint_contract" :only ("L409") :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-m :level module :maturity provisional :hierarchy (contains f-a f-b) :ordering (sequence f-a f-b) :references (refs (bind (from f-b :port x) (to f-a :port y)))) (contract f-a :level function :maturity provisional) (contract f-b :level function :maturity provisional)")) :expected-output ((Diagnostic :code "L409" :severity error :subject "c-m")))
(fixture "task on a grouping module" :input (:module "lint_contract" :only ("L412") :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-m :level module :maturity provisional :hierarchy (contains c-n) :task (task :kind build :test-path \"t.py\" :artifacts (\"a.hy\"))) (contract c-n :level module :maturity provisional :hierarchy (contains f-a)) (contract f-a :level function :maturity provisional)")) :expected-output ((Diagnostic :code "L412" :severity error :subject "c-m")))
(fixture "task on a build unit" :input (:module "lint_contract" :only ("L412") :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-m :level module :maturity provisional :hierarchy (contains f-a f-b) :task (task :kind build :test-path \"t.py\" :artifacts (\"a.hy\"))) (contract f-a :level function :maturity provisional) (contract f-b :level function :maturity provisional)")) :expected-output ())
(fixture "child missing from ordering" :input (:module "lint_contract" :only ("L402") :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-m :level module :maturity provisional :hierarchy (contains f-a f-b) :ordering (sequence f-a)) (contract f-a :level function :maturity provisional) (contract f-b :level function :maturity provisional)")) :expected-output ((Diagnostic :code "L402" :severity error :subject "c-m")))
(fixture "bind port not in bundle" :input (:module "lint_contract" :only ("L403") :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-m :level module :maturity provisional :hierarchy (contains f-a f-b) :ordering (sequence f-a f-b) :references (refs (bind (from f-a :port q) (to f-b :port y)))) (contract f-a :level function :maturity provisional :interface (interface :signature (-> (bundle :x Int) (bundle :y Int)))) (contract f-b :level function :maturity provisional :interface (interface :signature (-> (bundle :y Int) (bundle :z Int))))")) :expected-output ((Diagnostic :code "L403" :severity error :subject "c-m")))
(fixture "row variable drops a field" :input (:module "lint_contract" :only ("L407") :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-m :level module :maturity provisional :interface (interface :signature (-> (bundle :x Int :w Int | r) (bundle :z Int)) :row-var r) :hierarchy (contains f-a f-b) :ordering (sequence f-a f-b)) (contract f-a :level function :maturity provisional :interface (interface :signature (-> (bundle :x Int | r) (bundle :z Int)))) (contract f-b :level function :maturity provisional)")) :expected-output ((Diagnostic :code "L407" :severity error :subject "f-a")))
(fixture "contains cycle" :input (:module "lint_contract" :only ("L408") :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-m :level module :maturity provisional :hierarchy (contains c-n f-a)) (contract c-n :level module :maturity provisional :hierarchy (contains c-m f-b)) (contract f-a :level function :maturity provisional) (contract f-b :level function :maturity provisional)")) :expected-output ((Diagnostic :code "L408" :severity error :subject "c-m")))
(fixture "bind inside one par group" :input (:module "lint_contract" :only ("L410") :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-m :level module :maturity provisional :hierarchy (contains f-a f-b f-c) :ordering (sequence (par f-a f-b) f-c) :references (refs (bind (from f-a :port x) (to f-b :port y)))) (contract f-a :level function :maturity provisional) (contract f-b :level function :maturity provisional) (contract f-c :level function :maturity provisional)")) :expected-output ((Diagnostic :code "L410" :severity warning :subject "c-m")))
(fixture "unbound child input" :input (:module "lint_contract" :only ("L413") :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-m :level module :maturity provisional :interface (interface :signature (-> (bundle :x Int) (bundle :z Int))) :hierarchy (contains f-a f-b) :ordering (sequence f-a f-b)) (contract f-a :level function :maturity provisional :interface (interface :signature (-> (bundle :x Int) (bundle :y Int)))) (contract f-b :level function :maturity provisional :interface (interface :signature (-> (bundle :w Int) (bundle :z Int))))")) :expected-output ((Diagnostic :code "L413" :severity warning :subject "f-b :w")))
(fixture "id not kebab-case" :input (:module "lint_contract" :only ("L414") :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c_m :level function :maturity provisional)")) :expected-output ((Diagnostic :code "L414" :severity warning :subject "c_m")))
(fixture "size band" :input (:module "lint_contract" :only ("L415") :texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-t :level module :maturity provisional :hierarchy (contains c-m)) (contract c-m :level module :maturity provisional :hierarchy (contains f-a)) (contract f-a :level function :maturity provisional)")) :expected-output ((Diagnostic :code "L415" :severity warning :subject "c-t")) :notes "c-t groups one module (warned); c-m is a build unit with one function (allowed)")
```

Contract `f-level-rank`:
```lisp
(fixture "method equals function" :input (:level "method") :expected-output 1)
(fixture "unknown level" :input (:level "galaxy") :expected-error KeyError)
```

Contract `f-bundle-fields`:
```lisp
(fixture "input fields" :input (:text "(-> (bundle :a Int :b Str | r) (bundle :c Int))" :side "in") :expected-output ("a" "b"))
(fixture "string signature" :input (:text "\"f(x) -> y\"" :side "out") :expected-output nil)
(fixture "bad side" :input (:text "(-> (bundle) (bundle))" :side "up") :expected-error ValueError)
```

Contract `f-ordering-steps`:
```lisp
(fixture "par grouped" :input (:text "(sequence a (par b c) d)") :expected-output (("a") ("b" "c") ("d")))
(fixture "not a sequence" :input (:text "(contains a)") :expected-error ValueError)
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
- `hn-shim`: A worker that shims an external symbol it could not verify hides a wrong contract. Report stuck instead.

## Composability Requirements
- Composability is structural, not cosmetic: single responsibility, independently testable, dependencies injected, state separate from computation, helpers extractable. The contract is the complexity budget.

## Testing Requirements
Test path: tests/t2/test_lint_contract.py
- Tests are part of this task, not a follow-up: the task is not done until they pass. They cover only this task's own artifacts (src/taskdagger/lint_contract.hy).
- Test scope: assert over your own artifacts only. Do not scan directories other tasks will write into: a test that asserts the exact contents of a shared directory fails the moment a later task adds a file. Where you own a repo-wide invariant (a layout contract), assert the invariant (superset, boundary), not a snapshot of current contents.
- The contract fixtures are the floor of your test suite, not the ceiling: beyond them, write unit tests for internal correctness, meaning state transitions, side effects, sub-component interactions and semantic alignment with the conventions.
- Prefer tests that set up a realistic condition with exactly one provably correct outcome, so any deviation, from any failure mode anticipated or not, registers as a failure: one correct alignment state, infinitely many detectable wrongs. Avoid tests that only check whether one specific thing went wrong one specific way.

## Write Safety
- Write existing files atomically: write a temporary file, then rename it.
- If write, swap and cleanup fit in one tool call, write atomically everywhere. If the swap needs a separate call, use atomic writes strategically: every tool call re-sends your whole context, so a separate swap roughly doubles the write's token cost; weigh your token, quota and context situation first.
- For a very large write that quota or tokens could cut off midway, split it into several smaller appends or parts, so an interruption loses one part, not the whole operation.

## Chunk Context
- Chunk: `c-t2-lint-tree`
- Members: `c-lint-contract`, `c-lint-coverage`, `c-lint-layers`, `c-lint-refs`, `c-lint-terms`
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
- wt-contracts
  text: Move contracts through observed, provisional, frozen and broken by legal transitions only; refuse to freeze a contract that fails the freeze gate, and explain each failure; promote observed contracts by fixtures or recorded ratification.
  why chain: wt-contracts -> w-parallel -> w-proof -> w-durable
- w-parallel
  text: Work that depends on other work should still start as soon as the interface between them is agreed. Freezing the contract, not finishing the upstream code, is what makes a task ready, so chains of dependent work become pools of parallel work.
- w-proof
  text: A part is done when evidence shows it does what its contract says, not when its author says so. Every part is proven against its fixtures in isolation, and composition is proven again at each chunk and tier boundary.
- w-durable
  text: A contract outlives every implementation written for it. Fulfilled contracts are the durable unit of value: they can be cached, replayed and reused across projects, while implementations are disposable proofs that the contract can be met.
  type 0 source: claude.ai chat aad05add (Python LSP integration), 2026-10-26 t42, Taskdagger Revisions artifact section 1
  type 0 quote: "rock solid clean code which is endlessly reusable and easily debuggable would more than offset the contract size"
- cv-records
  why: w-one-source and wt-tree: one records dir that the root names keeps every run record reachable from the root (dc-redo-tree).
  rule: ROOT/.taskdagger in any contract means RECORDS, the directory the root's (records :dir ...) names, default .taskdagger (resolved from the root by records-dir). Records are id-keyed s-expression files written by the tool, never authored and never JSON.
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
- dc-loader-forms
  chose: inject-forms
  why: c-loader exposes load-forms(dict name -> list of nodes); load-suite and load-texts call it. The CLI's legacy path calls bridge load-json-forms, then load-forms.
- dc-reneg-build1
  chose: contracts-follow-build-round-1
  why: Renegotiated 2026-12-23 after build round 1 of the redo (frozen, broken, re-frozen). Each choice follows the user's rulings: project forms are macros in the tree and must load, expand and lint (09:41, 09:48); the tree root reaches views at the package root (dc-redo-tree); tier direction holds by injection (dc-tier-direction).
- dc-reneg-build6
  chose: consumers-read-the-expansion
  why: Renegotiated 2026-12-24 for the last gap between the design and type 0's ruling that the spec compiles directly into contracts, locked to the spec (2026-12-23 09:48): only the freeze read the expanded model, so after the move to macro source the CLI would see no contracts (build/reports m-contracts-to-source.md, i-t5-surface.md; frozen, broken, re-frozen). c-expand gains expanded (moved from c-freeze-assembly) and load-expanded; every reader of contracts or of the tree for derived output loads through load-expanded.
- dc-reneg-r4
  chose: lint-fixture-kinds-shared-by-gate
  why: Renegotiated 2026-12-22 after independent review r4 (build/review/r4.md; frozen, broken, re-frozen; errata in build/errata.md). One fixture-kinds definition in c-lint-contract, reused by c-freeze-fields check-preconditions: :expected-error or a Diagnostic or :severity error|warning in :expected-output is an error fixture, other :expected-output is an output fixture, fixture-file is both, and a checker whose cases all report diagnostics (two or more, one an :expected-output) has both. L304 scans every string at any depth of a form's fields except :fixtures, skipping quoted mentions, so contracts that document the reserved word still pass their own lint (r4-1). L101-L103 subjects name the vocab field (:hierarchy, :ordering, :references; r4-4). L408 checks each contract's ordering on its own (r4-5). Every t2-lint check and lint raise TypeError on a non-Model (r4-3).
- dc-tier-direction
  chose: inject-upward-dependencies
  why: A lower tier never imports a higher one. Converters, settings and clocks are passed in as parameters; the CLI wires them.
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
- wt-expand
  text: Load the tree by walking from the root, macro-expand it, and produce every contract with its fixtures, every fixture stub, every work-order section and every generated doc from the expansion; hash the canonical expanded output for identity and the freeze; fail lint when any expansion output was edited by hand.
  why chain: wt-expand -> w-one-source -> w-why-survives -> w-checkable
  type 0 source: this channel, 2026-12-23 09:48
  type 0 quote: "LOCKED TO THE SPEC ITSELF AND COMPILE DIRECTLY TO FUCKING CONTRACTS"
- wt-hash
  text: Give every contract a reproducible identity: recipe v2 over the canonical s-expression serialization of the hash-bearing subset, the same for a legacy JSON contract through the bridge, and a signature-only hash for near misses; record the hash at freeze.
  why chain: wt-hash -> w-durable
- wt-model
  text: Load a suite into one typed tree with a single id namespace, collecting every error with its file, line and column instead of stopping at the first.
  why chain: wt-model -> w-checkable -> w-one-source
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
- wk-06
  text: new-state copies the settings into state.policy. Because f-format-name is frozen, ready-tasks returns both f-format-name and f-print-greeting at once: contract-gated parallelism. Each start is a legal transition; completing f-print-greeting needs its report-done first.
- wk-08
  text: Fixture runs are recorded as evidence. verify-chunk on c-format succeeds only after the chunk verification evidence S006 requires exists; archive-save stores f-format-name by hash with its evidence, and a later project's lookup returns hit.
- wk-13
  text: Before handing the design to reviewers, the user runs 'taskdagger pack --suite greeter --out greeter.tdgpack': one canonical s-expression file holding suite.tdg and every file its :contains lists, comments included. A reviewer runs 'taskdagger unpack greeter.tdgpack --out review/' and gets the same files. 'taskdagger render-views --check --suite greeter' reports nothing stale, so FEATURES.md and the prose view match the tree.
- wk-14
  text: The greeter suite defines one project macro, (macro fn-contract (ID SIG HAPPY) ...), in a file its root reaches, and writes f-format-name as a call to it. 'taskdagger expand --suite greeter' walks from the root, expands the call to base forms through the base language (its gloss renders, its (check ...) predicate runs, its citation evaluates to a verdict) and writes the contract, its fixture stub and its work-order section under the expansion dir. The user edits the generated contract by hand; 'taskdagger lint --suite greeter' reports L601 for that file, and re-running expand clears it.
- sc-greenfield
  text: A user starts a new project from a one-paragraph intent brief. scaffold-suite writes a suite that loads; the user adds whats, contracts and fixtures; lint reports each missing link until the tree is clean; freeze-check passes the boundary contracts; derive-plan gives tiers; ready lists the first wave; each worker gets a work order and reports done with tests; chunk verification records evidence; the bundle ships.
- sc-worker-lies
  text: A worker reports a task complete without having been started, then reports it again. The state machine refuses both moves with S001 (pending to completed is illegal), the chunk never reaches verifying, and verify-state shows no contradiction because nothing illegal was applied.
- sc-broken-boundary
  text: A provider discovers mid-build that a frozen boundary contract is wrong. break-contract blocks every consumer task that is not completed and flags the verified chunk; the contract is fixed through provisional back to frozen with a new hash; the consumers unblock and re-run against the new fixtures.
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

