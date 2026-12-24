# Work Order: c-writer

Generated: suite 63a295f467619c3b

## Contract Hash
Full: a2e459d0d00a9d99f8819ffde65f41df0ca38dd80b3d8c227530fce6a2f58d98
Short: a2e459d0d00a9d99
Archive: not consulted; build from scratch.

## Task
- ID: `c-writer`
- Kind: build
- Description: Canonical and pretty serialisation of nodes, and node identity.
- Artifacts: src/taskdagger/writer.hy
- Yours to create or modify: src/taskdagger/writer.hy, tests/t0/test_writer.py
- Chunk: `c-t0`

## Acceptance Criteria
Run every command from the project folder, the folder that holds design/.
1. Every fixture passes: `taskdagger --suite design contract-validate ID` reports every fixture ok for each of f-write-canonical, f-write-source, f-digest, f-digest-forms, f-write-pretty.
2. The tests at tests/t0/test_writer.py pass, run with the test command the Semantic Conventions give; they include every fixture above plus tests of your own.
3. You do not edit design/: `taskdagger --suite design expand --check` and `taskdagger --suite design lint` still report no errors.
4. Your code uses only the contracts listed under Dependency Contracts and Referenced Contracts, the standard library and what the Semantic Conventions allow.
5. You create or modify only the paths listed as yours under Task.

## Mode
validated: every fixture of the contracts above must pass before you report done.

## Contract
Frozen. Implement exactly these; they are the whole specification.

```lisp
(contract c-writer
  :level module
  :maturity frozen
  :for (wt-read wt-hash)
  :covers ("F-reader-03")
  :interface (interface
               :description "Canonical and pretty serialisation of nodes, and node identity."
               :signature (-> (bundle :nodes NodeList) (bundle :text Str :digest Str))
               :invariants ("write-canonical refuses text that would not read back as the same node: a Sym must be non-empty, use symbol characters only and not read as a number, by the in-house reader or by Hy (Hy reads +1, NaN, Inf and 1e5 as numbers; dc-fix6-A); a Kw's text after the colon must be non-empty and use symbol characters only. Either raises WriteError W002 (subject = the text). Built nodes (bridge, to-data) therefore keep canonical identity." "read-text(write-canonical(n)) equals [n] for every node n."
                             "write-canonical is independent of positions, comments and source layout."
                             "Canonical strings escape only backslash, double quote, newline and tab; any other character below U+0020, or U+007F, raises WriteError W001."
                             "write-canonical refuses a Code node with WriteError W003 (subject = its text): Hy-only syntax never reaches canonical output (c-nodes)."
                             "write-source(node) is write-canonical except that a Code node is written as hy.repr of its Hy model, which is layout-free too. It is for the identity of source text (the suite digest of expansion output), where macro bodies may hold Hy brackets, never for expanded output (dc-fix6-A)."
                             "digest is the full lowercase hex SHA-256 of the UTF-8 canonical bytes; display truncation is the caller's business."
                             "write-pretty output reads back to the same nodes, is deterministic and ends with one newline.")
               :side-effects (none))
  :hierarchy (contains f-write-canonical f-write-source f-digest f-digest-forms f-write-pretty)
  :task (task
          :kind build
          :test-path "tests/t0/test_writer.py"
          :artifacts ("src/taskdagger/writer.hy")))
(contract f-write-canonical
  :level function
  :maturity frozen
  :for (wt-read)
  :interface (interface
               :signature "write-canonical(node: Node) -> str"
               :side-effects (none)
               :entry "tests.adapters.writer:canonical-of-text")
  :fixtures ((fixture "numeric symbol refused" :input (:sym "12") :expected-error (WriteError "W002") :notes "adapter builds Sym with that text and writes it") (fixture "symbol with space refused"
                                                                                                                                                                  :input (:sym "a b")
                                                                                                                                                                  :expected-error (WriteError "W002"))
              (fixture "empty keyword refused" :input (:kw "") :expected-error (WriteError "W002"))
              (fixture "layout collapses"
                :input (:text "( a\n  :k   \"x\"  ; c\n (b) )")
                :expected-output "(a :k \"x\" (b))")
              (fixture "escapes" :input (:text "\"a\\\"b\\n\"") :expected-output "\"a\\\"b\\n\"")
              (fixture "empty list" :input (:text "()") :expected-output "()")
              (fixture "control character"
                :input (:codepoint 1)
                :expected-error (WriteError "W001")
                :notes "adapter builds a Str holding that one code point and writes it")
              (fixture "Code node refused"
                :input (:code "[1 2]")
                :expected-error (WriteError "W003")
                :notes "adapter builds Code(None, that text) and writes it")
              (fixture "symbol Hy reads as a number refused"
                :input (:sym "+1")
                :expected-error (WriteError "W002"))
              (fixture "symbol Hy reads as a float refused"
                :input (:sym "NaN")
                :expected-error (WriteError "W002"))))
(contract f-write-source
  :level function
  :maturity frozen
  :for (wt-hash)
  :interface (interface
               :signature "write-source(node: Node) -> str"
               :side-effects (none)
               :entry "tests.adapters.writer:source-of-text"
               :description "adapter writes the form in :text, or (wrap CODE) where CODE is a Code node holding Hy's read of :code with :code's own layout")
  :fixtures ((fixture "bracket list as Hy sees it" :input (:code "[x   id]") :expected-output "(wrap '[x id])") (fixture "canonical nodes as write-canonical"
                                                                                                                  :input (:text "(a  :k \"x\")")
                                                                                                                  :expected-output "(a :k \"x\")")
              (fixture "Code refused by write-canonical is written"
                :input (:code "{1  2}")
                :expected-output "(wrap '{1 2})")
              (fixture "numeric symbol still refused"
                :input (:text "(a +1)")
                :expected-error (WriteError "W002")
                :notes "the in-house reader reads +1 as a symbol; Hy reads it as an Int")))
(contract f-digest
  :level function
  :maturity frozen
  :for (wt-hash)
  :interface (interface
               :signature "digest(node: Node) -> str  (64 hex chars)"
               :side-effects (none)
               :entry "tests.adapters.writer:digest-of-text")
  :fixtures ((fixture "layout-independent" :input (:text "(a  b)") :expected-output "SAME-AS (a b)" :notes "adapter compares digest('(a  b)') with digest('(a b)') and returns SAME-AS (a b) when equal") (fixture "non-node refused"
                                                                                                                                                                                                            :input (:py "1.5")
                                                                                                                                                                                                            :expected-error TypeError
                                                                                                                                                                                                            :notes "adapter passes ast.literal_eval(py) straight to digest")
              (fixture "known value"
                :input (:text "()")
                :expected-output "2e38e77b22c314a449e91fafed92a43826ac6aa403ae6a8acb6cf58239fbaf5d")))
(contract f-digest-forms
  :level function
  :maturity frozen
  :for (wt-hash)
  :interface (interface
               :signature "digest-forms(nodes: list[Node]) -> str  = sha256 of canonical forms joined by a single newline"
               :side-effects (none)
               :entry "tests.adapters.writer:digest-forms-of-text")
  :fixtures ((fixture "order matters" :input (:text "(a) (b)") :expected-output "DIFFERS-FROM (b) (a)") (fixture "empty"
                                                                                                          :input (:text "")
                                                                                                          :expected-output "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855")
              (fixture "a string is not a node list"
                :input (:py "'(a)'")
                :expected-error TypeError
                :notes "digest-forms requires a list or tuple")))
(contract f-write-pretty
  :level function
  :maturity frozen
  :for (wt-read)
  :interface (interface
               :signature "write-pretty(nodes: list[Node], width: int = 100) -> str: forms separated by a blank line; a list that fits in width stays on one line, otherwise head and first arg on the first line and each keyword field on its own line indented two spaces"
               :side-effects (none)
               :entry "tests.adapters.writer:pretty-roundtrip")
  :fixtures ((fixture "round trip" :input (:text "(why w1 :term t :text \"x\")") :expected-output true) (fixture "width must be positive"
                                                                                                          :input (:text "(a)"
                                                                                                                   :width 0)
                                                                                                          :expected-error ValueError)))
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
- `c-reader`: provider task `c-reader`, status frozen
  - artifacts: src/taskdagger/reader.hy
  - signature: (-> (bundle :text Str :origin Str) (bundle :nodes NodeList))
  - `f-read-text`: read-text(text: str, origin: str = "<text>") -> list[Node]; entry taskdagger.reader:read-text
  - `f-read-file`: read-file(path: str) -> list[Node]; origin is path exactly as given; file decoded as UTF-8 (UnicodeDecodeError propagates); entry taskdagger.reader:read-file

## Referenced Contracts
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

### f-diag-make

- Owner: `c-diag`, artifacts src/taskdagger/diag.hy
- Signature: Diagnostic(...)
- Invariant: []

### f-diag-plist

- Owner: `c-diag`, artifacts src/taskdagger/diag.hy
- Signature: to-plist(d: Diagnostic) -> dict with keys code, severity, message and, when set, origin, line, col, subject, hint; the command line writes it as the keyword list DIAG of --sexp output
- Invariant: []

### f-field

- Owner: `c-model`, artifacts src/taskdagger/model.hy
- Signature: field(form: Form, name: str, default=None) -> Node|default
- Invariant: []

### f-format-text

- Owner: `c-diag`, artifacts src/taskdagger/diag.hy
- Signature: format-text(d: Diagnostic) -> str
- Invariant: []

### f-has-errors

- Owner: `c-diag`, artifacts src/taskdagger/diag.hy
- Signature: has-errors(diags: list[Diagnostic]) -> bool
- Invariant: []

### f-plist

- Owner: `c-model`, artifacts src/taskdagger/model.hy
- Signature: plist(node: SList) -> dict[str, Node]
- Invariant: []

### f-read-file

- Owner: `c-reader`, artifacts src/taskdagger/reader.hy
- Signature: read-file(path: str) -> list[Node]; origin is path exactly as given; file decoded as UTF-8 (UnicodeDecodeError propagates)
- Invariant: []

### f-read-text

- Owner: `c-reader`, artifacts src/taskdagger/reader.hy
- Signature: read-text(text: str, origin: str = "<text>") -> list[Node]
- Invariant: []

### f-sort-diags

- Owner: `c-diag`, artifacts src/taskdagger/diag.hy
- Signature: sort-diags(diags) -> list[Diagnostic] (stable, new list)
- Invariant: []

### f-summary

- Owner: `c-diag`, artifacts src/taskdagger/diag.hy
- Signature: summary(diags) -> {'error': n, 'warning': n, 'info': n}
- Invariant: []

### f-to-data

- Owner: `c-fixtures`, artifacts src/taskdagger/fixtures.hy
- Signature: to-data(x) -> Node
- Invariant: []


## Fixtures
Every fixture must pass.

Contract `f-write-canonical`:
```lisp
(fixture "numeric symbol refused" :input (:sym "12") :expected-error (WriteError "W002") :notes "adapter builds Sym with that text and writes it")
(fixture "symbol with space refused" :input (:sym "a b") :expected-error (WriteError "W002"))
(fixture "empty keyword refused" :input (:kw "") :expected-error (WriteError "W002"))
(fixture "layout collapses" :input (:text "( a\n  :k   \"x\"  ; c\n (b) )") :expected-output "(a :k \"x\" (b))")
(fixture "escapes" :input (:text "\"a\\\"b\\n\"") :expected-output "\"a\\\"b\\n\"")
(fixture "empty list" :input (:text "()") :expected-output "()")
(fixture "control character" :input (:codepoint 1) :expected-error (WriteError "W001") :notes "adapter builds a Str holding that one code point and writes it")
(fixture "Code node refused" :input (:code "[1 2]") :expected-error (WriteError "W003") :notes "adapter builds Code(None, that text) and writes it")
(fixture "symbol Hy reads as a number refused" :input (:sym "+1") :expected-error (WriteError "W002"))
(fixture "symbol Hy reads as a float refused" :input (:sym "NaN") :expected-error (WriteError "W002"))
```

Contract `f-write-source`:
```lisp
(fixture "bracket list as Hy sees it" :input (:code "[x   id]") :expected-output "(wrap '[x id])")
(fixture "canonical nodes as write-canonical" :input (:text "(a  :k \"x\")") :expected-output "(a :k \"x\")")
(fixture "Code refused by write-canonical is written" :input (:code "{1  2}") :expected-output "(wrap '{1 2})")
(fixture "numeric symbol still refused" :input (:text "(a +1)") :expected-error (WriteError "W002") :notes "the in-house reader reads +1 as a symbol; Hy reads it as an Int")
```

Contract `f-digest`:
```lisp
(fixture "layout-independent" :input (:text "(a  b)") :expected-output "SAME-AS (a b)" :notes "adapter compares digest('(a  b)') with digest('(a b)') and returns SAME-AS (a b) when equal")
(fixture "non-node refused" :input (:py "1.5") :expected-error TypeError :notes "adapter passes ast.literal_eval(py) straight to digest")
(fixture "known value" :input (:text "()") :expected-output "2e38e77b22c314a449e91fafed92a43826ac6aa403ae6a8acb6cf58239fbaf5d")
```

Contract `f-digest-forms`:
```lisp
(fixture "order matters" :input (:text "(a) (b)") :expected-output "DIFFERS-FROM (b) (a)")
(fixture "empty" :input (:text "") :expected-output "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855")
(fixture "a string is not a node list" :input (:py "'(a)'") :expected-error TypeError :notes "digest-forms requires a list or tuple")
```

Contract `f-write-pretty`:
```lisp
(fixture "round trip" :input (:text "(why w1 :term t :text \"x\")") :expected-output true)
(fixture "width must be positive" :input (:text "(a)" :width 0) :expected-error ValueError)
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

## Composability Requirements
- Composability is structural, not cosmetic: single responsibility, independently testable, dependencies injected, state separate from computation, helpers extractable. The contract is the complexity budget.

## Testing Requirements
Test path: tests/t0/test_writer.py
- Tests are part of this task, not a follow-up: the task is not done until they pass. They cover only this task's own artifacts (src/taskdagger/writer.hy).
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
- wt-hash
  text: Give every contract a reproducible identity: recipe v2 over the canonical s-expression serialization of the hash-bearing subset, the same for a legacy JSON contract through the bridge, and a signature-only hash for near misses; record the hash at freeze.
  why chain: wt-hash -> w-durable
- w-durable
  text: A contract outlives every implementation written for it. Fulfilled contracts are the durable unit of value: they can be cached, replayed and reused across projects, while implementations are disposable proofs that the contract can be met.
  type 0 source: claude.ai chat aad05add (Python LSP integration), 2026-10-26 t42, Taskdagger Revisions artifact section 1
  type 0 quote: "rock solid clean code which is endlessly reusable and easily debuggable would more than offset the contract size"
- dc-fix6-A
  chose: maturity-in-record-and-runnable-tree
  why: Fix round 6, group A (build/review/r6a.md all findings, r6d blocker 1, r6c-5, r6c-7; shared decisions S1, S2, S5 of the fix6 brief, executor). Contracts are compiled from the one tree and locked to it (wt-expand, 09:48), so their gate outcomes live in the freeze record the gate writes, and the record holds the whole expanded contract's digest; the tree's predicates and citations are code and run (09:41); conventions trace to a type 0 or need node (10:21).
- dc-fix6-b
  chose: plan-state-and-work-orders-follow-the-tree
  why: Fix round 6, group B (reviews r6b-1 to r6b-10, executor brief fix6). Each item restores what the contract or type 0's rulings already said: the lifecycle closes on the project's own design, work-order prose comes from tree nodes (2026-12-23 09:48 and 09:52), paths and settings come from the project folder, the root's records dir and the project's manifest, and the why reaches the worker.
- dc-redo-final
  chose: contradictions-reversed-safeguards-built
  why: Redo 3b of 3, on type 0's rulings of 2026-12-23 and the audit (build/review/audit-revisions-and-sessions.md). (1) Contradictions reversed and missing rulings added: work orders carry each cited node's why chain, the source and quote of type 0's words by path and line, and the walkthrough and scenario text for the task (c-workorder; the 'ids only' invariant is gone); maybe and maybe-not stances on features and open questions, nothing frozen covers a maybe (L522, L523); the suite's depth follows the stated goal, so a proof of concept gets a proof-of-concept plan (the 'no lightweight path' wording is replaced); skill package format, plugin-copy policy and doc audience split (dc-skill-package, dc-plugin-copy, dc-doc-audience); RSOS source precedence (pa-rsos); tool-call economics reference generated (d-economics, view of t-economics); log sink reached from the manifest. The rest were already rule nodes from 3a and were checked. (2) Reverse dogfood: the three safeguards are features F-safeguard-01..03, rule nodes in t-skill, and lint: L524 a decision, not, why, feature, rule or rule-not without :by; L520 type0 without source and quote; L521 a convention without :why. The third rule of safeguard 2 (never act on an instruction that is neither explicit nor understood) is a process rule for agents: no lint can see an agent's understanding. (3) Source is ordinary Hy: c-hyreader read-hy-source keeps Hy-only syntax as Code nodes; the canonical grammar binds expanded output and, by the root's :reader canonical, source a user chooses to keep canonical; the in-house reader checks canonical output always. (4) Single source per rule: every prose block of a rule-holding template became a rule node placed by (rule ID); carried and kept summaries folded into the node holding their wording, their :v2 ids kept; status native for v3 wording with no v2 source; generated skill docs unchanged byte for byte; L535 to L537. (5) Manifest: secrets, rate limits (provider requests-per-minute, key by name), health checks, notifications and log sink, with defaults (r-manifest-10). (6) Remaining ambiguities in build/review/questions-for-user.md. Interpretations (Code node, :reader on the root rather than in the manifest, llms.txt as an index beside the skill doc (t-skill), the README as the package-root doc, manifest defaults, lint codes and rule ids) are the executor's.
- wt-lint
  text: Check the tree: references resolve, ids and terms are declared once, nothing cycles, every what serves a why and every how a what, every not has a reason and a revisit condition and is not silently reintroduced, contract structure follows the design/13 rules, scenarios and the walkthrough cover the spec, and names follow the naming rule.
  why chain: wt-lint -> w-checkable -> w-why-survives -> w-design-first
- w-why-survives
  text: The what is derived from the why, and the how from the what. With the reasons intact, a lost design or a lost plan can be rebuilt; without them nothing can. Reasons, rejected options and their revisit conditions are recorded as first-class parts of the tree and are never generated.
  type 0 source: claude.ai chat 94999792 (Spec linter for citation verification) t24, 2026-10-17
  type 0 quote: "the how is derived from the what, and the what is derived from the why ... with the why, everything else can be rederived"
- w-design-first
  text: Building without a settled design turns every misunderstanding into rework. Each part's purpose, interface and failure behaviour is decided and checked before any code for it is written.
- wt-model
  text: Load a suite into one typed tree with a single id namespace, collecting every error with its file, line and column instead of stopping at the first.
  why chain: wt-model -> w-checkable -> w-one-source
- wk-02
  text: 'taskdagger lint --suite greeter' reads every .tdg file with the in-house reader, checks each form against the vocabulary, and builds one tree. A typo ':fro (w1)' is reported as V006 with file, line and column, and the run still lists every other finding.
- wk-03
  text: The user adds whats for formatting and printing, each :for a why, and a how-not 'string concatenation in loops'. Lint now reports only L206 for a why nothing serves yet; adding a what for it clears the warning.
- wk-04
  text: Module contracts c-format and c-print are written with function contracts f-format-name (happy: (:name "ada") gives "Ada"; error: (:name 5) raises TypeError). freeze-check passes; freeze records hash-v2; generate-stub writes a stub that returns "Ada" for that input so c-print can build first.
- sc-greenfield
  text: A user starts a new project from a one-paragraph intent brief. scaffold-suite writes a suite that loads; the user adds whats, contracts and fixtures; lint reports each missing link until the tree is clean; freeze-check passes the boundary contracts; derive-plan gives tiers; ready lists the first wave; each worker gets a work order and reports done with tests; chunk verification records evidence; the bundle ships.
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

