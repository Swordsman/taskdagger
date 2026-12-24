# Work Order: c-hyreader

Generated: suite a54b79e97f4d82c0

## Contract Hash
Full: 84419dbd775d57c2369c88b9be33a088071305405aa3b65729e57c3516e420ec
Short: 84419dbd775d57c2
Archive: not consulted; build from scratch.

## Task
- ID: `c-hyreader`
- Kind: build
- Description: Reader built on hy.read-many: reads ordinary Hy source into nodes (read-hy-source), and proves canonical text means the same to Hy as to the in-house reader (read-hy, dual-check).
- Artifacts: src/taskdagger/hyreader.hy
- Yours to create or modify: src/taskdagger/hyreader.hy, tests/t0/test_hyreader.py
- Chunk: `c-t0`

## Acceptance Criteria
Run every command from the project folder, the folder that holds design/.
1. Every fixture passes: `taskdagger --suite design contract-validate ID` reports every fixture ok for each of f-read-hy, f-read-hy-source, f-dual-check.
2. The tests at tests/t0/test_hyreader.py pass, run with the test command the Semantic Conventions give; they include every fixture above plus tests of your own.
3. You do not edit design/: `taskdagger --suite design expand --check` and `taskdagger --suite design lint` still report no errors.
4. Your code uses only the contracts listed under Dependency Contracts and Referenced Contracts, the standard library and what the Semantic Conventions allow.
5. You create or modify only the paths listed as yours under Task.

## Mode
validated: every fixture of the contracts above must pass before you report done.

## Contract
Frozen. Implement exactly these; they are the whole specification.

```lisp
(contract c-hyreader
  :level module
  :maturity frozen
  :for (wt-read)
  :covers ("F-reader-02" "F-reader-05")
  :interface (interface
               :description "Reader built on hy.read-many: reads ordinary Hy source into nodes (read-hy-source), and proves canonical text means the same to Hy as to the in-house reader (read-hy, dual-check)."
               :signature (-> (bundle :text Str :origin Str) (bundle :diagnostics DiagList))
               :invariants ("read-hy converts Hy models to nodes: Symbol->Sym, Keyword->Kw, String->Str, Integer->Int, Expression->SList; any other model (float, list [], dict {}, complex, bytes, f-string) raises ReadError R100." "read-hy-source and dual-check use c-reader read-text and its ReadError (c-reader is a required contract)."
                             "read-hy only reads; compiling and evaluating are out of scope here."
                             "read-hy-source(text, origin) reads ordinary Hy: Symbol, Keyword, String, Integer and Expression map as read-hy does (a quasiquote, unquote or unquote-splice reader form becomes an SList headed by that symbol); every other model (bracket list, dict, float, f-string, bytes, complex) becomes Code with its source text. It never raises R100. read-hy and dual-check stay canonical-only."
                             "dual-check returns [] when both readers give equal nodes, R200 when they differ (subject = first differing path), and R201 when exactly one reader fails.")
               :side-effects (none))
  :hierarchy (contains f-read-hy f-read-hy-source f-dual-check)
  :task (task
          :kind build
          :test-path "tests/t0/test_hyreader.py"
          :artifacts ("src/taskdagger/hyreader.hy")))
(contract f-read-hy
  :level function
  :maturity frozen
  :for (wt-read)
  :interface (interface
               :signature "read-hy(text: str, origin: str = \"<text>\") -> list[Node]"
               :side-effects (none)
               :entry "taskdagger.hyreader:read-hy")
  :fixtures ((fixture "same atoms" :input (:text "(a :k \"s\" -12)") :expected-output ((a :k "s" -12))) (fixture "hy list refused"
                                                                                                          :input (:text "[1 2]")
                                                                                                          :expected-error (ReadError "R100"))))
(contract f-read-hy-source
  :level function
  :maturity frozen
  :for (wt-read)
  :interface (interface
               :signature "read-hy-source(text: str, origin: str = \"<text>\") -> list[Node]"
               :side-effects (none)
               :entry "tests.adapters.hyreader:source-kinds"
               :description "adapter reads :text and returns the node-kind of each item of the first form")
  :fixtures ((fixture "ordinary hy kept" :input (:text "(m :k \"s\" [1 2] `(a ~b))") :expected-output ("sym" "kw" "str" "code" "list")) (fixture "canonical text reads the same"
                                                                                                                                          :input (:text "(a :k \"s\" -12)")
                                                                                                                                          :expected-output ("sym" "kw"
                                                                                                                                                             "str"
                                                                                                                                                             "int"))
              (fixture "text not str" :input (:text 5) :expected-error TypeError)))
(contract f-dual-check
  :level function
  :maturity frozen
  :for (wt-read)
  :interface (interface
               :signature "dual-check(text: str, origin: str = \"<text>\") -> list[Diagnostic]"
               :side-effects (none)
               :entry "taskdagger.hyreader:dual-check")
  :fixtures ((fixture "agree" :input (:text "(suite s :title \"t\")") :expected-output ()) (fixture "only in-house refuses"
                                                                                             :input (:text "a.b")
                                                                                             :expected-output ((Diagnostic :code "R201" :severity error :subject "<text>")))))
```

## Dependency Contracts
- `c-writer`: provider task `c-writer`, status frozen
  - artifacts: src/taskdagger/writer.hy
  - signature: (-> (bundle :nodes NodeList) (bundle :text Str :digest Str))
  - `f-write-canonical`: write-canonical(node: Node) -> str; entry tests.adapters.writer:canonical-of-text
  - `f-write-source`: write-source(node: Node) -> str; entry tests.adapters.writer:source-of-text
  - `f-digest`: digest(node: Node) -> str  (64 hex chars); entry tests.adapters.writer:digest-of-text
  - `f-digest-forms`: digest-forms(nodes: list[Node]) -> str  = sha256 of canonical forms joined by a single newline; entry tests.adapters.writer:digest-forms-of-text
  - `f-write-pretty`: write-pretty(nodes: list[Node], width: int = 100) -> str: forms separated by a blank line; a list that fits in width stays on one line, otherwise head and first arg on the first line and each keyword field on its own line indented two spaces; entry tests.adapters.writer:pretty-roundtrip

## Referenced Contracts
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

### f-digest

- Owner: `c-writer`, artifacts src/taskdagger/writer.hy
- Signature: digest(node: Node) -> str  (64 hex chars)
- Invariant: []

### f-digest-forms

- Owner: `c-writer`, artifacts src/taskdagger/writer.hy
- Signature: digest-forms(nodes: list[Node]) -> str  = sha256 of canonical forms joined by a single newline
- Invariant: []

### f-field

- Owner: `c-model`, artifacts src/taskdagger/model.hy
- Signature: field(form: Form, name: str, default=None) -> Node|default
- Invariant: []

### f-layers-check

- Owner: `c-lint-layers`, artifacts src/taskdagger/lint_layers.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: []

### f-provenance-check

- Owner: `c-lint-provenance`, artifacts src/taskdagger/lint_provenance.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: []

### f-read-file

- Owner: `c-reader`, artifacts src/taskdagger/reader.hy
- Signature: read-file(path: str) -> list[Node]; origin is path exactly as given; file decoded as UTF-8 (UnicodeDecodeError propagates)
- Invariant: []

### f-read-text

- Owner: `c-reader`, artifacts src/taskdagger/reader.hy
- Signature: read-text(text: str, origin: str = "<text>") -> list[Node]
- Invariant: []

### f-refs-check

- Owner: `c-lint-refs`, artifacts src/taskdagger/lint_refs.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: []

### f-rules-check

- Owner: `c-lint-rules`, artifacts src/taskdagger/lint_rules.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: []

### f-terms-check

- Owner: `c-lint-terms`, artifacts src/taskdagger/lint_terms.hy
- Signature: check(model: Model, reserved: tuple[str, ...] = ('chl',)) -> list[Diagnostic]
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

Contract `f-read-hy`:
```lisp
(fixture "same atoms" :input (:text "(a :k \"s\" -12)") :expected-output ((a :k "s" -12)))
(fixture "hy list refused" :input (:text "[1 2]") :expected-error (ReadError "R100"))
```

Contract `f-read-hy-source`:
```lisp
(fixture "ordinary hy kept" :input (:text "(m :k \"s\" [1 2] `(a ~b))") :expected-output ("sym" "kw" "str" "code" "list"))
(fixture "canonical text reads the same" :input (:text "(a :k \"s\" -12)") :expected-output ("sym" "kw" "str" "int"))
(fixture "text not str" :input (:text 5) :expected-error TypeError)
```

Contract `f-dual-check`:
```lisp
(fixture "agree" :input (:text "(suite s :title \"t\")") :expected-output ())
(fixture "only in-house refuses" :input (:text "a.b") :expected-output ((Diagnostic :code "R201" :severity error :subject "<text>")))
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
Test path: tests/t0/test_hyreader.py
- Tests are part of this task, not a follow-up: the task is not done until they pass. They cover only this task's own artifacts (src/taskdagger/hyreader.hy).
- Test scope: assert over your own artifacts only. Do not scan directories other tasks will write into: a test that asserts the exact contents of a shared directory fails the moment a later task adds a file. Where you own a repo-wide invariant (a layout contract), assert the invariant (superset, boundary), not a snapshot of current contents.
- The contract fixtures are the floor of your test suite, not the ceiling: beyond them, write unit tests for internal correctness, meaning state transitions, side effects, sub-component interactions and semantic alignment with the conventions.
- Prefer tests that set up a realistic condition with exactly one provably correct outcome, so any deviation, from any failure mode anticipated or not, registers as a failure: one correct alignment state, infinitely many detectable wrongs. Avoid tests that only check whether one specific thing went wrong one specific way.

## Write Safety
- Write existing files atomically: write a temporary file, then rename it.
- If write, swap and cleanup fit in one tool call, write atomically everywhere. If the swap needs a separate call, use atomic writes strategically: every tool call re-sends your whole context, so a separate swap roughly doubles the write's token cost; weigh your token, quota and context situation first.
- For a very large write that quota or tokens could cut off midway, split it into several smaller appends or parts, so an interruption loses one part, not the whole operation.

## Chunk Context
- Chunk: `c-t0`
- Members: `c-diag`, `c-fsutil`, `c-hyreader`, `c-nodes`, `c-reader`, `c-writer`, `k-skeleton`
- Boundary contracts: none
- Cross-chunk stubs consumed: none
- Verification task: `i-t0`

## Files
This order is generated from the tree alone, so it lists no file: read each artifact before you change it.

## Spec Citations
- wt-read
  text: Read .tdg files into position-tagged nodes under one grammar both an in-house reader and Hy's reader accept, and write any node back in canonical form whose SHA-256 is its identity. Reading never decides whether a form may be evaluated: every form is code that Hy can evaluate and macro-expand.
  why chain: wt-read -> w-one-source -> w-agent-first -> w-checkable
- w-one-source
  text: When the design, the contracts and the build plan live in separate documents they drift apart, and nothing notices. One tree holds all three, so the plan is derived from the design and cannot disagree with it.
  type 0 source: cbtdag session Session handoff setup, 2026-09-08
  type 0 quote: "writing multiple versions of the data is stupid, it should be one conceptual object which can be traversed"
- w-agent-first
  text: Almost every file this system reads or writes is read by an agent, not a person. Formats are built for exact parsing and low token cost; human-facing documents are generated from them.
  type 0 source: type 0 saved memory (stated)
  type 0 quote: "Formats agents read/write optimized for token efficiency and AI ergonomics, not humans"
- w-checkable
  text: Specs fail quietly when their statements cannot be checked: undefined terms, dangling references, claims with no source, prose that names fields the schema lacks. Every statement in the tree is addressable and every reference is checked by code.
- dc-fix6-A
  chose: maturity-in-record-and-runnable-tree
  why: Fix round 6, group A (build/review/r6a.md all findings, r6d blocker 1, r6c-5, r6c-7; shared decisions S1, S2, S5 of the fix6 brief, executor). Contracts are compiled from the one tree and locked to it (wt-expand, 09:48), so their gate outcomes live in the freeze record the gate writes, and the record holds the whole expanded contract's digest; the tree's predicates and citations are code and run (09:41); conventions trace to a type 0 or need node (10:21).
- wt-hash
  text: Give every contract a reproducible identity: recipe v2 over the canonical s-expression serialization of the hash-bearing subset, the same for a legacy JSON contract through the bridge, and a signature-only hash for near misses; record the hash at freeze.
  why chain: wt-hash -> w-durable
- w-durable
  text: A contract outlives every implementation written for it. Fulfilled contracts are the durable unit of value: they can be cached, replayed and reused across projects, while implementations are disposable proofs that the contract can be met.
  type 0 source: claude.ai chat aad05add (Python LSP integration), 2026-10-26 t42, Taskdagger Revisions artifact section 1
  type 0 quote: "rock solid clean code which is endlessly reusable and easily debuggable would more than offset the contract size"
- wk-02
  text: 'taskdagger lint --suite greeter' reads every .tdg file with the in-house reader, checks each form against the vocabulary, and builds one tree. A typo ':fro (w1)' is reported as V006 with file, line and column, and the run still lists every other finding.
- wk-04
  text: Module contracts c-format and c-print are written with function contracts f-format-name (happy: (:name "ada") gives "Ada"; error: (:name 5) raises TypeError). freeze-check passes; freeze records hash-v2; generate-stub writes a stub that returns "Ada" for that input so c-print can build first.
- sc-broken-boundary
  text: A provider discovers mid-build that a frozen boundary contract is wrong. break-contract blocks every consumer task that is not completed and flags the verified chunk; the contract is fixed through provisional back to frozen with a new hash; the consumers unblock and re-run against the new fixtures.

## Completion Protocol
Report exactly one of:
- DONE: a summary of what you built, the tests you ran and their result.
- STUCK: every blocker you found, not just the first, each with what you tried.
If the Semantic Conventions name a report file, write the report there.

