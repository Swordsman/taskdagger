# Work Order: c-freeze-fields

Generated: suite 63a295f467619c3b

## Contract Hash
Full: e6e1d2e20ab89021dc6fe1a7a53b461a810031083842a97e92fe2a030bc46d6d
Short: e6e1d2e20ab89021
Archive: not consulted; build from scratch.

## Task
- ID: `c-freeze-fields`
- Kind: build
- Description: Freeze checks on a contract's own shape: preconditions, fixture form, cross-references, field backing, filter subsets and bound ports. Never executes project code.
- Artifacts: src/taskdagger/freeze_fields.hy
- Yours to create or modify: src/taskdagger/freeze_fields.hy, tests/t2/test_freeze_fields.py
- Chunk: `c-t2-contracts`

## Acceptance Criteria
Run every command from the project folder, the folder that holds design/.
1. Every fixture passes: `taskdagger --suite design contract-validate ID` reports every fixture ok for each of f-check-preconditions, f-check-fixture-form, f-check-cross-ref, f-check-field-backing, f-check-filter, f-check-ports.
2. The tests at tests/t2/test_freeze_fields.py pass, run with the test command the Semantic Conventions give; they include every fixture above plus tests of your own.
3. You do not edit design/: `taskdagger --suite design expand --check` and `taskdagger --suite design lint` still report no errors.
4. Your code uses only the contracts listed under Dependency Contracts and Referenced Contracts, the standard library and what the Semantic Conventions allow.
5. You create or modify only the paths listed as yours under Task.

## Mode
validated: every fixture of the contracts above must pass before you report done.

## Contract
Frozen. Implement exactly these; they are the whole specification.

```lisp
(contract c-freeze-fields
  :level module
  :maturity frozen
  :for (wt-contracts)
  :covers ("F-contracts-02" "F-contracts-03"
            "F-contracts-04"
            "F-contracts-06"
            "F-contracts-07"
            "F-contracts-08"
            "F-contracts-11"
            "F-contracts-26")
  :interface (interface
               :description "Freeze checks on a contract's own shape: preconditions, fixture form, cross-references, field backing, filter subsets and bound ports. Never executes project code."
               :signature "check-NAME(model: Model, contract: Form) -> list[Diagnostic]; field-set(contract: Form) -> list[str]|None (public, reused by c-freeze-assembly)"
               :invariants ("Works on the typed model, so legacy JSON contracts converted to forms and native .tdg contracts are checked identically (BG-011)." "Invariant phrases the checks read (exact, case-sensitive, whole invariant string): 'identical to ID', 'identical to ID minus F1 F2 ...', 'requires field F', 'transient F', 'passes filter ID', 'accepts F1 F2 ...'. Other invariants are free text."
                             "Field set of a contract = the keywords of the OUT bundle of an (-> IN OUT) signature, or of a bare (bundle ...) signature; a row variable adds no named field (F-contracts-26). A string signature has no field set."
                             "A field-set check emits C209 info (and skips its field diff) only when the signature is a string and it has a phrase or bind to examine."
                             "Codes: C201 no signature, C202 no description, C203 no side-effects, C204 no output fixture, C205 no error fixture (both judged by c-lint-contract fixture-kinds, dc-reneg-r4, the same definition as L405), C206 not freezable from current maturity (only frozen is: a broken contract freezes again after renegotiation, which freeze-contract performs as the v2 broken -> provisional step, dc-fix6-A), C209 field checks skipped (string signature), C210 cross-reference target unknown, C211 field differs from the identical-to target and is not excluded, C230 required field not in field set, C240 fixture input not a keyword plist (a (json TEXT) input, the legacy bridge's carrier of a legacy JSON value, is accepted only when the injected legacy-object? predicate holds for it: check-fixture-form(model, contract, legacy-object?=None) takes the predicate from its caller, who passes the bridge's legacy-object? when checking bridged contracts (dc-tier-direction, dc-json-ban); with no predicate every (json ...) input is C240, since native suites carry no JSON; freeze checks read no JSON themselves), C241 fixture has both or neither expected-output and expected-error, C242 expected-error not Sym or (Sym Str), C250 filter target declares no accepts set, C251 produced field outside the accept set, C255 bound port not in the bundle."
                             "Subjects: 'ID' for whole-contract findings, 'ID :field' for a field, 'ID fixture LABEL' for a fixture."
                             "check-ports reuses c-lint-contract bundle-fields; L403 stays the lint-side port check and C255 is its gate mapping."
                             "Unknown contract id raises KeyError; a non-contract id raises TypeError.")
               :side-effects (none))
  :hierarchy (contains f-check-preconditions
               f-check-fixture-form
               f-check-cross-ref
               f-check-field-backing
               f-check-filter
               f-check-ports)
  :task (task
          :kind build
          :test-path "tests/t2/test_freeze_fields.py"
          :artifacts ("src/taskdagger/freeze_fields.hy")))
(contract f-check-preconditions
  :level function
  :maturity frozen
  :interface (interface
               :signature "check-preconditions(model: Model, contract: Form) -> list[Diagnostic]  ; C201-C206"
               :side-effects (none)
               :entry "tests.adapters.freeze_fields:freeze-check-text")
  :fixtures ((fixture "complete contract" :input (:check "check-preconditions" :id "c-a" :text "(contract c-a :level function :maturity provisional :interface (interface :description \"d\" :signature \"f() -> int\" :side-effects (none)) :fixtures ((fixture \"h\" :input () :expected-output 1) (fixture \"e\" :input (:x 1) :expected-error ValueError)))") :expected-output ()) (fixture "bare contract"
                                                                                                                                                                                                                                                                                                                                                                                         :input (:check "check-preconditions"
                                                                                                                                                                                                                                                                                                                                                                                                  :id "c-a"
                                                                                                                                                                                                                                                                                                                                                                                                  :text "(contract c-a :level function :maturity provisional)")
                                                                                                                                                                                                                                                                                                                                                                                         :expected-output ((Diagnostic :code "C201" :severity error :subject "c-a :signature") (Diagnostic
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                 :code "C202"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                 :severity error
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                 :subject "c-a :description")
                                                                                                                                                                                                                                                                                                                                                                                                            (Diagnostic
                                                                                                                                                                                                                                                                                                                                                                                                              :code "C203"
                                                                                                                                                                                                                                                                                                                                                                                                              :severity error
                                                                                                                                                                                                                                                                                                                                                                                                              :subject "c-a :side-effects")
                                                                                                                                                                                                                                                                                                                                                                                                            (Diagnostic
                                                                                                                                                                                                                                                                                                                                                                                                              :code "C204"
                                                                                                                                                                                                                                                                                                                                                                                                              :severity error
                                                                                                                                                                                                                                                                                                                                                                                                              :subject "c-a")
                                                                                                                                                                                                                                                                                                                                                                                                            (Diagnostic
                                                                                                                                                                                                                                                                                                                                                                                                              :code "C205"
                                                                                                                                                                                                                                                                                                                                                                                                              :severity error
                                                                                                                                                                                                                                                                                                                                                                                                              :subject "c-a")))
              (fixture "diagnostics output is the error case"
                :input (:check "check-preconditions"
                         :id "c-a"
                         :text "(contract c-a :level function :maturity provisional :interface (interface :description \"d\" :signature \"f()\" :side-effects (none)) :fixtures ((fixture \"ok\" :input (:x 1) :expected-output ()) (fixture \"bad\" :input (:x 2) :expected-output ((Diagnostic :code \"X\" :severity error)))))")
                :expected-output ())
              (fixture "fixture-file counts as both"
                :input (:check "check-preconditions"
                         :id "c-a"
                         :text "(contract c-a :level function :maturity provisional :interface (interface :description \"d\" :signature \"f()\" :side-effects (none)) :fixtures ((fixture-file \"fx/c-a.tdg\")))")
                :expected-output ())
              (fixture "already frozen"
                :input (:check "check-preconditions"
                         :id "c-a"
                         :text "(contract c-a :level function :maturity frozen :interface (interface :description \"d\" :signature \"f\" :side-effects (none)) :fixtures ((fixture \"h\" :input () :expected-output 1) (fixture \"e\" :input () :expected-error E)))")
                :expected-output ((Diagnostic :code "C206" :severity error :subject "c-a")))
              (fixture "unknown id"
                :input (:check "check-preconditions"
                         :id "c-z"
                         :text "(contract c-a :level function :maturity provisional)")
                :expected-error KeyError)))
(contract f-check-fixture-form
  :level function
  :maturity frozen
  :interface (interface
               :signature "check-fixture-form(model: Model, contract: Form) -> list[Diagnostic]  ; structural only, never executes (C240-C242)"
               :side-effects (none)
               :entry "tests.adapters.freeze_fields:freeze-check-text")
  :fixtures ((fixture "well formed" :input (:check "check-fixture-form" :id "c-a" :text "(contract c-a :level function :maturity provisional :fixtures ((fixture \"h\" :input (:x 1) :expected-output 2) (fixture \"e\" :input () :expected-error (IOError \"X1\"))))") :expected-output ()) (fixture "malformed fixtures"
                                                                                                                                                                                                                                                                                               :input (:check "check-fixture-form"
                                                                                                                                                                                                                                                                                                        :id "c-a"
                                                                                                                                                                                                                                                                                                        :text "(contract c-a :level function :maturity provisional :fixtures ((fixture \"odd\" :input (:x) :expected-output 1) (fixture \"both\" :input () :expected-output 1 :expected-error E) (fixture \"err\" :input () :expected-error \"stderr TS2322\")))")
                                                                                                                                                                                                                                                                                               :expected-output ((Diagnostic :code "C240" :severity error :subject "c-a fixture odd") (Diagnostic
                                                                                                                                                                                                                                                                                                                                                                                        :code "C241"
                                                                                                                                                                                                                                                                                                                                                                                        :severity error
                                                                                                                                                                                                                                                                                                                                                                                        :subject "c-a fixture both")
                                                                                                                                                                                                                                                                                                                  (Diagnostic
                                                                                                                                                                                                                                                                                                                    :code "C242"
                                                                                                                                                                                                                                                                                                                    :severity error
                                                                                                                                                                                                                                                                                                                    :subject "c-a fixture err")))
              (fixture "legacy json object input"
                :input (:check "check-fixture-form"
                         :id "c-a"
                         :legacy true
                         :text "(contract c-a :level function :maturity provisional :fixtures ((fixture \"j\" :input (json \"{\\\"x\\\": 1}\") :expected-output 2) (fixture \"arr\" :input (json \"[1]\") :expected-output 2)))")
                :expected-output ((Diagnostic :code "C240" :severity error :subject "c-a fixture arr"))
                :notes "with :legacy the adapter injects a stand-in for the bridge's legacy-object? (true for a (json TEXT) whose TEXT starts with an open brace); an object passes, a JSON array is still C240")
              (fixture "json input without the bridge refused"
                :input (:check "check-fixture-form"
                         :id "c-a"
                         :text "(contract c-a :level function :maturity provisional :fixtures ((fixture \"j\" :input (json \"{\\\"x\\\": 1}\") :expected-output 2)))")
                :expected-output ((Diagnostic :code "C240" :severity error :subject "c-a fixture j"))
                :notes "no predicate injected: a native suite carries no JSON (dc-json-ban)")
              (fixture "unknown id"
                :input (:check "check-fixture-form"
                         :id "c-z"
                         :text "(contract c-a :level function :maturity provisional)")
                :expected-error KeyError)))
(contract f-check-cross-ref
  :level function
  :maturity frozen
  :interface (interface
               :signature "check-cross-ref(model: Model, contract: Form) -> list[Diagnostic]  ; C209 C210 C211"
               :side-effects (none)
               :entry "tests.adapters.freeze_fields:freeze-check-text")
  :fixtures ((fixture "minus clause accounts for the gap" :input (:check "check-cross-ref" :id "c-read" :text "(contract c-get :level function :maturity frozen :interface (interface :signature (-> (bundle :path Str) (bundle :path Str :body Str :title Str :backlinks List)))) (contract c-read :level function :maturity provisional :interface (interface :signature (-> (bundle :path Str) (bundle :path Str :body Str :title Str)) :invariants (\"identical to c-get minus backlinks\")))") :expected-output ()) (fixture "Dragonglass defect 1: title missing"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                           :input (:check "check-cross-ref"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    :id "c-read"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    :text "(contract c-get :level function :maturity frozen :interface (interface :signature (-> (bundle :path Str) (bundle :path Str :body Str :title Str :backlinks List)))) (contract c-read :level function :maturity provisional :interface (interface :signature (-> (bundle :path Str) (bundle :path Str :body Str)) :invariants (\"identical to c-get minus backlinks\")))")
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                           :expected-output ((Diagnostic :code "C211" :severity error :subject "c-read :title")))
              (fixture "target unknown"
                :input (:check "check-cross-ref"
                         :id "c-read"
                         :text "(contract c-read :level function :maturity provisional :interface (interface :signature (bundle :a Str) :invariants (\"identical to c-nope\")))")
                :expected-output ((Diagnostic :code "C210" :severity error :subject "c-read c-nope")))
              (fixture "regression BG-011 string signature still checked for target"
                :notes "v2 skipped the check for the orchestrator shape; here a string signature skips only the field diff"
                :input (:check "check-cross-ref"
                         :id "c-read"
                         :text "(contract c-read :level function :maturity provisional :interface (interface :signature \"read()\" :invariants (\"identical to c-nope\")))")
                :expected-output ((Diagnostic :code "C209" :severity info :subject "c-read :signature") (Diagnostic
                                                                                                          :code "C210"
                                                                                                          :severity error
                                                                                                          :subject "c-read c-nope")))
              (fixture "not a contract"
                :input (:check "check-cross-ref" :id "w1" :text "(why w1 :term t :text \"x\")")
                :expected-error TypeError)))
(contract f-check-field-backing
  :level function
  :maturity frozen
  :interface (interface
               :signature "check-field-backing(model: Model, contract: Form) -> list[Diagnostic]  ; C209 C230"
               :side-effects (none)
               :entry "tests.adapters.freeze_fields:freeze-check-text")
  :fixtures ((fixture "Dragonglass defect 3: raw-frontmatter has nowhere to live" :input (:check "check-field-backing" :id "c-note" :text "(contract c-note :level class :type schema :maturity provisional :interface (interface :signature (bundle :path Str :body Str | rest) :invariants (\"requires field raw-frontmatter\")))") :expected-output ((Diagnostic :code "C230" :severity error :subject "c-note :raw-frontmatter")) :notes "the row variable rest does not back the field") (fixture "backed"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                :input (:check "check-field-backing"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                         :id "c-note"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                         :text "(contract c-note :level class :type schema :maturity provisional :interface (interface :signature (bundle :path Str :raw-frontmatter Str) :invariants (\"requires field raw-frontmatter\")))")
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                :expected-output ())
              (fixture "not a contract"
                :input (:check "check-field-backing" :id "w1" :text "(why w1 :term t :text \"x\")")
                :expected-error TypeError)))
(contract f-check-filter
  :level function
  :maturity frozen
  :interface (interface
               :signature "check-filter(model: Model, contract: Form) -> list[Diagnostic]  ; producer field set must be a subset of the filter's accepts set (C250 C251)"
               :side-effects (none)
               :entry "tests.adapters.freeze_fields:freeze-check-text")
  :fixtures ((fixture "dg-005 data-href stripped" :input (:check "check-filter" :id "c-link" :text "(contract c-san :level function :maturity frozen :interface (interface :signature \"sanitize(html)\" :invariants (\"accepts class id title lang dir\"))) (contract c-link :level function :maturity provisional :interface (interface :signature (bundle :class Str :data-href Str) :invariants (\"passes filter c-san\")))") :expected-output ((Diagnostic :code "C251" :severity error :subject "c-link :data-href"))) (fixture "filter without accepts set"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                               :input (:check "check-filter"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                        :id "c-link"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                        :text "(contract c-san :level function :maturity frozen :interface (interface :signature \"sanitize(html)\")) (contract c-link :level function :maturity provisional :interface (interface :signature (bundle :class Str) :invariants (\"passes filter c-san\")))")
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                               :expected-output ((Diagnostic :code "C250" :severity error :subject "c-link c-san")))
              (fixture "subset passes"
                :input (:check "check-filter"
                         :id "c-link"
                         :text "(contract c-san :level function :maturity frozen :interface (interface :signature \"s\" :invariants (\"accepts class id\"))) (contract c-link :level function :maturity provisional :interface (interface :signature (bundle :class Str) :invariants (\"passes filter c-san\")))")
                :expected-output ())
              (fixture "not a contract"
                :input (:check "check-filter" :id "w1" :text "(why w1 :term t :text \"x\")")
                :expected-error TypeError)))
(contract f-check-ports
  :level function
  :maturity frozen
  :interface (interface
               :signature "check-ports(model: Model, contract: Form) -> list[Diagnostic]  ; every bind naming this contract: a from port must be in its OUT field set, a to port in its IN field set (C255); reuses c-lint-contract bundle-fields"
               :side-effects (none)
               :entry "tests.adapters.freeze_fields:freeze-check-text")
  :fixtures ((fixture "bad port" :input (:check "check-ports" :id "c-a" :text "(contract c-a :level function :maturity provisional :interface (interface :signature (-> (bundle :x Int) (bundle :y Int)))) (contract c-b :level function :maturity provisional :interface (interface :signature (-> (bundle :y Int) (bundle :z Int)))) (contract c-p :level project :maturity provisional :references (refs (bind (from c-a :port q) (to c-b :port y))))") :expected-output ((Diagnostic :code "C255" :severity error :subject "c-a :q"))) (fixture "good port"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                             :input (:check "check-ports"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      :id "c-a"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      :text "(contract c-a :level function :maturity provisional :interface (interface :signature (-> (bundle :x Int) (bundle :y Int)))) (contract c-b :level function :maturity provisional :interface (interface :signature (-> (bundle :y Int) (bundle :z Int)))) (contract c-p :level project :maturity provisional :references (refs (bind (from c-a :port y) (to c-b :port y))))")
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                             :expected-output ())
              (fixture "unknown id"
                :input (:check "check-ports"
                         :id "c-z"
                         :text "(contract c-a :level function :maturity provisional)")
                :expected-error KeyError)))
```

## Dependency Contracts
- `c-lint`: provider task `c-lint`, status frozen
  - artifacts: src/taskdagger/lint.hy
  - signature: lint(model: Model, rules: tuple[str, ...]|None = None, reserved: tuple[str, ...] = ('chl',), load-diagnostics: list[Diagnostic] = (), root: str|None = None, generators: tuple = (), effects: dict|None = None) -> tuple[LintReport, list[Diagnostic]]
  - `f-lint`: lint(model, rules=None, reserved=('chl',), load-diagnostics=(), root=None, generators=(), effects=None) -> tuple[LintReport, list[Diagnostic]]; entry tests.adapters.lint:lint-codes
  - `f-integrity`: integrity(diagnostics: list[Diagnostic], model: Model, load-diagnostics: list[Diagnostic]) -> LintReport; entry tests.adapters.lint:lint-report
- `c-lint-checks`: provider task `c-lint-checks`, status frozen
  - artifacts: src/taskdagger/lint_checks.hy, tests/adapters/lint_checks.hy
  - signature: check(model: Model, effects: dict|None = None) -> list[Diagnostic]; interface-checks(contract: Form) -> list[Node] (public, reused by c-freeze)
  - `f-checks-check`: check(model: Model) -> list[Diagnostic]; entry tests.adapters.lint_checks:check-codes
- `c-lint-contract`: provider task `c-lint-contract`, status frozen
  - artifacts: src/taskdagger/lint_contract.hy
  - signature: check(model: Model) -> list[Diagnostic]
  - `f-contract-check`: check(model: Model) -> list[Diagnostic]; entry tests.adapters.lint_common:check-codes
  - `f-level-rank`: level-rank(level: str) -> int; project 4, module 3, class 2, method 1, function 1; entry taskdagger.lint_contract:level-rank
  - `f-bundle-fields`: bundle-fields(signature: Node, side: 'in'|'out') -> list[str]|None; None when the signature is not (-> (bundle ...) (bundle ...)); the row variable after | is not a field; entry tests.adapters.lint_contract:bundle-fields-text
  - `f-ordering-steps`: ordering-steps(sequence: Node) -> list[list[str]], the ids of each top-level step in order (a par step lists all its ids; seq and gate steps are flattened in order; a gate step contributes its rest items, never its condition); entry tests.adapters.lint_contract:ordering-steps-text
- `c-lint-coverage`: provider task `c-lint-coverage`, status frozen
  - artifacts: src/taskdagger/lint_coverage.hy
  - signature: check(model: Model) -> list[Diagnostic]
  - `f-coverage-check`: check(model: Model) -> list[Diagnostic]; entry tests.adapters.lint_common:check-codes
  - `f-missing-kinds`: missing-kinds(model: Model) -> list[str] scenario kinds with no scenario, in the vocab enum order; entry tests.adapters.lint_coverage:missing-kinds-text
- `c-lint-expansion`: provider task `c-lint-expansion`, status frozen
  - artifacts: src/taskdagger/lint_expansion.hy, tests/adapters/lint_expansion.hy, src/taskdagger/lint_comments.hy, tests/t2/test_lint_comments.py
  - signature: (-> (bundle :root Str :generators Tuple) (bundle :diagnostics DiagList))
  - `f-check-expansion`: check-expansion(root: str, generators: tuple = ()) -> list[Diagnostic]; entry tests.adapters.lint_expansion:check-tmp
  - `f-comments-of`: comments-of(text: str) -> list[tuple[int, str, bool]]; entry taskdagger.lint_comments:comments-of
  - `f-comments-text`: check-text(name: str, text: str) -> list[Diagnostic]; entry taskdagger.lint_comments:check-text
- `c-lint-layers`: provider task `c-lint-layers`, status frozen
  - artifacts: src/taskdagger/lint_layers.hy
  - signature: check(model: Model) -> list[Diagnostic]
  - `f-layers-check`: check(model: Model) -> list[Diagnostic]; entry tests.adapters.lint_common:check-codes
  - `f-unmet-whys`: unmet-whys(model: Model) -> list[str] ids of non-aspirational whys no what serves, in load order; entry tests.adapters.lint_layers:unmet-whys-text
  - `f-phase-of`: phase-of(model: Model, id: str) -> int|None, the effective phase order (own :phase, else nearest container's); entry tests.adapters.lint_layers:phase-of-text
- `c-lint-provenance`: provider task `c-lint-provenance`, status frozen
  - artifacts: src/taskdagger/lint_provenance.hy
  - signature: check(model: Model) -> list[Diagnostic]
  - `f-provenance-check`: check(model: Model) -> list[Diagnostic]; entry tests.adapters.lint_common:check-codes
- `c-lint-refs`: provider task `c-lint-refs`, status frozen
  - artifacts: src/taskdagger/lint_refs.hy
  - signature: check(model: Model) -> list[Diagnostic]
  - `f-refs-check`: check(model: Model) -> list[Diagnostic]; entry tests.adapters.lint_common:check-codes
  - `f-ref-edges`: ref-edges(model: Model) -> list[tuple[str, str, str]] of (source-id, field, target-id) in load order, duplicates kept; entry tests.adapters.lint_refs:ref-edges-text
- `c-lint-rules`: provider task `c-lint-rules`, status frozen
  - artifacts: src/taskdagger/lint_rules.hy
  - signature: check(model: Model) -> list[Diagnostic]
  - `f-rules-check`: check(model: Model) -> list[Diagnostic]; entry tests.adapters.lint_common:check-codes
- `c-lint-terms`: provider task `c-lint-terms`, status frozen
  - artifacts: src/taskdagger/lint_terms.hy
  - signature: check(model: Model, reserved: tuple[str, ...] = ('chl',)) -> list[Diagnostic]
  - `f-terms-check`: check(model: Model, reserved: tuple[str, ...] = ('chl',)) -> list[Diagnostic]; entry tests.adapters.lint_common:check-codes
  - `f-term-parts`: term-parts(term: str) -> list[str] split on hyphens; entry taskdagger.lint_terms:term-parts
  - `f-contains-term`: contains-term?(term: str, other: str) -> bool; true when other's parts are a contiguous run of term's parts and term != other; entry taskdagger.lint_terms:contains-term?
  - `f-reserved-hits`: reserved-hits(text: str, reserved: tuple[str, ...]) -> list[str] reserved words found as tokens, in reserved order; entry taskdagger.lint_terms:reserved-hits
- `i-t2-lint`: provider task `i-t2-lint`, status frozen
  - artifacts: tests/t2/test_lint_integration.py
  - signature: (no signature)

## Referenced Contracts
### c-base

- Owner: `c-base`, artifacts src/taskdagger/base.hy, tests/adapters/base.hy
- Signature: (-> (bundle :macros MacroTable :effects Dict) (bundle :env Env))
- Invariant: BASE-HEADS = the heads the shipped vocab files declare (c-vocab). Each has a base macro of the same name whose expansion is that form's canonical record; c-expand adds the derived parts. A project macro may not take a base head (X003).
- Invariant: (macro NAME (PARAM ...) :doc STR BODY) defines a project macro; base turns it into Hy's defmacro with the same params and body. Macro bodies are ordinary Hy; quasiquote, unquote, brackets and the base helpers (form-of HEAD-STR ARG ...), (sym STR) and (kw STR) are all allowed, and the names true and false are the booleans, as the tree writes them (dc-fix6-A: a check predicate such as (check never :of ID false) evaluates). The canonical grammar binds expanded output only, so the restriction that let the in-house reader read macro text is dropped.
- Invariant: base-env(macros, effects) returns an Env holding the base macros, the project macros and the injected effects as names. Effects are fetch, clock, read-file and two handlers that later tiers provide (dc-tier-direction): match-quote, the citation matcher, and gloss, the gloss renderer. The caller injects all of them; c-base imports no taskdagger module above t1. eval-form(node, env) reads the node's canonical text with Hy and evaluates it in env. base-env injects no other names. Code a project writes in a macro body may import what it likes: that code is the project's own and outside this purity guarantee (no sandbox is claimed).
- Invariant: (cite :url U :file F :quote Q) evaluates to Verdict(verdict, detail) by calling the injected match-quote with the text the injected fetch or read-file returns; verdict is ok, mismatch or unreachable. A claim evaluates to the list of its cites' verdicts. Citations are runnable, never inert text.
- Invariant: (check NAME :of ID PRED) is a runnable predicate: PRED is a Hy expression over the bound names model and node (the form ID names). run-check returns (:name NAME :of ID :held BOOL); a PRED that raises gives Diagnostic X020 (error, subject 'check NAME'). Predicates read; they never write.
- Invariant: A gloss form evaluates to its controlled-English sentence through the injected gloss handler; a gloss verb may be a project macro that expands to base verbs.
- Invariant: BaseError(code): X001 a form evaluated to a value of the wrong kind for its slot (subject = head), X003 a project macro takes a base head (subject = name), X021 a form needs an effect that was not injected (subject = the effect name).
  - `f-base-env`: base-env(macros: MacroTable|None = None, effects: dict|None = None) -> Env; entry tests.adapters.base:env-summary
  - `f-eval-form`: eval-form(node: Node, env: Env) -> Any; entry tests.adapters.base:eval-text
  - `f-run-check`: run-check(check: Node, model: Model, env: Env) -> dict|Diagnostic; entry tests.adapters.base:check-text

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

### f-apply-mode

- Owner: `c-freeze`, artifacts src/taskdagger/freeze.hy
- Signature: apply-mode(diagnostics: list[Diagnostic], mode: 'spec-only'|'validated'|'enforced') -> list[Diagnostic]
- Invariant: []

### f-base-env

- Owner: `c-base`, artifacts src/taskdagger/base.hy, tests/adapters/base.hy
- Signature: base-env(macros: MacroTable|None = None, effects: dict|None = None) -> Env
- Invariant: []

### f-bundle-fields

- Owner: `c-lint-contract`, artifacts src/taskdagger/lint_contract.hy
- Signature: bundle-fields(signature: Node, side: 'in'|'out') -> list[str]|None; None when the signature is not (-> (bundle ...) (bundle ...)); the row variable after | is not a field
- Invariant: []

### f-check-assembly

- Owner: `c-freeze-assembly`, artifacts src/taskdagger/freeze_assembly.hy
- Signature: check-assembly(model: Model) -> list[Diagnostic]  ; whole-suite assembly validators: C296 a consumer 'requires field F' bound downstream of a producer chain whose field sets drop F, C297 'requires field F' where the producer says 'transient F'
- Invariant: []

### f-check-expansion

- Owner: `c-lint-expansion`, artifacts src/taskdagger/lint_expansion.hy, tests/adapters/lint_expansion.hy, src/taskdagger/lint_comments.hy, tests/t2/test_lint_comments.py
- Signature: check-expansion(root: str, generators: tuple = ()) -> list[Diagnostic]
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

### f-comments-of

- Owner: `c-lint-expansion`, artifacts src/taskdagger/lint_expansion.hy, tests/adapters/lint_expansion.hy, src/taskdagger/lint_comments.hy, tests/t2/test_lint_comments.py
- Signature: comments-of(text: str) -> list[tuple[int, str, bool]]
- Invariant: []

### f-comments-text

- Owner: `c-lint-expansion`, artifacts src/taskdagger/lint_expansion.hy, tests/adapters/lint_expansion.hy, src/taskdagger/lint_comments.hy, tests/t2/test_lint_comments.py
- Signature: check-text(name: str, text: str) -> list[Diagnostic]
- Invariant: []

### f-contains-term

- Owner: `c-lint-terms`, artifacts src/taskdagger/lint_terms.hy
- Signature: contains-term?(term: str, other: str) -> bool; true when other's parts are a contiguous run of term's parts and term != other
- Invariant: []

### f-contract-check

- Owner: `c-lint-contract`, artifacts src/taskdagger/lint_contract.hy
- Signature: check(model: Model) -> list[Diagnostic]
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

### f-digest-forms

- Owner: `c-writer`, artifacts src/taskdagger/writer.hy
- Signature: digest-forms(nodes: list[Node]) -> str  = sha256 of canonical forms joined by a single newline
- Invariant: []

### f-dual-check

- Owner: `c-hyreader`, artifacts src/taskdagger/hyreader.hy
- Signature: dual-check(text: str, origin: str = "<text>") -> list[Diagnostic]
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

### f-field

- Owner: `c-model`, artifacts src/taskdagger/model.hy
- Signature: field(form: Form, name: str, default=None) -> Node|default
- Invariant: []

### f-freeze-check

- Owner: `c-freeze`, artifacts src/taskdagger/freeze.hy
- Signature: freeze-check(model: Model, contract-id: str, evidence: list[Evidence]|None = None, registry: dict|None = None, mode: str = 'validated', legacy-object: Callable|None = None) -> FreezeReport
- Invariant: []

### f-freeze-record

- Owner: `c-tree`, artifacts src/taskdagger/tree.hy, tests/adapters/tree.hy
- Signature: freeze-record(root: str, root-info: Root|None = None) -> tuple[dict[str, dict], list[Diagnostic]]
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

### f-integrity

- Owner: `c-lint`, artifacts src/taskdagger/lint.hy
- Signature: integrity(diagnostics: list[Diagnostic], model: Model, load-diagnostics: list[Diagnostic]) -> LintReport
- Invariant: []

### f-layers-check

- Owner: `c-lint-layers`, artifacts src/taskdagger/lint_layers.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: []

### f-level-rank

- Owner: `c-lint-contract`, artifacts src/taskdagger/lint_contract.hy
- Signature: level-rank(level: str) -> int; project 4, module 3, class 2, method 1, function 1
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

### f-missing-kinds

- Owner: `c-lint-coverage`, artifacts src/taskdagger/lint_coverage.hy
- Signature: missing-kinds(model: Model) -> list[str] scenario kinds with no scenario, in the vocab enum order
- Invariant: []

### f-mock-table

- Owner: `c-freeze-assembly`, artifacts src/taskdagger/freeze_assembly.hy
- Signature: mock-table(model: Model, contract-id: str) -> list[dict(input, output|error)]  ; mocks for cross-pool consumers derived from the shared contract fixtures, in fixture order, never hand-rolled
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

### f-phase-of

- Owner: `c-lint-layers`, artifacts src/taskdagger/lint_layers.hy
- Signature: phase-of(model: Model, id: str) -> int|None, the effective phase order (own :phase, else nearest container's)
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

### f-records-dir

- Owner: `c-tree`, artifacts src/taskdagger/tree.hy, tests/adapters/tree.hy
- Signature: records-dir(root: str) -> str
- Invariant: []

### f-ref-edges

- Owner: `c-lint-refs`, artifacts src/taskdagger/lint_refs.hy
- Signature: ref-edges(model: Model) -> list[tuple[str, str, str]] of (source-id, field, target-id) in load order, duplicates kept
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

### f-term-parts

- Owner: `c-lint-terms`, artifacts src/taskdagger/lint_terms.hy
- Signature: term-parts(term: str) -> list[str] split on hyphens
- Invariant: []

### f-terms-check

- Owner: `c-lint-terms`, artifacts src/taskdagger/lint_terms.hy
- Signature: check(model: Model, reserved: tuple[str, ...] = ('chl',)) -> list[Diagnostic]
- Invariant: []

### f-unmet-whys

- Owner: `c-lint-layers`, artifacts src/taskdagger/lint_layers.hy
- Signature: unmet-whys(model: Model) -> list[str] ids of non-aspirational whys no what serves, in load order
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

Contract `f-check-preconditions`:
```lisp
(fixture "complete contract" :input (:check "check-preconditions" :id "c-a" :text "(contract c-a :level function :maturity provisional :interface (interface :description \"d\" :signature \"f() -> int\" :side-effects (none)) :fixtures ((fixture \"h\" :input () :expected-output 1) (fixture \"e\" :input (:x 1) :expected-error ValueError)))") :expected-output ())
(fixture "bare contract" :input (:check "check-preconditions" :id "c-a" :text "(contract c-a :level function :maturity provisional)") :expected-output ((Diagnostic :code "C201" :severity error :subject "c-a :signature") (Diagnostic :code "C202" :severity error :subject "c-a :description") (Diagnostic :code "C203" :severity error :subject "c-a :side-effects") (Diagnostic :code "C204" :severity error :subject "c-a") (Diagnostic :code "C205" :severity error :subject "c-a")))
(fixture "diagnostics output is the error case" :input (:check "check-preconditions" :id "c-a" :text "(contract c-a :level function :maturity provisional :interface (interface :description \"d\" :signature \"f()\" :side-effects (none)) :fixtures ((fixture \"ok\" :input (:x 1) :expected-output ()) (fixture \"bad\" :input (:x 2) :expected-output ((Diagnostic :code \"X\" :severity error)))))") :expected-output ())
(fixture "fixture-file counts as both" :input (:check "check-preconditions" :id "c-a" :text "(contract c-a :level function :maturity provisional :interface (interface :description \"d\" :signature \"f()\" :side-effects (none)) :fixtures ((fixture-file \"fx/c-a.tdg\")))") :expected-output ())
(fixture "already frozen" :input (:check "check-preconditions" :id "c-a" :text "(contract c-a :level function :maturity frozen :interface (interface :description \"d\" :signature \"f\" :side-effects (none)) :fixtures ((fixture \"h\" :input () :expected-output 1) (fixture \"e\" :input () :expected-error E)))") :expected-output ((Diagnostic :code "C206" :severity error :subject "c-a")))
(fixture "unknown id" :input (:check "check-preconditions" :id "c-z" :text "(contract c-a :level function :maturity provisional)") :expected-error KeyError)
```

Contract `f-check-fixture-form`:
```lisp
(fixture "well formed" :input (:check "check-fixture-form" :id "c-a" :text "(contract c-a :level function :maturity provisional :fixtures ((fixture \"h\" :input (:x 1) :expected-output 2) (fixture \"e\" :input () :expected-error (IOError \"X1\"))))") :expected-output ())
(fixture "malformed fixtures" :input (:check "check-fixture-form" :id "c-a" :text "(contract c-a :level function :maturity provisional :fixtures ((fixture \"odd\" :input (:x) :expected-output 1) (fixture \"both\" :input () :expected-output 1 :expected-error E) (fixture \"err\" :input () :expected-error \"stderr TS2322\")))") :expected-output ((Diagnostic :code "C240" :severity error :subject "c-a fixture odd") (Diagnostic :code "C241" :severity error :subject "c-a fixture both") (Diagnostic :code "C242" :severity error :subject "c-a fixture err")))
(fixture "legacy json object input" :input (:check "check-fixture-form" :id "c-a" :legacy true :text "(contract c-a :level function :maturity provisional :fixtures ((fixture \"j\" :input (json \"{\\\"x\\\": 1}\") :expected-output 2) (fixture \"arr\" :input (json \"[1]\") :expected-output 2)))") :expected-output ((Diagnostic :code "C240" :severity error :subject "c-a fixture arr")) :notes "with :legacy the adapter injects a stand-in for the bridge's legacy-object? (true for a (json TEXT) whose TEXT starts with an open brace); an object passes, a JSON array is still C240")
(fixture "json input without the bridge refused" :input (:check "check-fixture-form" :id "c-a" :text "(contract c-a :level function :maturity provisional :fixtures ((fixture \"j\" :input (json \"{\\\"x\\\": 1}\") :expected-output 2)))") :expected-output ((Diagnostic :code "C240" :severity error :subject "c-a fixture j")) :notes "no predicate injected: a native suite carries no JSON (dc-json-ban)")
(fixture "unknown id" :input (:check "check-fixture-form" :id "c-z" :text "(contract c-a :level function :maturity provisional)") :expected-error KeyError)
```

Contract `f-check-cross-ref`:
```lisp
(fixture "minus clause accounts for the gap" :input (:check "check-cross-ref" :id "c-read" :text "(contract c-get :level function :maturity frozen :interface (interface :signature (-> (bundle :path Str) (bundle :path Str :body Str :title Str :backlinks List)))) (contract c-read :level function :maturity provisional :interface (interface :signature (-> (bundle :path Str) (bundle :path Str :body Str :title Str)) :invariants (\"identical to c-get minus backlinks\")))") :expected-output ())
(fixture "Dragonglass defect 1: title missing" :input (:check "check-cross-ref" :id "c-read" :text "(contract c-get :level function :maturity frozen :interface (interface :signature (-> (bundle :path Str) (bundle :path Str :body Str :title Str :backlinks List)))) (contract c-read :level function :maturity provisional :interface (interface :signature (-> (bundle :path Str) (bundle :path Str :body Str)) :invariants (\"identical to c-get minus backlinks\")))") :expected-output ((Diagnostic :code "C211" :severity error :subject "c-read :title")))
(fixture "target unknown" :input (:check "check-cross-ref" :id "c-read" :text "(contract c-read :level function :maturity provisional :interface (interface :signature (bundle :a Str) :invariants (\"identical to c-nope\")))") :expected-output ((Diagnostic :code "C210" :severity error :subject "c-read c-nope")))
(fixture "regression BG-011 string signature still checked for target" :notes "v2 skipped the check for the orchestrator shape; here a string signature skips only the field diff" :input (:check "check-cross-ref" :id "c-read" :text "(contract c-read :level function :maturity provisional :interface (interface :signature \"read()\" :invariants (\"identical to c-nope\")))") :expected-output ((Diagnostic :code "C209" :severity info :subject "c-read :signature") (Diagnostic :code "C210" :severity error :subject "c-read c-nope")))
(fixture "not a contract" :input (:check "check-cross-ref" :id "w1" :text "(why w1 :term t :text \"x\")") :expected-error TypeError)
```

Contract `f-check-field-backing`:
```lisp
(fixture "Dragonglass defect 3: raw-frontmatter has nowhere to live" :input (:check "check-field-backing" :id "c-note" :text "(contract c-note :level class :type schema :maturity provisional :interface (interface :signature (bundle :path Str :body Str | rest) :invariants (\"requires field raw-frontmatter\")))") :expected-output ((Diagnostic :code "C230" :severity error :subject "c-note :raw-frontmatter")) :notes "the row variable rest does not back the field")
(fixture "backed" :input (:check "check-field-backing" :id "c-note" :text "(contract c-note :level class :type schema :maturity provisional :interface (interface :signature (bundle :path Str :raw-frontmatter Str) :invariants (\"requires field raw-frontmatter\")))") :expected-output ())
(fixture "not a contract" :input (:check "check-field-backing" :id "w1" :text "(why w1 :term t :text \"x\")") :expected-error TypeError)
```

Contract `f-check-filter`:
```lisp
(fixture "dg-005 data-href stripped" :input (:check "check-filter" :id "c-link" :text "(contract c-san :level function :maturity frozen :interface (interface :signature \"sanitize(html)\" :invariants (\"accepts class id title lang dir\"))) (contract c-link :level function :maturity provisional :interface (interface :signature (bundle :class Str :data-href Str) :invariants (\"passes filter c-san\")))") :expected-output ((Diagnostic :code "C251" :severity error :subject "c-link :data-href")))
(fixture "filter without accepts set" :input (:check "check-filter" :id "c-link" :text "(contract c-san :level function :maturity frozen :interface (interface :signature \"sanitize(html)\")) (contract c-link :level function :maturity provisional :interface (interface :signature (bundle :class Str) :invariants (\"passes filter c-san\")))") :expected-output ((Diagnostic :code "C250" :severity error :subject "c-link c-san")))
(fixture "subset passes" :input (:check "check-filter" :id "c-link" :text "(contract c-san :level function :maturity frozen :interface (interface :signature \"s\" :invariants (\"accepts class id\"))) (contract c-link :level function :maturity provisional :interface (interface :signature (bundle :class Str) :invariants (\"passes filter c-san\")))") :expected-output ())
(fixture "not a contract" :input (:check "check-filter" :id "w1" :text "(why w1 :term t :text \"x\")") :expected-error TypeError)
```

Contract `f-check-ports`:
```lisp
(fixture "bad port" :input (:check "check-ports" :id "c-a" :text "(contract c-a :level function :maturity provisional :interface (interface :signature (-> (bundle :x Int) (bundle :y Int)))) (contract c-b :level function :maturity provisional :interface (interface :signature (-> (bundle :y Int) (bundle :z Int)))) (contract c-p :level project :maturity provisional :references (refs (bind (from c-a :port q) (to c-b :port y))))") :expected-output ((Diagnostic :code "C255" :severity error :subject "c-a :q")))
(fixture "good port" :input (:check "check-ports" :id "c-a" :text "(contract c-a :level function :maturity provisional :interface (interface :signature (-> (bundle :x Int) (bundle :y Int)))) (contract c-b :level function :maturity provisional :interface (interface :signature (-> (bundle :y Int) (bundle :z Int)))) (contract c-p :level project :maturity provisional :references (refs (bind (from c-a :port y) (to c-b :port y))))") :expected-output ())
(fixture "unknown id" :input (:check "check-ports" :id "c-z" :text "(contract c-a :level function :maturity provisional)") :expected-error KeyError)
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
Test path: tests/t2/test_freeze_fields.py
- Tests are part of this task, not a follow-up: the task is not done until they pass. They cover only this task's own artifacts (src/taskdagger/freeze_fields.hy).
- Test scope: assert over your own artifacts only. Do not scan directories other tasks will write into: a test that asserts the exact contents of a shared directory fails the moment a later task adds a file. Where you own a repo-wide invariant (a layout contract), assert the invariant (superset, boundary), not a snapshot of current contents.
- The contract fixtures are the floor of your test suite, not the ceiling: beyond them, write unit tests for internal correctness, meaning state transitions, side effects, sub-component interactions and semantic alignment with the conventions.
- Prefer tests that set up a realistic condition with exactly one provably correct outcome, so any deviation, from any failure mode anticipated or not, registers as a failure: one correct alignment state, infinitely many detectable wrongs. Avoid tests that only check whether one specific thing went wrong one specific way.

## Write Safety
- Write existing files atomically: write a temporary file, then rename it.
- If write, swap and cleanup fit in one tool call, write atomically everywhere. If the swap needs a separate call, use atomic writes strategically: every tool call re-sends your whole context, so a separate swap roughly doubles the write's token cost; weigh your token, quota and context situation first.
- For a very large write that quota or tokens could cut off midway, split it into several smaller appends or parts, so an interruption loses one part, not the whole operation.

## Chunk Context
- Chunk: `c-t2-contracts`
- Members: `c-freeze`, `c-freeze-assembly`, `c-freeze-context`, `c-freeze-fields`, `c-graph`, `c-hashing`, `c-maturity`
- Boundary contracts: none
- Cross-chunk stubs consumed: none
- Verification task: `i-t2-contracts`

## Files
This order is generated from the tree alone, so it lists no file: read each artifact before you change it.

## Spec Citations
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
- dc-reneg-lint-dogfood
  chose: fix-rules-and-split-groups
  why: Renegotiated 2026-12-22 after the built lint ran on design/ (frozen, broken, re-frozen; build/reports/i-t2-lint.md, build/errata.md). A task belongs to a build unit (no grandchildren); modules may nest (L406); L415's lower bound applies only to grouping contracts. c-freeze-checks split into c-freeze-fields and c-freeze-context; c-t5-surface regrouped as c-t5-tools, c-t5-commands and c-t5-docs (two doc groups). Nots are tree nodes for scenarios (L502). L510 stands (SK-047: honest open questions); the interim checker now requires one instead of refusing all, and oq-shorthand is this suite's. c-lint-refs reads ref fields from the vocab, so :phase is checked. Bind ports are (ref contract), not ids. F-out-22 reworded to avoid the reserved word.
- dc-reneg-r4
  chose: lint-fixture-kinds-shared-by-gate
  why: Renegotiated 2026-12-22 after independent review r4 (build/review/r4.md; frozen, broken, re-frozen; errata in build/errata.md). One fixture-kinds definition in c-lint-contract, reused by c-freeze-fields check-preconditions: :expected-error or a Diagnostic or :severity error|warning in :expected-output is an error fixture, other :expected-output is an output fixture, fixture-file is both, and a checker whose cases all report diagnostics (two or more, one an :expected-output) has both. L304 scans every string at any depth of a form's fields except :fixtures, skipping quoted mentions, so contracts that document the reserved word still pass their own lint (r4-1). L101-L103 subjects name the vocab field (:hierarchy, :ordering, :references; r4-4). L408 checks each contract's ordering on its own (r4-5). Every t2-lint check and lint raise TypeError on a non-Model (r4-3).
- dc-tier-direction
  chose: inject-upward-dependencies
  why: A lower tier never imports a higher one. Converters, settings and clocks are passed in as parameters; the CLI wires them.
- t0-no-comment-meaning
  text: In s-expression files, never store semantic content in ; comments: that shatters homoiconicity. All meaning lives in the tree as data. A comment may only be a bare section label.
  type 0 source: type 0 saved memory, code-style, [stated] line (memory paraphrase, not a chat turn)
  type 0 quote: "In s-expression files, never store semantic content in ';' comments: that shatters homoiconicity. All meaning lives in the tree as data."
- wt-base
  text: Ship the base language as Hy macros and a runtime: every tree form is code; citations are functions, glosses symbols or macros, predicates runnable checks; effects (files, network, clock) reach a form only through injected names.
  why chain: wt-base -> w-one-source -> w-checkable -> w-agent-first
  type 0 source: this channel, 2026-12-23 09:41
  type 0 quote: "THE POINT IS HOMOICONICITY. THIS IS FUCKING CODE DEVELOPMENT."
- w-one-source
  text: When the design, the contracts and the build plan live in separate documents they drift apart, and nothing notices. One tree holds all three, so the plan is derived from the design and cannot disagree with it.
  type 0 source: cbtdag session Session handoff setup, 2026-09-08
  type 0 quote: "writing multiple versions of the data is stupid, it should be one conceptual object which can be traversed"
- w-checkable
  text: Specs fail quietly when their statements cannot be checked: undefined terms, dangling references, claims with no source, prose that names fields the schema lacks. Every statement in the tree is addressable and every reference is checked by code.
- w-agent-first
  text: Almost every file this system reads or writes is read by an agent, not a person. Formats are built for exact parsing and low token cost; human-facing documents are generated from them.
  type 0 source: type 0 saved memory (stated)
  type 0 quote: "Formats agents read/write optimized for token efficiency and AI ergonomics, not humans"
- wt-cite
  text: Check that every claim's quote appears verbatim at its url or local file, with cached verdicts and an explicit verdict for sites that refuse scripts. A citation is a function call: evaluating it runs its own check.
  why chain: wt-cite -> w-checkable
- wt-expand
  text: Load the tree by walking from the root, macro-expand it, and produce every contract with its fixtures, every fixture stub, every work-order section and every generated doc from the expansion; hash the canonical expanded output for identity and the freeze; fail lint when any expansion output was edited by hand.
  why chain: wt-expand -> w-one-source -> w-why-survives -> w-checkable
  type 0 source: this channel, 2026-12-23 09:48
  type 0 quote: "LOCKED TO THE SPEC ITSELF AND COMPILE DIRECTLY TO FUCKING CONTRACTS"
- w-why-survives
  text: The what is derived from the why, and the how from the what. With the reasons intact, a lost design or a lost plan can be rebuilt; without them nothing can. Reasons, rejected options and their revisit conditions are recorded as first-class parts of the tree and are never generated.
  type 0 source: claude.ai chat 94999792 (Spec linter for citation verification) t24, 2026-10-17
  type 0 quote: "the how is derived from the what, and the what is derived from the why ... with the why, everything else can be rederived"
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
- wt-tree
  text: Hold a suite as one tree reached from one root form: load it by walking from the root, report any file the root does not reach, pack the whole tree into one literal s-expression file and unpack it back, render every human-facing view from it, and keep run records as id-keyed s-expressions the root points to.
  why chain: wt-tree -> w-one-source -> w-why-survives -> w-agent-first
  type 0 source: cbtdag session Session handoff setup, 2026-09-08
  type 0 quote: "writing multiple versions of the data is stupid, it should be one conceptual object which can be traversed"
- wt-vocab
  text: Define the base language: every base form, its positional arguments and its typed fields, shipped with the tool, with a base macro per form; check any node against a type. Project forms are macro definitions in the tree.
  why chain: wt-vocab -> w-checkable -> w-one-source
- wk-01
  text: The example project is a two-module greeter: one module formats a name, the other prints a greeting. The agent reads the skill doc (t-skill), sees it is in phase 0, and runs 'taskdagger scaffold brief.tdg greeter/'. The command refuses a non-empty directory and writes suite.tdg, mission.tdg with the brief and one draft why per success criterion, and spec.tdg with phases.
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
- sc-broken-boundary
  text: A provider discovers mid-build that a frozen boundary contract is wrong. break-contract blocks every consumer task that is not completed and flags the verified chunk; the contract is fixed through provisional back to frozen with a new hash; the consumers unblock and re-run against the new fixtures.
- sc-big-suite
  text: A suite with 2,000 contracts and 10,000 fixtures loads, lints and derives its plan in one pass each, because every interpreter walks the same parsed tree once and graph checks are linear in nodes plus edges.
- sc-self-build
  text: taskdagger v3 is designed in its own format: this suite's contracts are checked by the code built from them, and a change to the vocabulary is itself a contract change that goes back through provisional, review and freeze.
- sc-claim-rot
  text: A cited page changes its wording after the spec was written. cite-verify refetches the page on every run (dc-cite-freshness) and reports a mismatch on the refreshed fetch instead of trusting the cached ok, and a site that answers a script with a bot page is reported as blocked, not as a mismatch.
- sc-stray-file
  text: A contributor drops notes.tdg into design/ without adding it to the root. The loader walks from design/suite.tdg, never sees notes.tdg as a member, and reports M010 naming it; nothing in it joins the tree silently. The contributor adds it to :contains or moves it out. Later the whole suite is packed into one file for review, unpacked into a scratch folder, and repacked to the same bytes; render-views --check confirms FEATURES.md and the errata still match the tree.
- sc-spec-compiles
  text: A project defines a macro for its repeated checker contracts in its tree and writes each checker as one short call. Expansion compiles every call into a full contract with fixtures, and the work orders and docs come out of the same expansion. A builder edits a generated contract by hand to make a test pass; lint re-expands the tree, finds the bytes differ and fails, so the fix has to go into the tree, where the contract is locked to the spec.
- t-skill
  doc: Skill doc skill/SKILL.md, generated (dc-redo-rules).
- dc-cite-freshness
  chose: always-refetch
  why: cite-verify fetches every url each run when a fetcher is available; the cache only supplies the last known text and verdict when the fetch fails, reported as unreachable with that detail.

## Completion Protocol
Report exactly one of:
- DONE: a summary of what you built, the tests you ran and their result.
- STUCK: every blocker you found, not just the first, each with what you tried.
If the Semantic Conventions name a report file, write the report there.

