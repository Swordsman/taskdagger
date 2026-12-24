# Work Order: c-model

Generated: suite a54b79e97f4d82c0

## Contract Hash
Full: 06448be25e49d01661d5aeda3394ea3c891771278c75257e7a63b8e60a2b298b
Short: 06448be25e49d016
Archive: not consulted; build from scratch.

## Task
- ID: `c-model`
- Kind: build
- Description: The typed tree and its read-only queries.
- Artifacts: src/taskdagger/model.hy
- Yours to create or modify: src/taskdagger/model.hy, tests/t1/test_model.py, tests/data/t1/contains/s.tdg, tests/data/t1/contains
- Chunk: `c-t1`

## Acceptance Criteria
Run every command from the project folder, the folder that holds design/.
1. Every fixture passes: `taskdagger --suite design contract-validate ID` reports every fixture ok for each of f-field, f-ids, f-plist, f-children, f-of-head.
2. The tests at tests/t1/test_model.py pass, run with the test command the Semantic Conventions give; they include every fixture above plus tests of your own.
3. You do not edit design/: `taskdagger --suite design expand --check` and `taskdagger --suite design lint` still report no errors.
4. Your code uses only the contracts listed under Dependency Contracts and Referenced Contracts, the standard library and what the Semantic Conventions allow.
5. You create or modify only the paths listed as yours under Task.

## Mode
validated: every fixture of the contracts above must pass before you report done.

## Contract
Frozen. Implement exactly these; they are the whole specification.

```lisp
(contract c-model
  :level module
  :maturity frozen
  :for (wt-model)
  :type schema
  :interface (interface
               :description "The typed tree and its read-only queries."
               :signature "Form(head: str, id: str|None, args: tuple[Node], fields: dict[str, Node], node: SList, file: str, parent: str|None) frozen; Model(root: str, files: tuple[str], forms: tuple[Form], index: dict[str, Form], terms: dict[str, Form], vocab: Vocab) frozen"
               :invariants ("index holds every addressable form, top-level or nested (contracts nested in contains); a form is addressable when the vocab types its first argument id; decision :over options and bind or merge-into from/to ports (typed (ref contract)) are not addressable; keys are ids as plain str." "terms is keyed by term symbol text and is a separate namespace from index."
                             "Form.parent is the id of the enclosing addressable form, or None at top level."
                             "field(form, name, default) returns the raw node; ids(node) returns the ids in a ref value (one id or a list of ids) as plain strs; plist(node) turns a (:k v ...) list into a dict keyed by keyword text, raising ValueError for an odd-length list or a non-keyword key; field raises TypeError when form is not a Form."
                             "tests/data/t1/contains/s.tdg: suite header, (why w1 ...), (why w2 ...), (contract c-root :level module :maturity frozen :hierarchy (contains c-a (contract c-b :level function :maturity provisional))), and (contract c-a :level function :maturity frozen)."
                             "children(model, contract-id) returns the contracts in its contains, in order, resolving ids through index and skipping unresolved ids (lint reports them)."
                             "No query mutates the model.")
               :side-effects (none))
  :hierarchy (contains f-field f-ids f-plist f-children f-of-head)
  :task (task
          :kind build
          :test-path "tests/t1/test_model.py"
          :artifacts ("src/taskdagger/model.hy")))
(contract f-field
  :level function
  :maturity frozen
  :interface (interface
               :signature "field(form: Form, name: str, default=None) -> Node|default"
               :entry "tests.adapters.model:field-of")
  :fixtures ((fixture "present" :input (:text "(why w1 :term t :text \"x\")" :id "w1" :name "term") :expected-output t) (fixture "index skips bind ports"
                                                                                                                          :input (:text "(contract c-m :level module :maturity provisional :hierarchy (contains f-a f-b) :ordering (sequence f-a f-b) :references (refs (bind (from f-a :port x) (to f-b :port y)) (bind (from f-a :port z) (to f-b :port w)))) (contract f-a :level function :maturity provisional) (contract f-b :level function :maturity provisional)"
                                                                                                                                   :id "f-a"
                                                                                                                                   :name "level")
                                                                                                                          :expected-output function
                                                                                                                          :notes "the bind (from f-a ...) comes first in the text; index must still return the contract f-a")
              (fixture "absent gives default"
                :input (:text "(why w1 :term t :text \"x\")" :id "w1" :name "phase")
                :expected-output nil)
              (fixture "not a form"
                :input (:raw 5 :name "term")
                :expected-error TypeError
                :notes "adapter passes :raw straight to field")))
(contract f-ids
  :level function
  :maturity frozen
  :interface (interface
               :signature "ids(node: Node|None) -> list[str]"
               :entry "tests.adapters.model:ids-of-text")
  :fixtures ((fixture "list" :input (:text "(a \"b.c\" d)") :expected-output ("a" "b.c" "d")) (fixture "single"
                                                                                                :input (:text "a")
                                                                                                :expected-output ("a"))
              (fixture "integer is not an id" :input (:text "(a 5)") :expected-error TypeError)))
(contract f-plist
  :level function
  :maturity frozen
  :interface (interface
               :signature "plist(node: SList) -> dict[str, Node]"
               :entry "tests.adapters.model:plist-of-text")
  :fixtures ((fixture "pairs" :input (:text "(:a 1 :b x)") :expected-output (:a 1 :b x) :notes "adapter reads :text and returns plist of the first node") (fixture "odd length"
                                                                                                                                                            :input (:text "(:a)")
                                                                                                                                                            :expected-error ValueError)))
(contract f-children
  :level function
  :maturity frozen
  :interface (interface
               :signature "children(model: Model, contract-id: str) -> list[Form]"
               :entry "tests.adapters.model:children-ids")
  :fixtures ((fixture "ids and nested forms" :input (:suite "tests/data/t1/contains" :id "c-root") :expected-output ("c-a" "c-b")) (fixture "not a contract"
                                                                                                                                     :input (:suite "tests/data/t1/contains"
                                                                                                                                              :id "w1")
                                                                                                                                     :expected-error KeyError)))
(contract f-of-head
  :level function
  :maturity frozen
  :interface (interface
               :signature "of-head(model: Model, head: str) -> list[Form] in file then position order"
               :entry "tests.adapters.model:of-head-ids")
  :fixtures ((fixture "whys in order" :input (:suite "tests/data/t1/contains" :head "why") :expected-output ("w1" "w2")) (fixture "unknown head"
                                                                                                                           :input (:suite "tests/data/t1/contains"
                                                                                                                                    :head "nonsense")
                                                                                                                           :expected-error KeyError)))
```

## Dependency Contracts
- `c-diag`: provider task `c-diag`, status frozen
  - artifacts: src/taskdagger/diag.hy
  - signature: Diagnostic(code: str, severity: 'error'|'warning'|'info', message: str, pos: Pos|None = None, subject: str|None = None, hint: str|None = None) frozen
  - `f-diag-make`: Diagnostic(...); entry taskdagger.diag:Diagnostic
  - `f-has-errors`: has-errors(diags: list[Diagnostic]) -> bool; entry tests.adapters.diag:has-errors-of
  - `f-format-text`: format-text(d: Diagnostic) -> str; entry tests.adapters.diag:format-of
  - `f-diag-plist`: to-plist(d: Diagnostic) -> dict with keys code, severity, message and, when set, origin, line, col, subject, hint; the command line writes it as the keyword list DIAG of --sexp output; entry tests.adapters.diag:plist-of
  - `f-summary`: summary(diags) -> {'error': n, 'warning': n, 'info': n}; entry tests.adapters.diag:summary-of
  - `f-sort-diags`: sort-diags(diags) -> list[Diagnostic] (stable, new list); entry tests.adapters.diag:sorted-codes
- `c-fsutil`: provider task `c-fsutil`, status frozen
  - artifacts: src/taskdagger/fsutil.hy
  - signature: (-> (bundle :root Str) (bundle :files StrList))
  - `f-find-suite-files`: find-suite-files(root: str) -> list[str]; entry taskdagger.fsutil:find-suite-files
  - `f-resolve-in-root`: resolve-in-root(root: str, rel: str) -> str (absolute, normalised); entry tests.adapters.fsutil:resolve-rel
  - `f-atomic-write`: atomic-write(path: str, text: str) -> None; entry tests.adapters.fsutil:atomic-write-roundtrip
  - `f-locked`: locked(path: str, timeout: float = 10.0) -> context manager; entry tests.adapters.fsutil:lock-contention
  - `f-utc-now`: utc-now() -> str like 2026-12-22T03:04:47Z; entry tests.adapters.fsutil:utc-now-shape
- `c-hyreader`: provider task `c-hyreader`, status frozen
  - artifacts: src/taskdagger/hyreader.hy
  - signature: (-> (bundle :text Str :origin Str) (bundle :diagnostics DiagList))
  - `f-read-hy`: read-hy(text: str, origin: str = "<text>") -> list[Node]; entry taskdagger.hyreader:read-hy
  - `f-read-hy-source`: read-hy-source(text: str, origin: str = "<text>") -> list[Node]; entry tests.adapters.hyreader:source-kinds
  - `f-dual-check`: dual-check(text: str, origin: str = "<text>") -> list[Diagnostic]; entry taskdagger.hyreader:dual-check
- `c-nodes`: provider task `c-nodes`, status frozen
  - artifacts: src/taskdagger/nodes.hy
  - signature: Pos(origin: str, line: int, col: int) frozen; Sym(str), Kw(str) [text without colon], Str(str), Int(int), SList(list), Code(model, text) [Hy-only source syntax, dc-redo-final]; each has .pos: Pos|None; node-kind(x) -> 'list'|'sym'|'kw'|'str'|'int'|'code'
- `c-reader`: provider task `c-reader`, status frozen
  - artifacts: src/taskdagger/reader.hy
  - signature: (-> (bundle :text Str :origin Str) (bundle :nodes NodeList))
  - `f-read-text`: read-text(text: str, origin: str = "<text>") -> list[Node]; entry taskdagger.reader:read-text
  - `f-read-file`: read-file(path: str) -> list[Node]; origin is path exactly as given; file decoded as UTF-8 (UnicodeDecodeError propagates); entry taskdagger.reader:read-file
- `c-vocab`: provider task `c-vocab`, status frozen
  - artifacts: src/taskdagger/vocab.hy
  - signature: (-> (bundle :paths StrList) (bundle :vocab Vocab))
  - `f-load-vocab`: load-vocab(paths: list[str]|None = None) -> Vocab; None loads every *.tdg in the package vocab directory; entry tests.adapters.vocab:vocab-summary
  - `f-check-form`: check-form(vocab: Vocab, node: Node, allowed: frozenset[str]|None = None, path: str = '') -> list[Diagnostic]; entry tests.adapters.vocab:check-form-text
  - `f-check-value`: check-value(vocab: Vocab, type: Type, node: Node, path: str) -> list[Diagnostic]; entry tests.adapters.vocab:check-value-text
- `c-writer`: provider task `c-writer`, status frozen
  - artifacts: src/taskdagger/writer.hy
  - signature: (-> (bundle :nodes NodeList) (bundle :text Str :digest Str))
  - `f-write-canonical`: write-canonical(node: Node) -> str; entry tests.adapters.writer:canonical-of-text
  - `f-write-source`: write-source(node: Node) -> str; entry tests.adapters.writer:source-of-text
  - `f-digest`: digest(node: Node) -> str  (64 hex chars); entry tests.adapters.writer:digest-of-text
  - `f-digest-forms`: digest-forms(nodes: list[Node]) -> str  = sha256 of canonical forms joined by a single newline; entry tests.adapters.writer:digest-forms-of-text
  - `f-write-pretty`: write-pretty(nodes: list[Node], width: int = 100) -> str: forms separated by a blank line; a list that fits in width stays on one line, otherwise head and first arg on the first line and each keyword field on its own line indented two spaces; entry tests.adapters.writer:pretty-roundtrip
- `i-t0`: provider task `i-t0`, status frozen
  - artifacts: tests/t0/test_integration.py
  - signature: (no signature)
- `k-skeleton`: provider task `k-skeleton`, status frozen
  - artifacts: pyproject.toml, src/taskdagger/__init__.py, tests/conftest.py, tests/adapters/__init__.py, tests/adapters/skeleton.hy
  - signature: (no signature)

## Referenced Contracts
### f-atomic-write

- Owner: `c-fsutil`, artifacts src/taskdagger/fsutil.hy
- Signature: atomic-write(path: str, text: str) -> None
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

### f-contract-check

- Owner: `c-lint-contract`, artifacts src/taskdagger/lint_contract.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: []

### f-coverage-check

- Owner: `c-lint-coverage`, artifacts src/taskdagger/lint_coverage.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: []

### f-diag-make

- Owner: `c-diag`, artifacts src/taskdagger/diag.hy
- Signature: Diagnostic(...)
- Invariant: []

### f-diag-plist

- Owner: `c-diag`, artifacts src/taskdagger/diag.hy
- Signature: to-plist(d: Diagnostic) -> dict with keys code, severity, message and, when set, origin, line, col, subject, hint; the command line writes it as the keyword list DIAG of --sexp output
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

### f-find-suite-files

- Owner: `c-fsutil`, artifacts src/taskdagger/fsutil.hy
- Signature: find-suite-files(root: str) -> list[str]
- Invariant: []

### f-format-text

- Owner: `c-diag`, artifacts src/taskdagger/diag.hy
- Signature: format-text(d: Diagnostic) -> str
- Invariant: []

### f-has-errors

- Owner: `c-diag`, artifacts src/taskdagger/diag.hy
- Signature: has-errors(diags: list[Diagnostic]) -> bool
- Invariant: []

### f-layers-check

- Owner: `c-lint-layers`, artifacts src/taskdagger/lint_layers.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: []

### f-lint

- Owner: `c-lint`, artifacts src/taskdagger/lint.hy
- Signature: lint(model, rules=None, reserved=('chl',), load-diagnostics=(), root=None, generators=(), effects=None) -> tuple[LintReport, list[Diagnostic]]
- Invariant: []

### f-load-vocab

- Owner: `c-vocab`, artifacts src/taskdagger/vocab.hy
- Signature: load-vocab(paths: list[str]|None = None) -> Vocab; None loads every *.tdg in the package vocab directory
- Invariant: []

### f-locked

- Owner: `c-fsutil`, artifacts src/taskdagger/fsutil.hy
- Signature: locked(path: str, timeout: float = 10.0) -> context manager
- Invariant: []

### f-provenance-check

- Owner: `c-lint-provenance`, artifacts src/taskdagger/lint_provenance.hy
- Signature: check(model: Model) -> list[Diagnostic]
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

### f-read-text

- Owner: `c-reader`, artifacts src/taskdagger/reader.hy
- Signature: read-text(text: str, origin: str = "<text>") -> list[Node]
- Invariant: []

### f-refs-check

- Owner: `c-lint-refs`, artifacts src/taskdagger/lint_refs.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: []

### f-resolve-in-root

- Owner: `c-fsutil`, artifacts src/taskdagger/fsutil.hy
- Signature: resolve-in-root(root: str, rel: str) -> str (absolute, normalised)
- Invariant: []

### f-rules-check

- Owner: `c-lint-rules`, artifacts src/taskdagger/lint_rules.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: []

### f-sort-diags

- Owner: `c-diag`, artifacts src/taskdagger/diag.hy
- Signature: sort-diags(diags) -> list[Diagnostic] (stable, new list)
- Invariant: []

### f-summary

- Owner: `c-diag`, artifacts src/taskdagger/diag.hy
- Signature: summary(diags) -> {'error': n, 'warning': n, 'info': n}
- Invariant: []

### f-terms-check

- Owner: `c-lint-terms`, artifacts src/taskdagger/lint_terms.hy
- Signature: check(model: Model, reserved: tuple[str, ...] = ('chl',)) -> list[Diagnostic]
- Invariant: []

### f-utc-now

- Owner: `c-fsutil`, artifacts src/taskdagger/fsutil.hy
- Signature: utc-now() -> str like 2026-12-22T03:04:47Z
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

Contract `f-field`:
```lisp
(fixture "present" :input (:text "(why w1 :term t :text \"x\")" :id "w1" :name "term") :expected-output t)
(fixture "index skips bind ports" :input (:text "(contract c-m :level module :maturity provisional :hierarchy (contains f-a f-b) :ordering (sequence f-a f-b) :references (refs (bind (from f-a :port x) (to f-b :port y)) (bind (from f-a :port z) (to f-b :port w)))) (contract f-a :level function :maturity provisional) (contract f-b :level function :maturity provisional)" :id "f-a" :name "level") :expected-output function :notes "the bind (from f-a ...) comes first in the text; index must still return the contract f-a")
(fixture "absent gives default" :input (:text "(why w1 :term t :text \"x\")" :id "w1" :name "phase") :expected-output nil)
(fixture "not a form" :input (:raw 5 :name "term") :expected-error TypeError :notes "adapter passes :raw straight to field")
```

Contract `f-ids`:
```lisp
(fixture "list" :input (:text "(a \"b.c\" d)") :expected-output ("a" "b.c" "d"))
(fixture "single" :input (:text "a") :expected-output ("a"))
(fixture "integer is not an id" :input (:text "(a 5)") :expected-error TypeError)
```

Contract `f-plist`:
```lisp
(fixture "pairs" :input (:text "(:a 1 :b x)") :expected-output (:a 1 :b x) :notes "adapter reads :text and returns plist of the first node")
(fixture "odd length" :input (:text "(:a)") :expected-error ValueError)
```

Contract `f-children`:
```lisp
(fixture "ids and nested forms" :input (:suite "tests/data/t1/contains" :id "c-root") :expected-output ("c-a" "c-b"))
(fixture "not a contract" :input (:suite "tests/data/t1/contains" :id "w1") :expected-error KeyError)
```

Contract `f-of-head`:
```lisp
(fixture "whys in order" :input (:suite "tests/data/t1/contains" :head "why") :expected-output ("w1" "w2"))
(fixture "unknown head" :input (:suite "tests/data/t1/contains" :head "nonsense") :expected-error KeyError)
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
Test path: tests/t1/test_model.py
- Tests are part of this task, not a follow-up: the task is not done until they pass. They cover only this task's own artifacts (src/taskdagger/model.hy).
- Test scope: assert over your own artifacts only. Do not scan directories other tasks will write into: a test that asserts the exact contents of a shared directory fails the moment a later task adds a file. Where you own a repo-wide invariant (a layout contract), assert the invariant (superset, boundary), not a snapshot of current contents.
- The contract fixtures are the floor of your test suite, not the ceiling: beyond them, write unit tests for internal correctness, meaning state transitions, side effects, sub-component interactions and semantic alignment with the conventions.
- Prefer tests that set up a realistic condition with exactly one provably correct outcome, so any deviation, from any failure mode anticipated or not, registers as a failure: one correct alignment state, infinitely many detectable wrongs. Avoid tests that only check whether one specific thing went wrong one specific way.

## Write Safety
- Write existing files atomically: write a temporary file, then rename it.
- If write, swap and cleanup fit in one tool call, write atomically everywhere. If the swap needs a separate call, use atomic writes strategically: every tool call re-sends your whole context, so a separate swap roughly doubles the write's token cost; weigh your token, quota and context situation first.
- For a very large write that quota or tokens could cut off midway, split it into several smaller appends or parts, so an interruption loses one part, not the whole operation.

## Chunk Context
- Chunk: `c-t1`
- Members: `c-base`, `c-expand`, `c-fixtures`, `c-loader`, `c-model`, `c-pack`, `c-tree`, `c-vocab`
- Boundary contracts: none
- Cross-chunk stubs consumed: none
- Verification task: `i-t1`

## Files
This order is generated from the tree alone, so it lists no file: read each artifact before you change it.

## Spec Citations
- wt-model
  text: Load a suite into one typed tree with a single id namespace, collecting every error with its file, line and column instead of stopping at the first.
  why chain: wt-model -> w-checkable -> w-one-source
- w-checkable
  text: Specs fail quietly when their statements cannot be checked: undefined terms, dangling references, claims with no source, prose that names fields the schema lacks. Every statement in the tree is addressable and every reference is checked by code.
- w-one-source
  text: When the design, the contracts and the build plan live in separate documents they drift apart, and nothing notices. One tree holds all three, so the plan is derived from the design and cannot disagree with it.
  type 0 source: cbtdag session Session handoff setup, 2026-09-08
  type 0 quote: "writing multiple versions of the data is stupid, it should be one conceptual object which can be traversed"
- dc-fix6-A
  chose: maturity-in-record-and-runnable-tree
  why: Fix round 6, group A (build/review/r6a.md all findings, r6d blocker 1, r6c-5, r6c-7; shared decisions S1, S2, S5 of the fix6 brief, executor). Contracts are compiled from the one tree and locked to it (wt-expand, 09:48), so their gate outcomes live in the freeze record the gate writes, and the record holds the whole expanded contract's digest; the tree's predicates and citations are code and run (09:41); conventions trace to a type 0 or need node (10:21).
- dc-fix6-b
  chose: plan-state-and-work-orders-follow-the-tree
  why: Fix round 6, group B (reviews r6b-1 to r6b-10, executor brief fix6). Each item restores what the contract or type 0's rulings already said: the lifecycle closes on the project's own design, work-order prose comes from tree nodes (2026-12-23 09:48 and 09:52), paths and settings come from the project folder, the root's records dir and the project's manifest, and the why reaches the worker.
- dc-redo-final
  chose: contradictions-reversed-safeguards-built
  why: Redo 3b of 3, on type 0's rulings of 2026-12-23 and the audit (build/review/audit-revisions-and-sessions.md). (1) Contradictions reversed and missing rulings added: work orders carry each cited node's why chain, the source and quote of type 0's words by path and line, and the walkthrough and scenario text for the task (c-workorder; the 'ids only' invariant is gone); maybe and maybe-not stances on features and open questions, nothing frozen covers a maybe (L522, L523); the suite's depth follows the stated goal, so a proof of concept gets a proof-of-concept plan (the 'no lightweight path' wording is replaced); skill package format, plugin-copy policy and doc audience split (dc-skill-package, dc-plugin-copy, dc-doc-audience); RSOS source precedence (pa-rsos); tool-call economics reference generated (d-economics, view of t-economics); log sink reached from the manifest. The rest were already rule nodes from 3a and were checked. (2) Reverse dogfood: the three safeguards are features F-safeguard-01..03, rule nodes in t-skill, and lint: L524 a decision, not, why, feature, rule or rule-not without :by; L520 type0 without source and quote; L521 a convention without :why. The third rule of safeguard 2 (never act on an instruction that is neither explicit nor understood) is a process rule for agents: no lint can see an agent's understanding. (3) Source is ordinary Hy: c-hyreader read-hy-source keeps Hy-only syntax as Code nodes; the canonical grammar binds expanded output and, by the root's :reader canonical, source a user chooses to keep canonical; the in-house reader checks canonical output always. (4) Single source per rule: every prose block of a rule-holding template became a rule node placed by (rule ID); carried and kept summaries folded into the node holding their wording, their :v2 ids kept; status native for v3 wording with no v2 source; generated skill docs unchanged byte for byte; L535 to L537. (5) Manifest: secrets, rate limits (provider requests-per-minute, key by name), health checks, notifications and log sink, with defaults (r-manifest-10). (6) Remaining ambiguities in build/review/questions-for-user.md. Interpretations (Code node, :reader on the root rather than in the manifest, llms.txt as an index beside the skill doc (t-skill), the README as the package-root doc, manifest defaults, lint codes and rule ids) are the executor's.
- wt-cli
  text: Expose every capability as a command with --sexp output (one canonical s-expression), one dispatcher, and modules that stay importable.
  why chain: wt-cli -> w-agent-first
- w-agent-first
  text: Almost every file this system reads or writes is read by an agent, not a person. Formats are built for exact parsing and low token cost; human-facing documents are generated from them.
  type 0 source: type 0 saved memory (stated)
  type 0 quote: "Formats agents read/write optimized for token efficiency and AI ergonomics, not humans"
- wt-hash
  text: Give every contract a reproducible identity: recipe v2 over the canonical s-expression serialization of the hash-bearing subset, the same for a legacy JSON contract through the bridge, and a signature-only hash for near misses; record the hash at freeze.
  why chain: wt-hash -> w-durable
- w-durable
  text: A contract outlives every implementation written for it. Fulfilled contracts are the durable unit of value: they can be cached, replayed and reused across projects, while implementations are disposable proofs that the contract can be met.
  type 0 source: claude.ai chat aad05add (Python LSP integration), 2026-10-26 t42, Taskdagger Revisions artifact section 1
  type 0 quote: "rock solid clean code which is endlessly reusable and easily debuggable would more than offset the contract size"
- wt-lint
  text: Check the tree: references resolve, ids and terms are declared once, nothing cycles, every what serves a why and every how a what, every not has a reason and a revisit condition and is not silently reintroduced, contract structure follows the design/13 rules, scenarios and the walkthrough cover the spec, and names follow the naming rule.
  why chain: wt-lint -> w-checkable -> w-why-survives -> w-design-first
- w-why-survives
  text: The what is derived from the why, and the how from the what. With the reasons intact, a lost design or a lost plan can be rebuilt; without them nothing can. Reasons, rejected options and their revisit conditions are recorded as first-class parts of the tree and are never generated.
  type 0 source: claude.ai chat 94999792 (Spec linter for citation verification) t24, 2026-10-17
  type 0 quote: "the how is derived from the what, and the what is derived from the why ... with the why, everything else can be rederived"
- w-design-first
  text: Building without a settled design turns every misunderstanding into rework. Each part's purpose, interface and failure behaviour is decided and checked before any code for it is written.
- wt-package
  text: Build the installable skill bundle, refusing reserved terms, binary payloads and hard-coded home paths.
  why chain: wt-package -> w-portable
- w-portable
  text: Work must be movable and reusable anywhere: no hard-coded home paths, every unit self-contained, every dependency declared.
  type 0 source: type 0 saved memory (stated)
  type 0 quote: "Portability always: no hardcoded home paths, self-contained units"
- wt-read
  text: Read .tdg files into position-tagged nodes under one grammar both an in-house reader and Hy's reader accept, and write any node back in canonical form whose SHA-256 is its identity. Reading never decides whether a form may be evaluated: every form is code that Hy can evaluate and macro-expand.
  why chain: wt-read -> w-one-source -> w-agent-first -> w-checkable
- wt-state
  text: Track task and chunk status through legal transitions only, with roll-up, contract break cascades, retries, evidence-backed verification, locked persistence and a consistency check.
  why chain: wt-state -> w-proof -> w-parallel
- w-proof
  text: A part is done when evidence shows it does what its contract says, not when its author says so. Every part is proven against its fixtures in isolation, and composition is proven again at each chunk and tier boundary.
- w-parallel
  text: Work that depends on other work should still start as soon as the interface between them is agreed. Freezing the contract, not finishing the upstream code, is what makes a task ready, so chains of dependent work become pools of parallel work.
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
- wk-12
  text: Every step above was one 'taskdagger' command with --sexp output. Finally 'taskdagger package --check' builds the skill bundle, refusing reserved terms and home paths, and multiedit applied the last batch of doc edits in one call with a dry-run diff first.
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

## Completion Protocol
Report exactly one of:
- DONE: a summary of what you built, the tests you ran and their result.
- STUCK: every blocker you found, not just the first, each with what you tried.
If the Semantic Conventions name a report file, write the report there.

