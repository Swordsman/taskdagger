# Work Order: i-t2-contracts

Generated: suite 63a295f467619c3b

## Contract Hash
Full: 11519b872d7538cf1184cb36042beda93c7a5018396a711cc6763728b97ed6c5
Short: 11519b872d7538cf
Archive: not consulted; build from scratch.

## Task
- ID: `i-t2-contracts`
- Kind: integration
- Description: Integration: freeze-check over taskdagger's own design/ contracts and a defective sample, and recipe v2 identity. The JSON-equals-bridge hash agreement needs the legacy bridge, a later tier, so it is not checked here (dc-tier-direction).
- Artifacts: tests/t2/test_contracts_integration.py
- Yours to create or modify: tests/t2/test_contracts_integration.py, tests/data/t2/freeze-defects
- Shared, read only (an earlier task creates them; if one is absent when you need it, report STUCK): tests/data/t2/absent
- Chunk: `c-t2-contracts`

## Acceptance Criteria
Run every command from the project folder, the folder that holds design/.
1. Every fixture passes: `taskdagger --suite design contract-validate ID` reports every fixture ok for each of i-t2-contracts.
2. The tests at tests/t2/test_contracts_integration.py pass, run with the test command the Semantic Conventions give; they include every fixture above plus tests of your own.
3. You do not edit design/: `taskdagger --suite design expand --check` and `taskdagger --suite design lint` still report no errors.
4. Your code uses only the contracts listed under Dependency Contracts and Referenced Contracts, the standard library and what the Semantic Conventions allow.
5. You create or modify only the paths listed as yours under Task.

## Mode
validated: every fixture of the contracts above must pass before you report done.

## Contract
Frozen. Implement exactly these; they are the whole specification.

```lisp
(contract i-t2-contracts
  :level function
  :maturity frozen
  :for (wt-contracts wt-hash)
  :interface (interface
               :description "Integration: freeze-check over taskdagger's own design/ contracts and a defective sample, and recipe v2 identity. The JSON-equals-bridge hash agreement needs the legacy bridge, a later tier, so it is not checked here (dc-tier-direction)."
               :side-effects (reads-files imports-modules)
               :entry "tests.adapters.t2_contracts:integration")
  :fixtures ((fixture "own contracts never falsely rejected" :input (:root "design" :mode "validated") :expected-output (:structural-errors ()) :notes "adapter runs freeze-check on every function contract in design/ with no evidence and no registry and collects codes in C210-C297 with severity error, excluding the evidence and review codes C270, C271, C280, C281 (process records, not structure); expected none (the no-false-reject regression on taskdagger's own contracts; the 29 Dragonglass contracts are checked where the legacy bridge exists)") (fixture "defective sample blocked with named defects"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                         :input (:root "tests/data/t2/freeze-defects"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                  :mode "validated")
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                         :expected-output (:blocked (("c-docstore" "C221") ("c-link" "C251")
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      ("c-note" "C230")
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      ("c-read" "C211")))
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                         :notes "directory holds s.tdg with a suite header, the four Dragonglass defect contracts exactly as in the f-check-cross-ref, f-check-abc, f-check-field-backing and f-check-filter error fixtures plus their targets, and the s-expression registry records/registry.tdg (suite :records dir) holding (registry (category DocumentStore \"get\" \"put\" \"search\")); the adapter reads it into {\"DocumentStore\" [\"get\" \"put\" \"search\"]}; adapter returns sorted (id code) for structural error codes only")
              (fixture "missing root"
                :input (:root "tests/data/t2/absent" :mode "validated")
                :expected-error FileNotFoundError))
  :task (task
          :kind integration
          :test-path "tests/t2/test_contracts_integration.py"
          :artifacts ("tests/t2/test_contracts_integration.py")))
```

## Dependency Contracts
- `c-freeze`: provider task `c-freeze`, status frozen
  - artifacts: src/taskdagger/freeze.hy
  - signature: FreezeReport(contract: str, ok: bool, mode: str, diagnostics: tuple[Diagnostic], hash: HashResult|None) frozen; ok = no error after apply-mode; hash = hash-v2 of the contract, set only when ok (the caller stores it as :meta :hash with :hash-recipe-version 2)
  - `f-apply-mode`: apply-mode(diagnostics: list[Diagnostic], mode: 'spec-only'|'validated'|'enforced') -> list[Diagnostic]; entry tests.adapters.freeze:apply-mode-codes
  - `f-freeze-check`: freeze-check(model: Model, contract-id: str, evidence: list[Evidence]|None = None, registry: dict|None = None, mode: str = 'validated', legacy-object: Callable|None = None) -> FreezeReport; entry tests.adapters.freeze:freeze-report-text
  - `f-explain`: explain(diagnostics: list[Diagnostic]) -> str  ; one line per non-info diagnostic: 'SUBJECT: CODE TITLE. Fix: REMEDIATION', in sort-diags order; every C2xx and C1xx code has a fixed title and remediation; empty string when nothing to fix; entry tests.adapters.freeze:explain-triples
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

### f-check-cross-ref

- Owner: `c-freeze-fields`, artifacts src/taskdagger/freeze_fields.hy
- Signature: check-cross-ref(model: Model, contract: Form) -> list[Diagnostic]  ; C209 C210 C211
- Invariant: []

### f-check-expansion

- Owner: `c-lint-expansion`, artifacts src/taskdagger/lint_expansion.hy, tests/adapters/lint_expansion.hy, src/taskdagger/lint_comments.hy, tests/t2/test_lint_comments.py
- Signature: check-expansion(root: str, generators: tuple = ()) -> list[Diagnostic]
- Invariant: []

### f-check-field-backing

- Owner: `c-freeze-fields`, artifacts src/taskdagger/freeze_fields.hy
- Signature: check-field-backing(model: Model, contract: Form) -> list[Diagnostic]  ; C209 C230
- Invariant: []

### f-check-filter

- Owner: `c-freeze-fields`, artifacts src/taskdagger/freeze_fields.hy
- Signature: check-filter(model: Model, contract: Form) -> list[Diagnostic]  ; producer field set must be a subset of the filter's accepts set (C250 C251)
- Invariant: []

### f-checks-check

- Owner: `c-lint-checks`, artifacts src/taskdagger/lint_checks.hy, tests/adapters/lint_checks.hy
- Signature: check(model: Model) -> list[Diagnostic]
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

### f-coverage-check

- Owner: `c-lint-coverage`, artifacts src/taskdagger/lint_coverage.hy
- Signature: check(model: Model) -> list[Diagnostic]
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

### f-ids

- Owner: `c-model`, artifacts src/taskdagger/model.hy
- Signature: ids(node: Node|None) -> list[str]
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

### f-missing-kinds

- Owner: `c-lint-coverage`, artifacts src/taskdagger/lint_coverage.hy
- Signature: missing-kinds(model: Model) -> list[str] scenario kinds with no scenario, in the vocab enum order
- Invariant: []

### f-ordering-steps

- Owner: `c-lint-contract`, artifacts src/taskdagger/lint_contract.hy
- Signature: ordering-steps(sequence: Node) -> list[list[str]], the ids of each top-level step in order (a par step lists all its ids; seq and gate steps are flattened in order; a gate step contributes its rest items, never its condition)
- Invariant: []

### f-phase-of

- Owner: `c-lint-layers`, artifacts src/taskdagger/lint_layers.hy
- Signature: phase-of(model: Model, id: str) -> int|None, the effective phase order (own :phase, else nearest container's)
- Invariant: []

### f-provenance-check

- Owner: `c-lint-provenance`, artifacts src/taskdagger/lint_provenance.hy
- Signature: check(model: Model) -> list[Diagnostic]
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


## Fixtures
Every fixture must pass.

Contract `i-t2-contracts`:
```lisp
(fixture "own contracts never falsely rejected" :input (:root "design" :mode "validated") :expected-output (:structural-errors ()) :notes "adapter runs freeze-check on every function contract in design/ with no evidence and no registry and collects codes in C210-C297 with severity error, excluding the evidence and review codes C270, C271, C280, C281 (process records, not structure); expected none (the no-false-reject regression on taskdagger's own contracts; the 29 Dragonglass contracts are checked where the legacy bridge exists)")
(fixture "defective sample blocked with named defects" :input (:root "tests/data/t2/freeze-defects" :mode "validated") :expected-output (:blocked (("c-docstore" "C221") ("c-link" "C251") ("c-note" "C230") ("c-read" "C211"))) :notes "directory holds s.tdg with a suite header, the four Dragonglass defect contracts exactly as in the f-check-cross-ref, f-check-abc, f-check-field-backing and f-check-filter error fixtures plus their targets, and the s-expression registry records/registry.tdg (suite :records dir) holding (registry (category DocumentStore \"get\" \"put\" \"search\")); the adapter reads it into {\"DocumentStore\" [\"get\" \"put\" \"search\"]}; adapter returns sorted (id code) for structural error codes only")
(fixture "missing root" :input (:root "tests/data/t2/absent" :mode "validated") :expected-error FileNotFoundError)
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
- `hn-truthy-hash`: v2 fell back to another field when a signature was empty and hashed unsorted object keys (BG-012, BG-013), so equal contracts hashed differently.
- `hn-shim`: A worker that shims an external symbol it could not verify hides a wrong contract. Report stuck instead.

## Composability Requirements
- Composability is structural, not cosmetic: single responsibility, independently testable, dependencies injected, state separate from computation, helpers extractable. The contract is the complexity budget.

## Testing Requirements
Test path: tests/t2/test_contracts_integration.py
- Tests are part of this task, not a follow-up: the task is not done until they pass. They cover only this task's own artifacts (tests/t2/test_contracts_integration.py).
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
- wt-hash
  text: Give every contract a reproducible identity: recipe v2 over the canonical s-expression serialization of the hash-bearing subset, the same for a legacy JSON contract through the bridge, and a signature-only hash for near misses; record the hash at freeze.
  why chain: wt-hash -> w-durable
- dc-fix6-A
  chose: maturity-in-record-and-runnable-tree
  why: Fix round 6, group A (build/review/r6a.md all findings, r6d blocker 1, r6c-5, r6c-7; shared decisions S1, S2, S5 of the fix6 brief, executor). Contracts are compiled from the one tree and locked to it (wt-expand, 09:48), so their gate outcomes live in the freeze record the gate writes, and the record holds the whole expanded contract's digest; the tree's predicates and citations are code and run (09:41); conventions trace to a type 0 or need node (10:21).
- dc-fix6-b
  chose: plan-state-and-work-orders-follow-the-tree
  why: Fix round 6, group B (reviews r6b-1 to r6b-10, executor brief fix6). Each item restores what the contract or type 0's rulings already said: the lifecycle closes on the project's own design, work-order prose comes from tree nodes (2026-12-23 09:48 and 09:52), paths and settings come from the project folder, the root's records dir and the project's manifest, and the why reaches the worker.
- dc-migrate-source
  chose: contracts-compiled-from-macro-calls
  why: m-contracts-to-source, 2026-12-24 (executor): contract source moves from design/contracts/*.tdg to design/modules/*.tdg as calls of the project macros in design/macros.tdg (fn-contract, tier, build-module, integration, doc-unit); the root reaches macros.tdg and modules/*.tdg and declares (expansion :dir "contracts"); design/contracts/ is deleted and regenerated by taskdagger expand, never edited. Re-expansion reproduces the recorded recipe v2 hash of every contract that existed before the move: 0 hashes changed by the move. Two hashes changed in this decision for another reason: c-lint-expansion and f-check-expansion gained the record-row rule (renegotiated frozen, broken, re-frozen, below). 16 build modules (and c-lint-expansion) list :covers after :for in their expanded text now, because build-module emits one field order; field order is not hash-bearing (recipe v2 hashes signature, invariants, side effects and fixtures). The freeze record is re-recorded over expanded output, which ends the bootstrap freeze (dc-redo-r5).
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
- wt-lint
  text: Check the tree: references resolve, ids and terms are declared once, nothing cycles, every what serves a why and every how a what, every not has a reason and a revisit condition and is not silently reintroduced, contract structure follows the design/13 rules, scenarios and the walkthrough cover the spec, and names follow the naming rule.
  why chain: wt-lint -> w-checkable -> w-why-survives -> w-design-first
- w-design-first
  text: Building without a settled design turns every misunderstanding into rework. Each part's purpose, interface and failure behaviour is decided and checked before any code for it is written.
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
- wk-01
  text: The example project is a two-module greeter: one module formats a name, the other prints a greeting. The agent reads the skill doc (t-skill), sees it is in phase 0, and runs 'taskdagger scaffold brief.tdg greeter/'. The command refuses a non-empty directory and writes suite.tdg, mission.tdg with the brief and one draft why per success criterion, and spec.tdg with phases.
- wk-03
  text: The user adds whats for formatting and printing, each :for a why, and a how-not 'string concatenation in loops'. Lint now reports only L206 for a why nothing serves yet; adding a what for it clears the warning.
- wk-04
  text: Module contracts c-format and c-print are written with function contracts f-format-name (happy: (:name "ada") gives "Ada"; error: (:name 5) raises TypeError). freeze-check passes; freeze records hash-v2; generate-stub writes a stub that returns "Ada" for that input so c-print can build first.
- wk-09
  text: render-docs writes Markdown for mission, spec, contracts and glossary with each gloss rendered as one controlled-English sentence; check-docs is clean; cite-verify confirms the one claim's quote in its local file; schema-export writes the JSON Schema.
- wk-14
  text: The greeter suite defines one project macro, (macro fn-contract (ID SIG HAPPY) ...), in a file its root reaches, and writes f-format-name as a call to it. 'taskdagger expand --suite greeter' walks from the root, expands the call to base forms through the base language (its gloss renders, its (check ...) predicate runs, its citation evaluates to a verdict) and writes the contract, its fixture stub and its work-order section under the expansion dir. The user edits the generated contract by hand; 'taskdagger lint --suite greeter' reports L601 for that file, and re-running expand clears it.
- sc-greenfield
  text: A user starts a new project from a one-paragraph intent brief. scaffold-suite writes a suite that loads; the user adds whats, contracts and fixtures; lint reports each missing link until the tree is clean; freeze-check passes the boundary contracts; derive-plan gives tiers; ready lists the first wave; each worker gets a work order and reports done with tests; chunk verification records evidence; the bundle ships.
- sc-broken-boundary
  text: A provider discovers mid-build that a frozen boundary contract is wrong. break-contract blocks every consumer task that is not completed and flags the verified chunk; the contract is fixed through provisional back to frozen with a new hash; the consumers unblock and re-run against the new fixtures.
- sc-big-suite
  text: A suite with 2,000 contracts and 10,000 fixtures loads, lints and derives its plan in one pass each, because every interpreter walks the same parsed tree once and graph checks are linear in nodes plus edges.
- sc-self-build
  text: taskdagger v3 is designed in its own format: this suite's contracts are checked by the code built from them, and a change to the vocabulary is itself a contract change that goes back through provisional, review and freeze.
- sc-claim-rot
  text: A cited page changes its wording after the spec was written. cite-verify refetches the page on every run (dc-cite-freshness) and reports a mismatch on the refreshed fetch instead of trusting the cached ok, and a site that answers a script with a bot page is reported as blocked, not as a mismatch.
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

