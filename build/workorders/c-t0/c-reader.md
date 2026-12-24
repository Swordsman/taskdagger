# Work Order: c-reader

Generated: suite a54b79e97f4d82c0

## Contract Hash
Full: 47373b9cdaddfe3dbf85edd06212e7d575323f67ea088f0fe40d271d9668fda0
Short: 47373b9cdaddfe3d
Archive: not consulted; build from scratch.

## Task
- ID: `c-reader`
- Kind: build
- Description: In-house reader for the canonical grammar: lists, symbols (no dots), strings, integers, keywords, ; comments. It reads canonical text only: expanded output, records, and source when the root's :reader is canonical; ordinary Hy source is c-hyreader read-hy-source's.
- Artifacts: src/taskdagger/reader.hy
- Yours to create or modify: src/taskdagger/reader.hy, tests/t0/test_reader.py, tests/data/t0/two-forms.tdg, tests/data/t0/absent.tdg
- Chunk: `c-t0`

## Acceptance Criteria
Run every command from the project folder, the folder that holds design/.
1. Every fixture passes: `taskdagger --suite design contract-validate ID` reports every fixture ok for each of f-read-text, f-read-file.
2. The tests at tests/t0/test_reader.py pass, run with the test command the Semantic Conventions give; they include every fixture above plus tests of your own.
3. You do not edit design/: `taskdagger --suite design expand --check` and `taskdagger --suite design lint` still report no errors.
4. Your code uses only the contracts listed under Dependency Contracts and Referenced Contracts, the standard library and what the Semantic Conventions allow.
5. You create or modify only the paths listed as yours under Task.

## Mode
validated: every fixture of the contracts above must pass before you report done.

## Contract
Frozen. Implement exactly these; they are the whole specification.

```lisp
(contract c-reader
  :level module
  :maturity frozen
  :for (wt-read)
  :covers ("F-reader-01" "F-reader-02" "F-reader-04")
  :interface (interface
               :description "In-house reader for the canonical grammar: lists, symbols (no dots), strings, integers, keywords, ; comments. It reads canonical text only: expanded output, records, and source when the root's :reader is canonical; ordinary Hy source is c-hyreader read-hy-source's."
               :signature (-> (bundle :text Str :origin Str) (bundle :nodes NodeList))
               :invariants ("forbidden characters are checked in a token before numeric classification, so 1[ is R006, not R005." "read-text only reads: it never imports Hy, so the dual check stays independent of Hy. Evaluation is out of scope here; the reader only parses (reading never decides whether a form may be evaluated)."
                             "Every returned node carries the Pos of its first character."
                             "Symbol characters: ASCII letters, digits and - _ + * / < > = ! ? | % & $ ^; a symbol never starts with a digit and is never an integer."
                             "Integers match -?(0|[1-9][0-9]*); a leading zero, a decimal point or an exponent is error R005."
                             "Strings: escapes \\\" \\\\ \\n \\t only (else R004); raw newlines allowed; any Unicode allowed inside strings only."
                             "Outside strings and comments, any of [ ] { } ' ` , # ~ @ . or a non-ASCII character is error R006."
                             "Errors raise ReadError(code, message, pos): R001 unclosed list, R002 unexpected ), R003 unterminated string, R004 bad escape, R005 bad number, R006 forbidden character, R007 bare colon or empty keyword.")
               :side-effects (none))
  :hierarchy (contains f-read-text f-read-file)
  :task (task
          :kind build
          :test-path "tests/t0/test_reader.py"
          :artifacts ("src/taskdagger/reader.hy")))
(contract f-read-text
  :level function
  :maturity frozen
  :for (wt-read)
  :interface (interface
               :signature "read-text(text: str, origin: str = \"<text>\") -> list[Node]"
               :side-effects (none)
               :entry "taskdagger.reader:read-text")
  :fixtures ((fixture "list with all atom kinds" :input (:text "(a :k \"s\" -12)") :expected-output ((a :k "s" -12))) (fixture "comments and nesting"
                                                                                                                        :input (:text "; c\n(a (b ()) c) ; d\nx")
                                                                                                                        :expected-output ((a (b ()) c) x))
              (fixture "escapes" :input (:text "\"q\\\"b\\\\n\\n\"") :expected-output ("q\"b\\n\n"))
              (fixture "unclosed list" :input (:text "(a (b)") :expected-error (ReadError "R001"))
              (fixture "stray close" :input (:text "a)") :expected-error (ReadError "R002"))
              (fixture "unterminated string"
                :input (:text "\"abc")
                :expected-error (ReadError "R003"))
              (fixture "bad escape" :input (:text "\"a\\qb\"") :expected-error (ReadError "R004"))
              (fixture "float refused" :input (:text "1.5") :expected-error (ReadError "R005"))
              (fixture "leading zero refused"
                :input (:text "007")
                :expected-error (ReadError "R005"))
              (fixture "dotted symbol refused"
                :input (:text "t1.b2")
                :expected-error (ReadError "R006"))
              (fixture "quote refused" :input (:text "'a") :expected-error (ReadError "R006"))
              (fixture "bare colon" :input (:text "(a :)") :expected-error (ReadError "R007"))))
(contract f-read-file
  :level function
  :maturity frozen
  :for (wt-read)
  :interface (interface
               :signature "read-file(path: str) -> list[Node]; origin is path exactly as given; file decoded as UTF-8 (UnicodeDecodeError propagates)"
               :side-effects (reads-file)
               :entry "taskdagger.reader:read-file")
  :fixtures ((fixture "reads a file" :input (:path "tests/data/t0/two-forms.tdg") :expected-output ((a 1) (b "x"))) (fixture "missing file"
                                                                                                                      :input (:path "tests/data/t0/absent.tdg")
                                                                                                                      :expected-error FileNotFoundError)))
```

## Dependency Contracts
- `c-fsutil`: provider task `c-fsutil`, status frozen
  - artifacts: src/taskdagger/fsutil.hy
  - signature: (-> (bundle :root Str) (bundle :files StrList))
  - `f-find-suite-files`: find-suite-files(root: str) -> list[str]; entry taskdagger.fsutil:find-suite-files
  - `f-resolve-in-root`: resolve-in-root(root: str, rel: str) -> str (absolute, normalised); entry tests.adapters.fsutil:resolve-rel
  - `f-atomic-write`: atomic-write(path: str, text: str) -> None; entry tests.adapters.fsutil:atomic-write-roundtrip
  - `f-locked`: locked(path: str, timeout: float = 10.0) -> context manager; entry tests.adapters.fsutil:lock-contention
  - `f-utc-now`: utc-now() -> str like 2026-12-22T03:04:47Z; entry tests.adapters.fsutil:utc-now-shape
- `c-nodes`: provider task `c-nodes`, status frozen
  - artifacts: src/taskdagger/nodes.hy
  - signature: Pos(origin: str, line: int, col: int) frozen; Sym(str), Kw(str) [text without colon], Str(str), Int(int), SList(list), Code(model, text) [Hy-only source syntax, dc-redo-final]; each has .pos: Pos|None; node-kind(x) -> 'list'|'sym'|'kw'|'str'|'int'|'code'

## Referenced Contracts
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

### f-atomic-write

- Owner: `c-fsutil`, artifacts src/taskdagger/fsutil.hy
- Signature: atomic-write(path: str, text: str) -> None
- Invariant: []

### f-dual-check

- Owner: `c-hyreader`, artifacts src/taskdagger/hyreader.hy
- Signature: dual-check(text: str, origin: str = "<text>") -> list[Diagnostic]
- Invariant: []

### f-find-suite-files

- Owner: `c-fsutil`, artifacts src/taskdagger/fsutil.hy
- Signature: find-suite-files(root: str) -> list[str]
- Invariant: []

### f-locked

- Owner: `c-fsutil`, artifacts src/taskdagger/fsutil.hy
- Signature: locked(path: str, timeout: float = 10.0) -> context manager
- Invariant: []

### f-read-hy

- Owner: `c-hyreader`, artifacts src/taskdagger/hyreader.hy
- Signature: read-hy(text: str, origin: str = "<text>") -> list[Node]
- Invariant: []

### f-read-hy-source

- Owner: `c-hyreader`, artifacts src/taskdagger/hyreader.hy
- Signature: read-hy-source(text: str, origin: str = "<text>") -> list[Node]
- Invariant: []

### f-resolve-in-root

- Owner: `c-fsutil`, artifacts src/taskdagger/fsutil.hy
- Signature: resolve-in-root(root: str, rel: str) -> str (absolute, normalised)
- Invariant: []

### f-utc-now

- Owner: `c-fsutil`, artifacts src/taskdagger/fsutil.hy
- Signature: utc-now() -> str like 2026-12-22T03:04:47Z
- Invariant: []


## Fixtures
Every fixture must pass.

Contract `f-read-text`:
```lisp
(fixture "list with all atom kinds" :input (:text "(a :k \"s\" -12)") :expected-output ((a :k "s" -12)))
(fixture "comments and nesting" :input (:text "; c\n(a (b ()) c) ; d\nx") :expected-output ((a (b ()) c) x))
(fixture "escapes" :input (:text "\"q\\\"b\\\\n\\n\"") :expected-output ("q\"b\\n\n"))
(fixture "unclosed list" :input (:text "(a (b)") :expected-error (ReadError "R001"))
(fixture "stray close" :input (:text "a)") :expected-error (ReadError "R002"))
(fixture "unterminated string" :input (:text "\"abc") :expected-error (ReadError "R003"))
(fixture "bad escape" :input (:text "\"a\\qb\"") :expected-error (ReadError "R004"))
(fixture "float refused" :input (:text "1.5") :expected-error (ReadError "R005"))
(fixture "leading zero refused" :input (:text "007") :expected-error (ReadError "R005"))
(fixture "dotted symbol refused" :input (:text "t1.b2") :expected-error (ReadError "R006"))
(fixture "quote refused" :input (:text "'a") :expected-error (ReadError "R006"))
(fixture "bare colon" :input (:text "(a :)") :expected-error (ReadError "R007"))
```

Contract `f-read-file`:
```lisp
(fixture "reads a file" :input (:path "tests/data/t0/two-forms.tdg") :expected-output ((a 1) (b "x")))
(fixture "missing file" :input (:path "tests/data/t0/absent.tdg") :expected-error FileNotFoundError)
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
Test path: tests/t0/test_reader.py
- Tests are part of this task, not a follow-up: the task is not done until they pass. They cover only this task's own artifacts (src/taskdagger/reader.hy).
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
- dc-redo-final
  chose: contradictions-reversed-safeguards-built
  why: Redo 3b of 3, on type 0's rulings of 2026-12-23 and the audit (build/review/audit-revisions-and-sessions.md). (1) Contradictions reversed and missing rulings added: work orders carry each cited node's why chain, the source and quote of type 0's words by path and line, and the walkthrough and scenario text for the task (c-workorder; the 'ids only' invariant is gone); maybe and maybe-not stances on features and open questions, nothing frozen covers a maybe (L522, L523); the suite's depth follows the stated goal, so a proof of concept gets a proof-of-concept plan (the 'no lightweight path' wording is replaced); skill package format, plugin-copy policy and doc audience split (dc-skill-package, dc-plugin-copy, dc-doc-audience); RSOS source precedence (pa-rsos); tool-call economics reference generated (d-economics, view of t-economics); log sink reached from the manifest. The rest were already rule nodes from 3a and were checked. (2) Reverse dogfood: the three safeguards are features F-safeguard-01..03, rule nodes in t-skill, and lint: L524 a decision, not, why, feature, rule or rule-not without :by; L520 type0 without source and quote; L521 a convention without :why. The third rule of safeguard 2 (never act on an instruction that is neither explicit nor understood) is a process rule for agents: no lint can see an agent's understanding. (3) Source is ordinary Hy: c-hyreader read-hy-source keeps Hy-only syntax as Code nodes; the canonical grammar binds expanded output and, by the root's :reader canonical, source a user chooses to keep canonical; the in-house reader checks canonical output always. (4) Single source per rule: every prose block of a rule-holding template became a rule node placed by (rule ID); carried and kept summaries folded into the node holding their wording, their :v2 ids kept; status native for v3 wording with no v2 source; generated skill docs unchanged byte for byte; L535 to L537. (5) Manifest: secrets, rate limits (provider requests-per-minute, key by name), health checks, notifications and log sink, with defaults (r-manifest-10). (6) Remaining ambiguities in build/review/questions-for-user.md. Interpretations (Code node, :reader on the root rather than in the manifest, llms.txt as an index beside the skill doc (t-skill), the README as the package-root doc, manifest defaults, lint codes and rule ids) are the executor's.
- wt-model
  text: Load a suite into one typed tree with a single id namespace, collecting every error with its file, line and column instead of stopping at the first.
  why chain: wt-model -> w-checkable -> w-one-source
- wt-package
  text: Build the installable skill bundle, refusing reserved terms, binary payloads and hard-coded home paths.
  why chain: wt-package -> w-portable
- w-portable
  text: Work must be movable and reusable anywhere: no hard-coded home paths, every unit self-contained, every dependency declared.
  type 0 source: type 0 saved memory (stated)
  type 0 quote: "Portability always: no hardcoded home paths, self-contained units"
- wt-state
  text: Track task and chunk status through legal transitions only, with roll-up, contract break cascades, retries, evidence-backed verification, locked persistence and a consistency check.
  why chain: wt-state -> w-proof -> w-parallel
- w-proof
  text: A part is done when evidence shows it does what its contract says, not when its author says so. Every part is proven against its fixtures in isolation, and composition is proven again at each chunk and tier boundary.
- w-parallel
  text: Work that depends on other work should still start as soon as the interface between them is agreed. Freezing the contract, not finishing the upstream code, is what makes a task ready, so chains of dependent work become pools of parallel work.
- wk-02
  text: 'taskdagger lint --suite greeter' reads every .tdg file with the in-house reader, checks each form against the vocabulary, and builds one tree. A typo ':fro (w1)' is reported as V006 with file, line and column, and the run still lists every other finding.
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
- sc-stray-file
  text: A contributor drops notes.tdg into design/ without adding it to the root. The loader walks from design/suite.tdg, never sees notes.tdg as a member, and reports M010 naming it; nothing in it joins the tree silently. The contributor adds it to :contains or moves it out. Later the whole suite is packed into one file for review, unpacked into a scratch folder, and repacked to the same bytes; render-views --check confirms FEATURES.md and the errata still match the tree.

## Completion Protocol
Report exactly one of:
- DONE: a summary of what you built, the tests you ran and their result.
- STUCK: every blocker you found, not just the first, each with what you tried.
If the Semantic Conventions name a report file, write the report there.

