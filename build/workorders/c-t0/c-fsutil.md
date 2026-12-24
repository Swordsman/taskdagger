# Work Order: c-fsutil

Generated: suite 63a295f467619c3b

## Contract Hash
Full: b2bb8cca4ace85377a9245fdbc2b346e961d90fa3dd75f4489c87b36729fec97
Short: b2bb8cca4ace8537
Archive: not consulted; build from scratch.

## Task
- ID: `c-fsutil`
- Kind: build
- Description: The only module that touches the file system layout rules: suite file discovery, root-relative paths, atomic writes, locks, the default clock.
- Artifacts: src/taskdagger/fsutil.hy
- Yours to create or modify: src/taskdagger/fsutil.hy, tests/t0/test_fsutil.py, tests/data/t0/suite-tree, tests/data/t0/absent-dir
- Chunk: `c-t0`

## Acceptance Criteria
Run every command from the project folder, the folder that holds design/.
1. Every fixture passes: `taskdagger --suite design contract-validate ID` reports every fixture ok for each of f-find-suite-files, f-resolve-in-root, f-atomic-write, f-locked, f-utc-now.
2. The tests at tests/t0/test_fsutil.py pass, run with the test command the Semantic Conventions give; they include every fixture above plus tests of your own.
3. You do not edit design/: `taskdagger --suite design expand --check` and `taskdagger --suite design lint` still report no errors.
4. Your code uses only the contracts listed under Dependency Contracts and Referenced Contracts, the standard library and what the Semantic Conventions allow.
5. You create or modify only the paths listed as yours under Task.

## Mode
validated: every fixture of the contracts above must pass before you report done.

## Contract
Frozen. Implement exactly these; they are the whole specification.

```lisp
(contract c-fsutil
  :level module
  :maturity frozen
  :for (wt-model wt-state wt-package)
  :interface (interface
               :description "The only module that touches the file system layout rules: suite file discovery, root-relative paths, atomic writes, locks, the default clock."
               :signature (-> (bundle :root Str) (bundle :files StrList))
               :invariants ("atomic-write gives the temporary file the mode of the file it replaces (0644 when the target is new, umask applied), and fsyncs the parent directory after os.replace." "find-suite-files returns sorted root-relative POSIX paths of every *.tdg under root, skipping any directory whose name starts with '.' or is 'archive' or 'node_modules'."
                             "resolve-in-root raises PathError F001 for an absolute path and F002 for a path that escapes root after normalisation."
                             "atomic-write writes a temporary file in the target directory, flushes and fsyncs it, then os.replace; a reader never sees a partial file."
                             "locked(path, timeout) uses fcntl.flock(LOCK_EX | LOCK_NB) on path + '.lock', polling every 0.05 s, and raises LockTimeout F003 after timeout seconds."
                             "utc-now returns UTC ISO 8601 with seconds precision and a Z suffix.")
               :side-effects (reads-files writes-files))
  :hierarchy (contains f-find-suite-files f-resolve-in-root f-atomic-write f-locked f-utc-now)
  :task (task
          :kind build
          :test-path "tests/t0/test_fsutil.py"
          :artifacts ("src/taskdagger/fsutil.hy")))
(contract f-find-suite-files
  :level function
  :maturity frozen
  :interface (interface
               :signature "find-suite-files(root: str) -> list[str]"
               :side-effects (reads-files)
               :entry "taskdagger.fsutil:find-suite-files")
  :fixtures ((fixture "skips hidden and archive" :input (:root "tests/data/t0/suite-tree") :expected-output ("a.tdg" "sub/b.tdg")) (fixture "missing root"
                                                                                                                                     :input (:root "tests/data/t0/absent-dir")
                                                                                                                                     :expected-error FileNotFoundError)))
(contract f-resolve-in-root
  :level function
  :maturity frozen
  :interface (interface
               :signature "resolve-in-root(root: str, rel: str) -> str (absolute, normalised)"
               :entry "tests.adapters.fsutil:resolve-rel")
  :fixtures ((fixture "inside" :input (:rel "a/../b.tdg") :expected-output "b.tdg" :notes "adapter returns the path relative to root") (fixture "absolute"
                                                                                                                                         :input (:rel "/etc/passwd")
                                                                                                                                         :expected-error (PathError "F001"))
              (fixture "escape" :input (:rel "../x") :expected-error (PathError "F002"))))
(contract f-atomic-write
  :level function
  :maturity frozen
  :interface (interface
               :signature "atomic-write(path: str, text: str) -> None"
               :side-effects (writes-files)
               :entry "tests.adapters.fsutil:atomic-write-roundtrip")
  :fixtures ((fixture "keeps mode" :input (:text "x" :mode 420) :expected-output "x" :notes "adapter creates the target with that mode first and fails unless the mode is unchanged after the write") (fixture "writes and reads back"
                                                                                                                                                                                                        :input (:text "x\ny")
                                                                                                                                                                                                        :expected-output "x\ny")
              (fixture "missing directory"
                :input (:text "x" :subdir "no/such/dir")
                :expected-error FileNotFoundError)))
(contract f-locked
  :level function
  :maturity frozen
  :interface (interface
               :signature "locked(path: str, timeout: float = 10.0) -> context manager"
               :side-effects (writes-files)
               :entry "tests.adapters.fsutil:lock-contention")
  :fixtures ((fixture "uncontended" :input (:hold false) :expected-output "acquired") (fixture "contended times out"
                                                                                        :input (:hold true
                                                                                                 :timeout 1)
                                                                                        :expected-error (LockTimeout "F003")
                                                                                        :notes "the contended case holds the lock from a child process (multiprocessing)")))
(contract f-utc-now
  :level function
  :maturity frozen
  :interface (interface
               :signature "utc-now() -> str like 2026-12-22T03:04:47Z"
               :entry "tests.adapters.fsutil:utc-now-shape")
  :fixtures ((fixture "shape" :input () :expected-output true :notes "adapter returns whether it matches ^\\d{4}-\\d\\d-\\d\\dT\\d\\d:\\d\\d:\\d\\dZ$") (fixture "takes no arguments"
                                                                                                                                                          :input (:x 1)
                                                                                                                                                          :expected-error TypeError)))
```

## Dependency Contracts
- `k-skeleton`: provider task `k-skeleton`, status frozen
  - artifacts: pyproject.toml, src/taskdagger/__init__.py, tests/conftest.py, tests/adapters/__init__.py, tests/adapters/skeleton.hy
  - signature: (no signature)

## Fixtures
Every fixture must pass.

Contract `f-find-suite-files`:
```lisp
(fixture "skips hidden and archive" :input (:root "tests/data/t0/suite-tree") :expected-output ("a.tdg" "sub/b.tdg"))
(fixture "missing root" :input (:root "tests/data/t0/absent-dir") :expected-error FileNotFoundError)
```

Contract `f-resolve-in-root`:
```lisp
(fixture "inside" :input (:rel "a/../b.tdg") :expected-output "b.tdg" :notes "adapter returns the path relative to root")
(fixture "absolute" :input (:rel "/etc/passwd") :expected-error (PathError "F001"))
(fixture "escape" :input (:rel "../x") :expected-error (PathError "F002"))
```

Contract `f-atomic-write`:
```lisp
(fixture "keeps mode" :input (:text "x" :mode 420) :expected-output "x" :notes "adapter creates the target with that mode first and fails unless the mode is unchanged after the write")
(fixture "writes and reads back" :input (:text "x\ny") :expected-output "x\ny")
(fixture "missing directory" :input (:text "x" :subdir "no/such/dir") :expected-error FileNotFoundError)
```

Contract `f-locked`:
```lisp
(fixture "uncontended" :input (:hold false) :expected-output "acquired")
(fixture "contended times out" :input (:hold true :timeout 1) :expected-error (LockTimeout "F003") :notes "the contended case holds the lock from a child process (multiprocessing)")
```

Contract `f-utc-now`:
```lisp
(fixture "shape" :input () :expected-output true :notes "adapter returns whether it matches ^\\d{4}-\\d\\d-\\d\\dT\\d\\d:\\d\\d:\\d\\dZ$")
(fixture "takes no arguments" :input (:x 1) :expected-error TypeError)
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
- `hn-trust-report`: v2 let a task be completed twice without being started and counted it twice (BG-002). A task moves only by a legal transition, and done requires reported evidence.
- `hn-verify-unrun`: v2 chunk-verify set both checks to passed without running anything (BG-010), even with a broken boundary.
- `hn-unlocked`: Several workers saving state at once lost updates in v2.
- `hn-home-paths`: Paths into one machine's home directory break every other machine.

## Composability Requirements
- Composability is structural, not cosmetic: single responsibility, independently testable, dependencies injected, state separate from computation, helpers extractable. The contract is the complexity budget.

## Testing Requirements
Test path: tests/t0/test_fsutil.py
- Tests are part of this task, not a follow-up: the task is not done until they pass. They cover only this task's own artifacts (src/taskdagger/fsutil.hy).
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
- wt-model
  text: Load a suite into one typed tree with a single id namespace, collecting every error with its file, line and column instead of stopping at the first.
  why chain: wt-model -> w-checkable -> w-one-source
- w-checkable
  text: Specs fail quietly when their statements cannot be checked: undefined terms, dangling references, claims with no source, prose that names fields the schema lacks. Every statement in the tree is addressable and every reference is checked by code.
- w-one-source
  text: When the design, the contracts and the build plan live in separate documents they drift apart, and nothing notices. One tree holds all three, so the plan is derived from the design and cannot disagree with it.
  type 0 source: cbtdag session Session handoff setup, 2026-09-08
  type 0 quote: "writing multiple versions of the data is stupid, it should be one conceptual object which can be traversed"
- wt-state
  text: Track task and chunk status through legal transitions only, with roll-up, contract break cascades, retries, evidence-backed verification, locked persistence and a consistency check.
  why chain: wt-state -> w-proof -> w-parallel
- w-proof
  text: A part is done when evidence shows it does what its contract says, not when its author says so. Every part is proven against its fixtures in isolation, and composition is proven again at each chunk and tier boundary.
- w-parallel
  text: Work that depends on other work should still start as soon as the interface between them is agreed. Freezing the contract, not finishing the upstream code, is what makes a task ready, so chains of dependent work become pools of parallel work.
- wt-package
  text: Build the installable skill bundle, refusing reserved terms, binary payloads and hard-coded home paths.
  why chain: wt-package -> w-portable
- w-portable
  text: Work must be movable and reusable anywhere: no hard-coded home paths, every unit self-contained, every dependency declared.
  type 0 source: type 0 saved memory (stated)
  type 0 quote: "Portability always: no hardcoded home paths, self-contained units"
- wt-cli
  text: Expose every capability as a command with --sexp output (one canonical s-expression), one dispatcher, and modules that stay importable.
  why chain: wt-cli -> w-agent-first
- w-agent-first
  text: Almost every file this system reads or writes is read by an agent, not a person. Formats are built for exact parsing and low token cost; human-facing documents are generated from them.
  type 0 source: type 0 saved memory (stated)
  type 0 quote: "Formats agents read/write optimized for token efficiency and AI ergonomics, not humans"
- wt-read
  text: Read .tdg files into position-tagged nodes under one grammar both an in-house reader and Hy's reader accept, and write any node back in canonical form whose SHA-256 is its identity. Reading never decides whether a form may be evaluated: every form is code that Hy can evaluate and macro-expand.
  why chain: wt-read -> w-one-source -> w-agent-first -> w-checkable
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

