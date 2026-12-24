# Work Order: c-cli

Generated: suite 63a295f467619c3b

## Contract Hash
Full: 72da0b64419380ca4ae83c8d6787cbcbed8713237a662d521ef0ae64c49e1ef3
Short: 72da0b64419380ca
Archive: not consulted; build from scratch.

## Task
- ID: `c-cli`
- Kind: build
- Description: The one entry point: parse global options, resolve the suite or legacy DAG, dispatch to a handler, print, exit.
- Artifacts: src/taskdagger/cli.hy, src/taskdagger/__main__.py, scripts/taskdagger-cli.py, src/taskdagger/commands/purposes.hy, tests/adapters/cli.hy, tests/data/t5/make_minis.py
- Yours to create or modify: src/taskdagger/cli.hy, src/taskdagger/__main__.py, scripts/taskdagger-cli.py, src/taskdagger/commands/purposes.hy, tests/adapters/cli.hy, tests/data/t5/make_minis.py, tests/t5/test_cli.py, tests/data/t5/mini, tests/data/t5/absent, tests/data/t5/legacy/bad.json, tests/data/t5/legacy/dag.json, tests/data/t5/legacy/none.json, tests/data/t5/legacy/dag-progress
- Chunk: `c-t5-commands`

## Acceptance Criteria
Run every command from the project folder, the folder that holds design/.
1. Every fixture passes: `taskdagger --suite design contract-validate ID` reports every fixture ok for each of f-main, f-make-ctx, f-archive-paths, f-emit.
2. The tests at tests/t5/test_cli.py pass, run with the test command the Semantic Conventions give; they include every fixture above plus tests of your own.
3. You do not edit design/: `taskdagger --suite design expand --check` and `taskdagger --suite design lint` still report no errors.
4. Your code uses only the contracts listed under Dependency Contracts and Referenced Contracts, the standard library and what the Semantic Conventions allow.
5. You create or modify only the paths listed as yours under Task.

## Mode
validated: every fixture of the contracts above must pass before you report done.

## Contract
Frozen. Implement exactly these; they are the whole specification.

```lisp
(contract c-cli
  :level module
  :maturity frozen
  :for (wt-cli)
  :covers ("F-cli-06" "F-cli-10" "F-cli-11")
  :interface (interface
               :description "The one entry point: parse global options, resolve the suite or legacy DAG, dispatch to a handler, print, exit."
               :signature "main(argv: list[str]|None = None, env: dict|None = None, stdout: TextIO|None = None) -> int; Ctx, Result and Handler come from c-commands-common"
               :invariants ("Text mode: data goes to stdout, diagnostics to stderr (main takes stderr, injected like stdout); each diagnostic shows FILE:LINE from the form's position when it has one. --help ends with the command table (name and one-line purpose from COMMANDS); the one-line purposes live in src/taskdagger/commands/purposes.hy, owned here and generated (dc-fix6-b): purposes-generator writes it at each c-cli :outputs row's path from the three-column command rows (a backquoted command name, its arguments, its purpose) of the tree's rule texts, the tools doc's command tables, first row per name wins, so --help and tools.md cannot drift and a hand edit is L601." "tests/data/t5/make_minis.py, owned here because it runs main and GENERATORS, regenerates every t5 test suite from tests/data/t5/mini with the real CLI and a fixed clock (records under records/, expansion under expanded/, written by the CLI's expand command; unexpanded is mini with expanded/ removed); rerun it after a change to mini or to any record format the CLI writes, never edit a derived suite by hand."
                             "Every text view prints an explicit line for an empty result (for example 'no ready tasks', 'archive miss: ID') rather than nothing."
                             "One dispatcher: a single table COMMANDS maps every command name and alias to exactly one handler; c-commands-* modules each export HANDLERS and the table is their union; a name in two HANDLERS raises at import (CL009 in tests)."
                             "Global options, accepted before or after the command: --suite DIR, --dag FILE, --archive DIR (repeatable), --sexp, -v. Commands run from the project directory (dc-fix6-D S3): without --suite the root is ./design when ./design/suite.tdg exists, else the working directory (./suite.tdg) (find-root); with --dag FILE and no --suite it is the legacy run root DIR/STEM-progress beside the dag file (legacy-root), as v2 kept STEM-progress.json beside it."
                             "Legacy source: --dag FILE beats env TASKDAGGER_FILE; when either is set the model comes from taskdagger.bridge:load-json-forms(path) then taskdagger.loader:load-forms (dc-loader-forms), not from load-suite."
                             "Archive read paths: every --archive, then each entry of env TASKDAGGER_ARCHIVE split on os.pathsep, then ROOT/.taskdagger/contract-archive read through c-manifest records-path (RECORDS/contract-archive, cv-records); duplicates dropped, order kept; writes go to the first."
                             "env defaults to os.environ and stdout to sys.stdout; both are injected so tests never touch the process."
                             "Output (no JSON): with --sexp one canonical s-expression (result :data D :diagnostics (DIAG ...) :exit N), each DIAG a keyword list (:code :message :severity :subject); without it, data rendered by the handler's text view, then each diagnostic through format-text, sorted by sort-diags."
                             "Exit code: the handler's exit, raised to 1 when any diagnostic has severity error (has-errors); 0 otherwise."
                             "Usage errors: an unknown command or an argparse failure; main catches SystemExit, emits CL001 (unknown command) or CL007 (argparse usage, message = the argparse text) with data nil, and exits 2; usage errors are not raised to 1."
                             "Package entry point: console script taskdagger = taskdagger.cli:main; python -m taskdagger runs the same; scripts/taskdagger-cli.py is a compat wrapper that only calls main. main first puts the working directory (the suite's project root) at the front of sys.path when neither it nor '' is there, as python -m does, so the console script imports a project's fixture modules (for example tests.adapters.*) exactly as python -m taskdagger does (dc-reneg-build6); handlers add no path of their own."
                             "Former monolith helpers live as functions in their owning modules; c-cli imports no helper by copy."
                             "Upward needs are registered here (dc-tier-direction): GENERATORS is the tuple (c-stubs generator, c-workorder generator (c-workorder work-orders over the project's manifest, c-manifest load-manifest(model.root), defaults when the root is no folder, so expanded orders follow the project's settings exactly as the work-order command does; and the root's own work-order template, c-derive template-text(model, 't-work-order'); joined to each c-workorder :outputs row's path), c-derive view generator, c-cli purposes generator), passed to c-expand expand-tree, c-lint lint and c-lint-expansion check-expansion; EFFECTS maps fetch, clock, read-file, match-quote and gloss for c-base base-env, each with the shape c-base calls: fetch(url) -> page text (c-cite default-fetch's text), match-quote(text, quote) -> 'ok' or 'mismatch' (c-cite match-quote), read-file(path) -> text, clock() -> UTC time, gloss (c-gloss render-gloss). c-commands-contract lint passes EFFECTS without fetch to c-lint (c-lint-checks), so the tree's checks and file cites run in lint (dc-fix6-A). No module below t5 imports a generator or handler from a higher tier."
                             "Import direction: cli imports the command modules and c-commands-common; command modules import c-commands-common, never cli."
                             "Unusable legacy input is a user error, not an unexpected one (dc-reneg-build6): a handler that raises c-commands-common LegacyInputError gives one diagnostic with its code CS007, its message and subject = the file as given, exit 1. An exception that carries a diagnostic code (.code of one to three capitals and three digits, such as a WashError Y002 or a WriteError W003) is a library refusal, not a defect: one diagnostic with that code, its message and subject its .subject or the command name (dc-fix6-D, r6d-17). Any other exception stays CL006."
                             "Diagnostic codes: CL001 unknown command, CL002 suite root missing, CL003 legacy DAG file missing, CL004 suite and legacy both given explicitly (--suite with --dag), CL005 archive path is not a directory (warning), CL006 handler raised an unexpected exception (message carries the type), CL007 argparse usage error, CL009 duplicate handler name.")
               :side-effects (reads-files writes-stdout))
  :hierarchy (contains f-main f-make-ctx f-archive-paths f-emit)
  :task (task
          :kind build
          :test-path "tests/t5/test_cli.py"
          :artifacts ("src/taskdagger/cli.hy" "src/taskdagger/__main__.py"
                       "scripts/taskdagger-cli.py"
                       "src/taskdagger/commands/purposes.hy"
                       "tests/adapters/cli.hy"
                       "tests/data/t5/make_minis.py")))
(contract f-main
  :level function
  :maturity frozen
  :for (wt-cli)
  :interface (interface
               :signature "main(argv, env, stdout) -> int"
               :side-effects (reads-files writes-stdout)
               :entry "tests.adapters.cli:run-cli"
               :description "adapter calls main with argv, env (default {}), a StringIO stdout; returns (:exit N :out D) where D is the stdout read as one s-expression when --sexp was given, else the stdout text")
  :fixtures ((fixture "help lists commands" :input (:argv ("--help")) :expected-output (:exit 0 :contains ("ready" "freeze-contract" "record-evidence")) :notes "adapter returns :contains as the listed words found in the stdout text") (fixture "ready as sexp"
                                                                                                                                                                                                                                            :input (:argv ("ready" "--sexp"
                                                                                                                                                                                                                                                            "--suite"
                                                                                                                                                                                                                                                            "tests/data/t5/mini"))
                                                                                                                                                                                                                                            :expected-output (:exit 0
                                                                                                                                                                                                                                                               :out (:data ("c-a")
                                                                                                                                                                                                                                                                      :diagnostics ()
                                                                                                                                                                                                                                                                      :exit 0))
                                                                                                                                                                                                                                            :notes "tests/data/t5/mini: suite header; why w1; what t1 :for (w1); phase p0; project c-p :ordering (sequence t0 tz); module t0 :hierarchy (contains c-a c-b c-c i-t0) :ordering (sequence c-a (par c-b c-c) i-t0); module tz (c-d, i-tz) keeps the project in the size band (L415); c-a, c-b, c-c, c-d build tasks with distinct test paths and artifacts, one passing and one error fixture each (L405), c-b c-c c-d :readiness sequential so ready gives (c-a); i-t0, i-tz integration tasks; scenarios, walkthrough, open question, term, prior art, convention, why-not and decision forms so the suite lints clean (L5xx); (records :dir \"records\"); records/evidence/c-a.tdg a passing Evidence record, a run record under the records dir; expansion output under the default expanded/; no state yet (ready reads a fresh state without writing)")
              (fixture "unknown command"
                :input (:argv ("frobnicate" "--sexp" "--suite" "tests/data/t5/mini"))
                :expected-output (:exit 2
                                   :out (:data nil
                                          :diagnostics ((:code "CL001" :message "unknown command frobnicate" :severity "error" :subject "frobnicate"))
                                          :exit 2)))
              (fixture "missing suite"
                :input (:argv ("status" "--sexp" "--suite" "tests/data/t5/absent"))
                :expected-output (:exit 1
                                   :out (:data nil
                                          :diagnostics ((:code "CL002" :message "suite root not found" :severity "error" :subject "tests/data/t5/absent"))
                                          :exit 1)))
              (fixture "unusable legacy dag"
                :input (:argv ("ready" "--sexp" "--dag" "tests/data/t5/legacy/bad.json"))
                :expected-output (:exit 1
                                   :out (:data nil
                                          :diagnostics ((:code "CS007" :message "legacy input unusable: tests/data/t5/legacy/bad.json: Expecting value: line 2 column 1 (char 12)" :severity "error" :subject "tests/data/t5/legacy/bad.json"))
                                          :exit 1))
                :notes "tests/data/t5/legacy/bad.json holds the one line {\"tasks\": [ (invalid JSON)")
              (fixture "argv not a list" :input (:argv "ready") :expected-error TypeError)))
(contract f-make-ctx
  :level function
  :maturity frozen
  :for (wt-cli)
  :interface (interface
               :signature "make-ctx(ns: Namespace, env: dict) -> (Ctx, list[Diagnostic])"
               :side-effects (reads-files)
               :entry "tests.adapters.cli:ctx-of"
               :description "adapter parses argv with the global parser, calls make-ctx, returns (:dag D :diagnostics CODES); with :cwd it runs make-ctx from that directory and adds :root R, the suite root found")
  :fixtures ((fixture "dag beats env" :input (:argv ("--dag" "tests/data/t5/legacy/dag.json") :env (:TASKDAGGER_FILE "other.json")) :expected-output (:dag "tests/data/t5/legacy/dag.json" :diagnostics ())) (fixture "env used when no flag"
                                                                                                                                                                                                               :input (:argv ()
                                                                                                                                                                                                                        :env (:TASKDAGGER_FILE "tests/data/t5/legacy/dag.json"))
                                                                                                                                                                                                               :expected-output (:dag "tests/data/t5/legacy/dag.json"
                                                                                                                                                                                                                                  :diagnostics ()))
              (fixture "missing dag file"
                :input (:argv ("--dag" "tests/data/t5/legacy/none.json") :env ())
                :expected-output (:dag "tests/data/t5/legacy/none.json" :diagnostics ("CL003")))
              (fixture "design root from the project folder"
                :input (:argv () :env () :cwd ".")
                :expected-output (:dag nil :diagnostics () :root "design")
                :notes "the package root holds design/suite.tdg (dc-fix6-D S3)")
              (fixture "suite root in the working directory"
                :input (:argv () :env () :cwd "tests/data/t5/mini")
                :expected-output (:dag nil :diagnostics () :root "."))
              (fixture "legacy run root beside the dag"
                :input (:argv ("--dag" "tests/data/t5/legacy/dag.json") :env () :cwd ".")
                :expected-output (:dag "tests/data/t5/legacy/dag.json"
                                   :diagnostics ()
                                   :root "tests/data/t5/legacy/dag-progress"))
              (fixture "env not a dict" :input (:argv () :env "x") :expected-error TypeError)))
(contract f-archive-paths
  :level function
  :maturity frozen
  :for (wt-cli wt-archive)
  :interface (interface
               :signature "archive-paths(root: str, flags: list[str], env: dict) -> tuple[str]"
               :side-effects (none)
               :entry "taskdagger.cli:archive-paths")
  :fixtures ((fixture "order and dedupe" :input (:root "r" :flags ("a" "b") :env (:TASKDAGGER_ARCHIVE "b:c")) :expected-output ("a" "b" "c" "r/.taskdagger/contract-archive") :notes "os.pathsep is ':' on the test platform") (fixture "default only"
                                                                                                                                                                                                                                 :input (:root "r"
                                                                                                                                                                                                                                          :flags ()
                                                                                                                                                                                                                                          :env ())
                                                                                                                                                                                                                                 :expected-output ("r/.taskdagger/contract-archive"))
              (fixture "flags not a list"
                :input (:root "r" :flags "a" :env ())
                :expected-error TypeError)))
(contract f-emit
  :level function
  :maturity frozen
  :for (wt-cli)
  :interface (interface
               :signature "emit(result: Result, as-sexp: bool, view: Callable|None, stdout, stderr) -> int (final exit code)"
               :side-effects (writes-stdout)
               :entry "tests.adapters.cli:emit-of"
               :description "adapter builds Result(exit, data, diagnostics from (code severity) pairs) and returns (:exit N :text STDOUT :err STDERR)")
  :fixtures ((fixture "error raises exit" :input (:exit 0 :data nil :diags (("L001" "error")) :out false) :expected-output (:exit 1 :text "" :err "-: error L001: m\n") :notes "adapter gives every diagnostic message m and no pos") (fixture "warnings keep zero"
                                                                                                                                                                                                                                        :input (:exit 0
                                                                                                                                                                                                                                                 :data nil
                                                                                                                                                                                                                                                 :diags (("L010" "warning"))
                                                                                                                                                                                                                                                 :out false)
                                                                                                                                                                                                                                        :expected-output (:exit 0
                                                                                                                                                                                                                                                           :text ""
                                                                                                                                                                                                                                                           :err "-: warning L010: m\n"))
              (fixture "result not a Result" :input (:raw 5) :expected-error TypeError)))
```

## Dependency Contracts
- `c-aar`: provider task `c-aar`, status frozen
  - artifacts: src/taskdagger/aar.hy, src/taskdagger/vocab/aar.tdg, tests/adapters/aar.hy
  - signature: (-> (bundle :aars TextList) (bundle :checks CheckList :diagnostics DiagList))
  - `f-validate-aar`: validate-aar(texts: dict[str, str]) -> list[Diagnostic]; entry tests.adapters.aar:validate-pairs
  - `f-scaffold-aar`: scaffold-aar(type: str, id: str, harness: str, now=utc-now) -> str; entry tests.adapters.aar:scaffold-aar-check
  - `f-file-aar`: file-aar(root: str, text: str, now=utc-now) -> str root-relative path; entry tests.adapters.aar:file-aar-tmp
  - `f-compile-findings`: compile-findings(texts: dict[str, str]) -> list[Check]; entry tests.adapters.aar:compile-pairs
  - `f-run-checks`: run-checks(checks: list[Check], root: str) -> list[Diagnostic]; entry tests.adapters.aar:run-checks-sample
- `c-aliases`: provider task `c-aliases`, status frozen
  - artifacts: src/taskdagger/aliases.hy, tests/adapters/aliases.hy
  - signature: (-> (bundle :dag Dict :allow-conflict Bool) (bundle :dag Dict :diagnostics DiagList))
  - `f-normalise`: normalise(dag: dict, allow-conflict: bool = False) -> tuple[dict, list[Diagnostic]]; entry tests.adapters.aliases:normalise-json
  - `f-schema-check`: schema-check(dag: dict, allow-conflict: bool = False) -> SchemaReport(tasks: int, with-contract-ids: tuple[int, int], contract-ready: tuple[int, int], mapped: dict[str, int], conflicts: int, diagnostics: list[Diagnostic]); pairs are (before, after); entry tests.adapters.aliases:schema-check-summary
  - `f-check-contract-json`: check-contract-json(contract: dict) -> list[Diagnostic]; run on a normalised contract; entry tests.adapters.aliases:check-contract-json-text
- `c-bridge`: provider task `c-bridge`, status frozen
  - artifacts: src/taskdagger/bridge.hy, tests/adapters/bridge.hy
  - signature: (-> (bundle :dag Dict) (bundle :forms NodeList :diagnostics DiagList))
  - `f-json-to-tree`: json-to-tree(dag: dict) -> tuple[list[SList], list[Diagnostic]]; entry tests.adapters.bridge:bridge-heads
  - `f-contract-to-form`: contract-to-form(contract: dict) -> tuple[SList, list[Diagnostic]]; entry tests.adapters.bridge:bridge-contract-form
  - `f-tree-to-json`: tree-to-json(model: Model) -> dict; entry tests.adapters.bridge:bridge-roundtrip
  - `f-read-json`: read-json(path: str) -> dict; the UTF-8 JSON object at PATH, unchanged; entry tests.adapters.bridge:read-json-summary
  - `f-load-json-forms`: load-json-forms(path: str, allow-conflict: bool = False) -> tuple[list[SList], list[Diagnostic]]; reads UTF-8 JSON, runs c-aliases normalise (diagnostics kept), then json-to-tree; the loader's entry for *.json (F-bridge-02); entry tests.adapters.bridge:load-json-codes
  - `f-legacy-object`: legacy-object?(node: Node) -> bool; entry tests.adapters.bridge:legacy-object-of
- `c-cite`: provider task `c-cite`, status frozen
  - artifacts: src/taskdagger/cite.hy, tests/adapters/cite.hy
  - signature: (-> (bundle :model Model :fetch Fetcher :cache Path :now Str) (bundle :results CiteResultList :diagnostics DiagList))
  - `f-verify-claims`: verify-claims(model: Model, fetch: Callable = default-fetch, cache: str|None = None, now: str|None = None) -> tuple[list[CiteResult], list[Diagnostic]]; entry tests.adapters.cite:verify-with-fake
  - `f-match-quote`: match-quote(quote: str, text: str) -> bool; entry taskdagger.cite:match-quote
  - `f-build-request`: build-request(url: str) -> urllib.request.Request; raises ValueError unless the scheme is http or https; entry tests.adapters.cite:request-user-agent
  - `f-default-fetch`: default-fetch(url: str, timeout: int = 20, opener: Callable = urllib.request.urlopen) -> tuple[int, str]; sends build-request(url); entry tests.adapters.cite:default-fetch-fake
- `c-commands-suite`: provider task `c-commands-suite`, status frozen
  - artifacts: src/taskdagger/commands/suite.hy, tests/adapters/commands_suite.hy
  - signature: HANDLERS: dict[str, Handler]
  - `f-suite-handlers`: sorted(HANDLERS) of the suite module; entry tests.adapters.commands_suite:handler-names
  - `f-s-render-docs`: s-render-docs(args, ctx) -> Result; entry tests.adapters.commands_suite:run-cli-script
  - `f-s-package`: s-package(args, ctx) -> Result; entry tests.adapters.commands_suite:run-cli-script
  - `f-s-render-views`: s-render-views(args, ctx) -> Result; entry tests.adapters.commands_suite:run-cli-script
  - `f-s-expand`: s-expand(args, ctx) -> Result; entry tests.adapters.commands_suite:run-cli-script
  - `f-s-pack`: s-pack(args, ctx) -> Result; s-unpack(args, ctx) -> Result; entry tests.adapters.commands_suite:run-cli-script
  - `f-s-legacy-input`: schema-check, to-sexpr and migrate (and every --dag command) on unusable legacy input -> Result with CS007; entry tests.adapters.commands_suite:run-cli-codes
- `c-derive`: provider task `c-derive`, status frozen
  - artifacts: src/taskdagger/derive.hy, tests/adapters/derive.hy
  - signature: (-> (bundle :root Str) (bundle :views StrMap :diagnostics DiagList))
  - `f-render-view`: render-view(model: Model, kind: str, checks: list[Diagnostic] = (), template: str|None = None) -> str|dict[str, str]; entry tests.adapters.derive:view-body
  - `f-write-views`: write-views(root: str) -> list[str]; entry tests.adapters.derive:write-views-tmp
  - `f-check-views`: check-views(root: str) -> list[Diagnostic]; entry tests.adapters.derive:check-views-tmp
  - `f-rendered`: rendered(root: str) -> tuple[dict[str, str], list[str]]; entry tests.adapters.derive:rendered-units
- `c-doclint`: provider task `c-doclint`, status frozen
  - artifacts: src/taskdagger/doclint.hy
  - signature: doc-lint(path: str, headings: list[str], budget: int|None, skill-root: str = 'skill', terms: dict|None = None) -> list[Diagnostic]
  - `f-doc-lint`: doc-lint(path, headings, budget, skill-root='skill', terms=None) -> list[Diagnostic]; entry taskdagger.doclint:doc-lint
- `c-gloss`: provider task `c-gloss`, status frozen
  - artifacts: src/taskdagger/gloss.hy, tests/adapters/gloss.hy
  - signature: (-> (bundle :gloss Node :subject Str) (bundle :sentence Str :diagnostics DiagList))
  - `f-render-gloss`: render-gloss(gloss: Node, subject: str, terms: dict[str,str]|None = None) -> str; entry tests.adapters.gloss:gloss-of-text
  - `f-check-table`: check-table(vocab: Vocab, table: dict[str, Callable]|None = None) -> list[Diagnostic]; None checks the shipped dispatch table; entry tests.adapters.gloss:check-gloss-table
  - `f-ste-check`: ste-check(sentences: list[str], meanings: dict[str, list[str]]|None = None) -> list[Diagnostic]; entry taskdagger.gloss:ste-check
- `c-migrate`: provider task `c-migrate`, status frozen
  - artifacts: src/taskdagger/migrate.hy, tests/adapters/migrate.hy
  - signature: (-> (bundle :tdag Dict) (bundle :forms NodeList :report Dict :diagnostics DiagList))
  - `f-migrate-to-json`: migrate-to-json(tdag: dict) -> tuple[dict|None, dict|None, list[Diagnostic]]  (taskdagger dag, report, diagnostics); entry tests.adapters.migrate:migrate-report
  - `f-migrate-tdag`: migrate-tdag(tdag: dict) -> tuple[list[SList], dict|None, list[Diagnostic]] = json-to-tree of migrate-to-json's dag; diagnostics of both concatenated; entry tests.adapters.migrate:migrate-heads
- `c-multiedit`: provider task `c-multiedit`, status frozen
  - artifacts: src/taskdagger/multiedit.py, tests/t5/test_multiedit.py, tests/t5/test_multiedit_v2.py, tests/adapters/multiedit.hy
  - signature: MultiEdit(granularity: int = 10, session: str|None = None); read(*paths) -> str; edit(idx, subidx, start, text, end=None, if-contains=None) -> None; apply(dry-run: bool = False) -> ApplyReport; Op(kind: 'edit'|'mv'|'cp'|'rm'|'mkdir', ...) NamedTuple; transact(ops: list[Op], dry-run=False) -> ApplyReport; ApplyReport(changed: dict[path,int], diff: str) NamedTuple; NearMiss(path, block, marker, best: str, ratio: int) NamedTuple; CLI main(argv) -> int
  - `f-me-edit`: MultiEdit.edit + apply; entry tests.adapters.multiedit:me-edit
  - `f-me-dry-run`: apply(dry-run=True) -> ApplyReport; entry tests.adapters.multiedit:me-dry-run
  - `f-me-work-order`: main(['edit', '--work-order', F, ...]); entry tests.adapters.multiedit:me-work-order
  - `f-me-transact`: transact(ops) -> ApplyReport; entry tests.adapters.multiedit:me-transact
  - `f-me-session`: read --session S --check; stale; entry tests.adapters.multiedit:me-session
  - `f-me-pipe`: CLI under a closed stdout pipe; entry tests.adapters.multiedit:me-pipe
  - `f-me-legacy-tests`: the 73 carried-over cbtdag tests; entry tests.adapters.multiedit:pytest-file
- `c-package`: provider task `c-package`, status frozen
  - artifacts: src/taskdagger/package.hy, tests/adapters/package.hy
  - signature: build-bundle(skill-dir: str, out-path: str|None, reserved-terms: dict[str,str] = {"chl": "CHL companion"}, check: bool = False) -> (list[Diagnostic], Bundle|None); Bundle(path: str, files: tuple[str], manifest: dict)
  - `f-build-bundle`: build-bundle(skill-dir, out-path, reserved-terms, check) -> (diags, Bundle|None); entry tests.adapters.package:bundle-of
  - `f-scan-reserved`: scan-reserved(name: str, text: str|None, terms: dict) -> list[Diagnostic]; entry taskdagger.package:scan-reserved
  - `f-scan-base64`: scan-base64(name: str, data: bytes) -> list[Diagnostic]; binary data returns []; entry tests.adapters.package:scan-base64-of
  - `f-scan-home-paths`: scan-home-paths(name: str, text: str) -> list[Diagnostic]; entry taskdagger.package:scan-home-paths
  - `f-list-tools`: list-tools(files: list[str]) -> list[str] (sorted); entry taskdagger.package:list-tools
  - `f-reflect-plugin`: reflect-plugin(bundle: Bundle, plugin-dir: str, check: bool = False) -> list[Diagnostic]; entry tests.adapters.package:reflect-of
- `c-render`: provider task `c-render`, status frozen
  - artifacts: src/taskdagger/render.hy, tests/adapters/render.hy
  - signature: (-> (bundle :model Model :audience Sym) (bundle :docs StrMap :diagnostics DiagList))
  - `f-render-docs`: render-docs(model: Model, audience: str = "human") -> dict[str, str]; entry tests.adapters.render:render-docs-of-text
  - `f-write-docs`: write-docs(root: str, out-dir: str, audience: str = "human") -> list[str]; loads the suite at root, renders, writes; entry tests.adapters.render:write-docs-tmp
  - `f-check-docs`: check-docs(root: str, out-dir: str, audience: str = "human") -> list[Diagnostic]; entry tests.adapters.render:check-docs-tmp
  - `f-pack-suite`: pack-suite(root: str, author: str = 'taskdagger', now: str|None = None) -> str; None means utc-now(); entry tests.adapters.render:pack-part-paths
- `c-scaffold`: provider task `c-scaffold`, status frozen
  - artifacts: src/taskdagger/scaffold.hy, tests/adapters/scaffold.hy
  - signature: (-> (bundle :brief Str :root Str) (bundle :files StrList))
  - `f-scaffold-suite`: scaffold-suite(brief: str|dict, root: str) -> list[str] root-relative paths; entry tests.adapters.scaffold:scaffold-tmp
- `c-schema-export`: provider task `c-schema-export`, status frozen
  - artifacts: src/taskdagger/schema_export.hy, tests/adapters/schema_export.hy
  - signature: (-> (bundle :vocab Vocab) (bundle :schema Node))
  - `f-export-schema`: export-schema(vocab: Vocab) -> Node; entry tests.adapters.schema_export:schema-of-vocab
  - `f-validate-form`: validate-form(schema: Node, node: Node) -> list[str]; entry tests.adapters.schema_export:validate-mini
- `c-stubs`: provider task `c-stubs`, status frozen
  - artifacts: src/taskdagger/stubs.hy, tests/adapters/stubs.hy
  - signature: (-> (bundle :model Model :contract Str :language Str) (bundle :text Str))
  - `f-generate-stub`: generate-stub(model: Model, contract-id: str, language: str = 'python') -> str; entry tests.adapters.stubs:stub-behaviour
  - `f-write-stub`: write-stub(root: str, model: Model, contract-id: str, language: str = 'python', manifest: Manifest|None = None) -> str|None root-relative path, None when the policy skipped it; entry tests.adapters.stubs:write-stub-tmp
- `c-views`: provider task `c-views`, status frozen
  - artifacts: src/taskdagger/views.hy, tests/adapters/views.hy
  - signature: (-> (bundle :source ModelOrPlan :view Sym) (bundle :text Str))
  - `f-graph-of`: graph-of(source: Model|Plan, view: str) -> Graph; entry tests.adapters.views:graph-of-text
  - `f-mermaid`: mermaid(source: Model|Plan, view: str) -> str; entry tests.adapters.views:view-of-text
  - `f-dot`: dot(source: Model|Plan, view: str) -> str; entry tests.adapters.views:view-of-text
  - `f-ascii`: ascii(source: Model|Plan, view: str) -> str; entry tests.adapters.views:view-of-text
- `c-wash`: provider task `c-wash`, status frozen
  - artifacts: src/taskdagger/wash.hy, tests/adapters/wash.hy
  - signature: Slot(kind: 'prompt'|'program'|'skill'|'preset'|'none', target: str|None, stop: str|None, options: dict) frozen; WashRecord(id, washer, phase, about, kind: 'session-sweep'|'artifact-review', slot: Slot, tokens: int, passes: tuple[Pass], items: tuple[Item], closed: bool, escalate: bool) frozen; Pass(n, tokens, new-items); Item(n, tag: str, text)
  - `f-resolve-slot`: resolve-slot(manifest: dict|None = None, root: str = '.') -> Slot; entry tests.adapters.wash:slot-summary
  - `f-wash-start`: start(phase: str, about: str, washer: str, slot: Slot, kind='session-sweep', existing: tuple[str] = ()) -> WashRecord; entry tests.adapters.wash:wash-start-summary
  - `f-wash-allowed`: allowed(phase: str, boundary: str, manifest: dict|None = None, task-override: bool|None = None) -> bool; entry tests.adapters.wash:allowed-with-slot
  - `f-run-pass`: run-pass(record: WashRecord, call-model: Callable, options: dict|None = None) -> WashRecord; entry tests.adapters.wash:run-fake
  - `f-save-record`: save-record(root: str, record: WashRecord, manifest: Manifest|None = None, env: dict|None = None) -> str root-relative path; entry tests.adapters.wash:wash-save
  - `f-load-record`: load-record(root: str, id: str, manifest: Manifest|None = None, env: dict|None = None) -> WashRecord; entry tests.adapters.wash:wash-roundtrip
  - `f-worker-counts`: worker-counts(root: str) -> list[tuple[str, int, int, bool]]; entry taskdagger.wash:worker-counts
- `c-wash-presets`: provider task `c-wash-presets`, status frozen
  - artifacts: src/taskdagger/wash_presets/__init__.hy, src/taskdagger/wash_presets/v2_wash.hy, tests/adapters/wash_presets.hy
  - signature: (no signature)
  - `f-load-preset`: load-preset(name: str) -> Preset; entry tests.adapters.wash_presets:preset-summary
  - `f-v2-stop`: v2-closed(passes: tuple[Pass]) -> bool; entry tests.adapters.wash_presets:v2-closed-of
  - `f-v2-parse-items`: parse-items(text: str) -> tuple[list[tuple[str, str]], bool] (items as (tag, text), escalate); entry taskdagger.wash_presets.v2_wash:parse-items
  - `f-check-preset`: check-preset(preset: Preset) -> list[Diagnostic]; entry tests.adapters.wash_presets:check-of
- `c-workorder`: provider task `c-workorder`, status frozen
  - artifacts: src/taskdagger/workorder.hy, tests/adapters/workorder.hy
  - signature: (-> (bundle :model Model :plan Plan :task Str :manifest Manifest) (bundle :text Str))
  - `f-generate-work-order`: generate-work-order(model: Model, plan: Plan, task-id: str, manifest: Manifest, archive: str|None = None, now=utc-now, read-files: bool = True, template: str|None = None) -> str; entry tests.adapters.workorder:work-order-headings
  - `f-split-adversarial`: split-adversarial(text: str) -> tuple[str, str] (implementation brief, test-authoring brief); entry tests.adapters.workorder:split-headings
  - `f-self-contained-check`: self-contained-check(text: str, known-ids: frozenset[str] = frozenset(), own-outputs: frozenset[str] = frozenset(), contract-ids: frozenset[str]|None = None) -> list[Diagnostic]; entry taskdagger.workorder:self-contained-check
  - `f-gate-questions`: gate-questions(model: Model, contract-id: str) -> list[Diagnostic] for S7, S8, S9; entry tests.adapters.workorder:gate-question-codes
  - `f-write-work-order`: write-work-order(root: str, task-id: str, text: str) -> str root-relative path; entry tests.adapters.workorder:write-work-order-tmp
  - `f-work-orders`: work-orders(model: Model, plan: Plan, manifest: Manifest) -> dict[str, str]; entry tests.adapters.workorder:work-order-paths
- `i-t4-docs`: provider task `i-t4-docs`, status frozen
  - artifacts: tests/t4/test_integration_docs.py, tests/adapters/t4_docs.hy
  - signature: (no signature)
- `i-t4-legacy`: provider task `i-t4-legacy`, status frozen
  - artifacts: tests/t4/test_legacy_integration.py, tests/adapters/t4_legacy.hy
  - signature: (no signature)
- `i-t4-work`: provider task `i-t4-work`, status frozen
  - artifacts: tests/t4/test_work_integration.py, tests/adapters/t4_work.hy
  - signature: (no signature)

## Referenced Contracts
### c-archive

- Owner: `c-archive`, artifacts src/taskdagger/archive.hy, tests/adapters/archive.hy
- Signature: (-> (bundle :archive Str :contract Form) (bundle :lookup Lookup))
- Invariant: Entry dir ARCHIVE/{short-hash}/ (short-hash = 16 hex of hash-v2; ARCHIVE defaults to RECORDS/contract-archive) holds contract.tdg (write-canonical of the contract form: its identity, stored once), entry.tdg (one (archive-entry ID :hash :hash-recipe-version :signature-hash :conventions :saved-at :executor-authored) form), work_order.md, implementation_ref (one line) and evidence.tdg (one canonical to-data Evidence form per line). No archive file is JSON.
- Invariant: The archive root holds index.tdg: one (index-entry SHORT-HASH :id :hash :signature-hash) per line, sorted by short hash. It is derived only from entry dirs, so reindex rebuilds it exactly; current-index reindexes whenever the index key set differs from the entry dirs in either direction, and lookup never trusts a stale index over entries.
- Invariant: write-entry writes into a temporary sibling dir and renames it into place, so an entry dir is complete or absent.
- Invariant: save requires at least one Evidence item with ok true for the contract and none false, unless force (A001); passing? counts only evidence items whose contract (or task) equals the contract id, and items naming neither are ignored. It refuses an executor-authored contract even with force (A002); saving an existing hash overwrites nothing and returns the same short hash.
- Invariant: lookup verdicts, first match wins: hit (hash-v2 equal, conventions equal); hit_convention_mismatch (hash equal, conventions differ; treat as warm start); partial_warm_start:n/m (module contract, n>0 of its m children hit); warm_start_candidate (signature-hash equal); miss. Conventions are compared as sorted lists of convention ids with their rules.
- Invariant: archive-info returns the fields of entry.tdg as a dict.
- Invariant: archive-fulfill snapshots the requesting contract and its expanded fixtures before any archived candidate or worker executes. A sound exact entry with passing evidence for the requesting contract and a nonempty implementation_ref is reused directly. Otherwise each archived candidate is executed against the snapshot through the external fixture path; a fully passing result is fulfilled without calling the worker and records a separate contract/hash/fulfillment adoption. Only when no archived candidate passes is the worker called once. A candidate is archived only with nonempty, entirely passing evidence for the requesting contract; failed candidates produce failed Fulfillment values and no adoption.
- Invariant: The optional archive root file adoptions.tdg holds one canonical (adoption ID :hash :fulfillment :candidate :evidence :saved-at) record per contract/hash/fulfillment key. It preserves many-to-many reuse without rewriting a content-addressed entry's original contract id. record-adoption is idempotent; archive-adoptions returns all records or only one contract id. Exact reuse through an adoption requires the current replay hash, a sound source entry, passing requesting-contract evidence, and a candidate.
- Invariant: replay-report never marks a task done: every row carries verify-chunk true, because replay never bypasses chunk verification or integration.
- Invariant: Error codes: ArchiveError A001 no passing evidence, A002 executor-authored entry. verify-hashes diagnostics: A010 recomputed hash differs from the :hash in entry.tdg (subject contract id), A011 entry file missing (subject contract id or dir name).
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

### c-commands-common

- Owner: `c-commands-common`, artifacts src/taskdagger/commands/common.hy, src/taskdagger/commands/__init__.hy, tests/adapters/commands_common.hy
- Signature: Ctx(root: str, dag: str|None, archives: tuple[str], as-sexp: bool, env: dict) frozen; Result(exit: int, data: any, diagnostics: tuple[Diagnostic]) frozen; Handler = (args: Namespace, ctx: Ctx) -> Result; LegacyInputError(path, reason); diag, ok, fail, read-legacy, load-model, load-world, fresh-state, save-world-state, write-in-root, arg-path(rel) -> str, write-arg(ctx, rel, text) -> str, now-of(env) -> str, check-env(env) -> dict
- Invariant: load-model(ctx) -> (Model, diagnostics): in suite mode c-expand load-expanded on the suite root, the expanded model, so every handler sees contracts written as project macro calls (dc-reneg-build6); in legacy mode it normalises with c-aliases allow-conflict true, so U001 is a warning for reads; handlers return their data whenever the model loaded, whatever warnings came with it.
- Invariant: load-world(ctx) -> (model, plan, state, diags) loads the model, derives the plan, reads the contract view (maturity as the expansion stamps it from the freeze record, hash from the record) and, when state exists, applies a c-state sync event in memory; mutating handlers save that synced state, read-only handlers never write.
- Invariant: contract-view(model, ledger) -> dict id -> {maturity hash current} and freeze-drift(model, ledger) -> diagnostics are shared by verify-hashes, verify-state and load-world. freeze-drift: CC008 error per contract whose record entry is not :broken and whose expanded contract changed since its freeze: by c-expand content-digest against :content (S2), or, for an entry written before S2 with no :content, by hash-v2 against :hash; CC009 warning per contract the tree states frozen with no record entry, which only a legacy DAG can do (a suite's maturity comes from the record, dc-fix6-A).
- Invariant: Maturity is never written to source (dc-fix6-A, S1): no handler edits a .tdg to record a gate outcome; freeze, break and promote write the freeze record (c-store record-freeze, record-break), and every reader sees the maturity c-expand stamps from it.
- Invariant: One module, src/taskdagger/commands/common.hy, with src/taskdagger/commands/__init__.hy making commands a regular package.
- Invariant: It imports lower tiers only, never cli or a command module; every command module and cli import it at load, with no lazy import to dodge a cycle.
- Invariant: now-of: env TASKDAGGER_NOW when set, else the current UTC time.
- Invariant: check-env: a dict is returned as is; an empty list or tuple is the empty map (fixture data reads :env () as an empty list); any other value raises TypeError.
- Invariant: write-in-root writes a tree-internal path (a default under the root, such as an AAR draft) with atomic-write under the suite root only (resolve-in-root); an escape is CS002.
- Invariant: Path arguments resolve against the working directory, the project directory the commands run from, never against the suite root (dc-fix6-D S3): arg-path(rel) is rel made absolute from the working directory; write-arg writes an output path argument with atomic-write and raises PathError F002 (handlers report CS002) when it escapes the working directory. Only tree-internal paths (defaults, paths the tree itself names) are root-relative.
- Invariant: In legacy mode the run root is the c-cli legacy run root beside the dag file: load-world reads no ledger and uses the default manifest while that directory does not exist, and save-world-state creates it before the first save, so a legacy run never touches a suite's run state.
- Invariant: read-legacy(reader, path, name=None) -> READER(PATH); c-bridge LEGACY-ERRORS (invalid JSON, a top level that is not an object, any other BridgeError) are raised as LegacyInputError(name or path, reason), a ValueError with code CS007 and message 'legacy input unusable: FILE: REASON' (dc-reneg-build6). load-model reads the --dag file through it, and so do schema-check, to-sexpr and migrate; c-cli reports it.
  - `f-check-env`: check-env(env) -> dict; entry tests.adapters.commands_common:env-keys
  - `f-now-of`: now-of(env) -> str; entry taskdagger.commands.common:now-of
  - `f-load-model`: load-model(ctx: Ctx) -> tuple[Model, list[Diagnostic]]; entry tests.adapters.commands_common:model-contracts

### c-commands-contract

- Owner: `c-commands-contract`, artifacts src/taskdagger/commands/contract.hy, tests/adapters/commands_contract.hy
- Signature: HANDLERS: dict[str, Handler]
- Invariant: The freeze record is the one source of contract maturity (dc-fix6-A, S1); every contract freezes the same way, a base form or a project macro call alike, because the gate runs on the expanded contract. freeze-contract ID: when ID is broken (break-contract, or an edit after its freeze, S2) c-maturity transition broken -> provisional first, the v2 renegotiation step; then freeze-check on the expanded contract; on pass c-maturity transition to frozen and a record entry with the replay key and the content digest (c-store record-freeze); then, when state exists, a freeze-contract event; it never creates state. break-contract ID REASON: c-maturity transition to broken, then c-store record-break, then a break-contract event when state exists. promote-contract to frozen writes a record entry the same way.
- Invariant: verify-hashes also runs freeze-drift over the tree and record (CC008, CC009) besides the archive checks.
- Invariant: lint text mode prints diagnostics and one summary line (N errors, N warnings); the stats block only with -v or --sexp, and -v lists the counted items.
- Invariant: lint reports the tree's load diagnostics (c-commands-common load-model: V, M, R and X codes) first, the same every other command refuses on, then the rule sets'; with no tree to lint (M003) the rule sets do not run, since they would only report what the missing tree lacks (dc-fix6-D, r6d-7).
- Invariant: New codes: CC006 maturity write refused in legacy mode (a dag.json carries its own maturity and has no freeze record), CC008 frozen contract edited after freeze (renegotiate: break-contract, then freeze-contract), CC009 frozen contract without a freeze record (warning, legacy DAG only).
- Invariant: Command -> handler (owning call): lint [--only CHECK] -> k-lint (c-lint lint with the suite root, GENERATORS and EFFECTS without fetch, so check predicates and file cites run offline; prints the integrity report counts); contract-validate ID -> k-contract-validate (c-lint-contract on one contract plus c-fixtures run-contract); freeze-check ID [--explain] -> k-freeze-check (c-freeze freeze-check, explain); freeze-contract ID -> k-freeze (freeze-check then c-maturity promote to frozen, recorded through c-state and c-store); break-contract ID REASON -> k-break (c-maturity, cascade blocking via c-state); promote-contract ID RATIONALE -> k-promote (observed -> provisional|frozen, rationale required).
- Invariant: contract-hash [ID] -> k-contract-hash (c-hashing hash-v2, short-hash for display); verify-hashes -> k-verify-hashes; archive-save ID [--impl-ref P] [--work-order P] -> k-archive-save; archive-lookup ID -> k-archive-lookup; archive-list -> k-archive-list; archive-info HASH -> k-archive-info; archive-reindex -> k-archive-reindex; replay-report -> k-replay-report (all c-archive over ctx.archives); stub ID|--all -> k-stub (c-stubs).
- Invariant: Mutating handlers write state only through c-store save-state (locked, revision compare-and-swap); a lost race is CC004.
- Invariant: Diagnostic codes: CC001 unknown contract, CC002 empty reason or rationale, CC003 freeze refused (the freeze-check diagnostics follow it), CC004 state changed underneath (revision mismatch), CC005 archive hash not found.
  - `f-contract-handlers`: sorted(HANDLERS) of the contract module; entry tests.adapters.commands_contract:handler-names
  - `f-k-lint`: k-lint(args, ctx) -> Result(data: LintReport counts, diagnostics); entry tests.adapters.commands_contract:run-cli-codes
  - `f-k-freeze`: k-freeze(args, ctx) -> Result; entry tests.adapters.commands_contract:run-cli-script
  - `f-k-break`: k-break(args, ctx) -> Result; entry tests.adapters.commands_contract:run-cli-codes-in-copy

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

### c-fixtures

- Owner: `c-fixtures`, artifacts src/taskdagger/fixtures.hy
- Signature: (-> (bundle :model Model :contract Str) (bundle :evidence EvidenceList))
- Invariant: norm treats a list as a plist only when it has even length, every even position is a keyword and at least one value position is not a keyword; a list of keywords only is positional and its order matters.
- Invariant: from-data and norm raise ValueError on a duplicate plist key.
- Invariant: Evidence(contract: str, label: str, ok: bool, detail: str, actual: str|None, at: str) frozen; actual is the canonical form of to-data(result) or the exception as (ClassName "code").
- Invariant: from-data turns fixture input into Python values: () becomes [] (at the top level of :input it means no keyword arguments); a non-empty list made only of keyword-value pairs becomes a dict whose keys are the keyword names verbatim (no underscore/hyphen rewriting); true/false become bools, nil becomes None, other lists become lists, other atoms stay nodes.
- Invariant: to-data turns results into nodes: None->nil, bool->true/false, int->Int, str->Str (Sym/Kw kept), list/tuple->SList, dict->plist, Diagnostic->(Diagnostic :code Str :severity Sym :subject Str) with :subject omitted when None, other dataclasses->(TypeName :field value ...) in field order, Evidence and other records the same way.
- Invariant: Dict keys become keywords verbatim (str(key), no underscore/hyphen rewriting), so data keys round-trip unchanged through from-data and to-data; dataclass field names become keywords via hy.unmangle (they are Hy identifiers); dict keys are sorted.
- Invariant: Only the top-level :input keywords are call arguments: each reaches the entry as a keyword argument named by hy.mangle of the keyword, which is how a Hy defn parameter of that name is spelled, so adapters need no unmangle step; nested dict keys are never mangled.
- Invariant: An adapter passes error inputs straight to the function under test; it never raises itself.
- Invariant: An output fixture passes when write-canonical(norm(to-data(result))) equals write-canonical(norm(expected-output)), where norm, at every depth, rewrites each list made only of keyword-value pairs (a keyword plist) with its pairs sorted by key: keyword plists compare as maps and key order is ignored. Other lists keep their order.
- Invariant: When expected-output is a list made only of (Diagnostic ...) forms, actual and expected are compared as multisets: both lists sorted by canonical text, then compared (dc-diag-multiset).
- Invariant: An error fixture passes when the raised exception's class name equals the expected symbol and, when a code string is given, its .code attribute equals it; a fixture that expects an error and returns normally fails.
- Invariant: The :entry 'pkg.mod:name' is imported after importing hy, and name is hy-mangled; a missing module or attribute is a failed evidence item, never an exception.
- Invariant: A fixture with both or neither of :expected-output and :expected-error is a failed evidence item with detail 'malformed fixture'.
- Invariant: fixture-file paths are resolved with resolve-in-root against the suite root and their forms are run as if inline.
- Invariant: The clock is injected (now parameter, default utc-now) so evidence is reproducible in tests.
  - `f-to-data`: to-data(x) -> Node; entry tests.adapters.fixtures:to-data-canonical
  - `f-from-data`: from-data(node: Node) -> Python value; entry tests.adapters.fixtures:from-data-repr
  - `f-run-fixture`: run-fixture(model: Model, contract: Form, fixture: Node, resolve=import-entry, now=utc-now) -> Evidence; entry tests.adapters.fixtures:run-sample-fixture
  - `f-run-contract`: run-contract(model: Model, contract-id: str, ...) -> list[Evidence], one per fixture in order; contracts without an :entry give one failed item 'no entry'; entry tests.adapters.fixtures:run-contract-oks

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

### c-lint

- Owner: `c-lint`, artifacts src/taskdagger/lint.hy
- Signature: lint(model: Model, rules: tuple[str, ...]|None = None, reserved: tuple[str, ...] = ('chl',), load-diagnostics: list[Diagnostic] = (), root: str|None = None, generators: tuple = (), effects: dict|None = None) -> tuple[LintReport, list[Diagnostic]]
- Invariant: lint runs the rule sets, then calls integrity(diagnostics, model, load-diagnostics) for the report.
- Invariant: RULE-SETS is a dispatch table, in this order: refs -> lint-refs.check, layers -> lint-layers.check, terms -> lint-terms.check (given reserved), contract -> lint-contract.check, coverage -> lint-coverage.check, provenance -> lint-provenance.check, rules -> lint-rules.check, checks -> lint-checks.check (given effects; with none only check predicates run), comments -> lint-comments.check, expansion -> lint-expansion.check (given root and generators). comments and expansion read files, so both are skipped when root is None. rules None runs all. A code belongs to the rule set of its longest known prefix: L1 refs, L2 layers, L3 terms, L4 contract, L5 coverage, L52 provenance, L53 rules, L54 checks, L55 comments, L6 expansion.
- Invariant: An unknown rule-set name raises LintError with code L001 before any check runs.
- Invariant: Diagnostics are returned sorted with sort-diags; checks are pure, so the same model gives the same output.
- Invariant: LintReport(unsafe-refs: int, orphans: int, cycles: int, grammar-violations: int, forward-refs: int, categories: dict cat->count of declared terms, tags: dict tag->count of declared terms, by-rule: dict rule-set->count of its diagnostics) frozen; dict fields hold only non-zero counts.
- Invariant: unsafe-refs counts L101, orphans L104, cycles L408, forward-refs L103, grammar-violations counts load-diagnostics whose code starts with R, V or M; counts come from the rule sets that ran.
- Invariant: A clean suite has unsafe-refs, orphans, cycles and grammar-violations all 0.
  - `f-lint`: lint(model, rules=None, reserved=('chl',), load-diagnostics=(), root=None, generators=(), effects=None) -> tuple[LintReport, list[Diagnostic]]; entry tests.adapters.lint:lint-codes
  - `f-integrity`: integrity(diagnostics: list[Diagnostic], model: Model, load-diagnostics: list[Diagnostic]) -> LintReport; entry tests.adapters.lint:lint-report

### c-lint-checks

- Owner: `c-lint-checks`, artifacts src/taskdagger/lint_checks.hy, tests/adapters/lint_checks.hy
- Signature: check(model: Model, effects: dict|None = None) -> list[Diagnostic]; interface-checks(contract: Form) -> list[Node] (public, reused by c-freeze)
- Invariant: interface-checks gives the (check ...) nodes of a contract's (interface ... :checks (...)) in order, [] when there are none; a check may only appear nested (c-loader M005) and :checks is an interface field.
- Invariant: Every check of every contract runs through c-base run-check with base-env; checks need no effect, so they always run. L540 error: a predicate that raises (c-base X020; subject 'check NAME'). L541 error: a predicate that does not hold (subject 'check NAME').
- Invariant: Citations run only through EFFECTS (c-base eval-cite with base-env given read-file, match-quote and fetch from EFFECTS; read-file resolves a relative :file against the model root): a (cite :file ...) needs read-file and match-quote, a (cite :url ...) needs fetch and match-quote; a cite the effects cannot reach is left to cite-verify. L542 error: the quote is not at its source, or the cite is malformed (subject the claim id). L543 warning: the source cannot be read (subject the claim id).
- Invariant: With no EFFECTS only checks run, so lint stays pure; c-commands-contract passes the CLI's EFFECTS without fetch, so lint stays offline and repeatable and url cites stay with cite-verify.
- Invariant: c-lint RULE-SETS gains checks -> lint-checks.check (given effects), after rules; code prefix L54.
- Invariant: Raises TypeError when its model argument is not a Model.
  - `f-checks-check`: check(model: Model) -> list[Diagnostic]; entry tests.adapters.lint_checks:check-codes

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

### c-lint-expansion

- Owner: `c-lint-expansion`, artifacts src/taskdagger/lint_expansion.hy, tests/adapters/lint_expansion.hy, src/taskdagger/lint_comments.hy, tests/t2/test_lint_comments.py
- Signature: (-> (bundle :root Str :generators Tuple) (bundle :diagnostics DiagList))
- Invariant: check-expansion(root, generators=()) loads the suite from the root, runs c-expand collect-macros and expand-tree with the generators it is given (the caller passes them; t2 imports no generator), and compares every output path the expansion produces with the file at that path, and every file under EXP and under each directory an :outputs row names with the outputs. Subjects are root-relative paths.
- Invariant: Rows need their generators: with no generators given, the run produces only the core expansion, so it scans EXP alone and no row directory (a row's files cannot be reproduced, and calling them strays would be false; t2's own lint of design/ runs this way). With generators given, every row directory is scanned; the caller passes every generator the root's rows name (the command line passes all three).
- Invariant: expected-outputs(root, generators=()) -> (model, exp, outputs, dirs) is what check-expansion compares (dc-reneg-build6): ROOT's source model, EXP, the outputs (root-relative path -> text) of a fresh expansion run with the generators that no :interim row owns, and the directories scanned for strays. check-expansion is mixed-sources, then compare-outputs over those outputs, then strays over those directories; the CLI's expand command writes exactly those outputs, so what expand writes is what the check compares.
- Invariant: Codes: L601 file differs from re-expansion (edited by hand or stale; error), L602 output the expansion produces is missing (error), L603 file under EXP or an output directory that the expansion does not produce (error), L604 a reached :contains file lies under EXP (source and output mixed; error); a declared EXP that holds one is c-tree M012 instead and falls back to its default, so L604 is the default dir's case (dc-fix6-A). A view check restricted to view paths reports D010-D012 where this check reports L602, L601 and L603 on those paths.
- Invariant: c-lint runs this rule set last, passing root and generators; it is the one rule set that reads files.
- Invariant: Ownership: the core expansion output (everything under EXP) belongs to the :outputs row whose :generator is c-expand; an :outputs row that carries :interim (an interim writer, until its :until unit is built) is skipped, both its output paths and its directories, because the interim tool checks it; a row with :record true (a record written by a command, such as the freeze record, dc-migrate-source) is skipped the same way, because its own :check covers it and it is not expansion output; :path ":views" is a placeholder for the root's views and is not scanned here (the view check covers it).
- Invariant: Test suite tests/data/t2/expand: suite.tdg (header :contains ("m.tdg") :expansion (expansion :dir "gen") :outputs ((output work-orders :path "wo" :generator wo-gen :check "L601-L603"))), m.tdg holding one macro and one call; gen/ and wo/ are written by the adapter from a fresh expansion in a temp copy, with one injected fake generator that writes wo/f-a.md (a work-order section stand-in) and gen/stubs/f-a.py (a stub stand-in). Test suite tests/data/t2/expand-record is that suite plus a record row (output freeze-record :path "rec.txt" :generator wo-gen :check "verify-hashes" :record true) and the file rec.txt, which no generator writes.
- Invariant: Comments: the other rule set that reads files checks type 0's rule t0-no-comment-meaning (src/taskdagger/lint_comments.hy, tests tests/t2/test_lint_comments.py).
- Invariant: comments-of(text) -> list of (line, comment, whole-line): every ; comment in TEXT, outside string literals (backslash escapes honoured), its text after the leading semicolons stripped, and whether nothing but whitespace precedes it on its line. Lines count from 1.
- Invariant: A comment is allowed only when it is empty or a whole-line bare section label: four or more dashes, then plain words only (letters, digits, spaces, commas, apostrophes, slashes, dashes). Anything else, a trailing comment included, is L550 error 'a ; comment carries meaning; put it in the tree as data', subject 'FILE:LINE' (check-text(name, text)).
- Invariant: check(model) runs check-text over every file of model.files ending in .tdg that exists under model.root, read as UTF-8, in model.files order; files not on disk (an in-memory model) are skipped. c-lint runs it only with a root, as it reads files.
  - `f-check-expansion`: check-expansion(root: str, generators: tuple = ()) -> list[Diagnostic]; entry tests.adapters.lint_expansion:check-tmp
  - `f-comments-of`: comments-of(text: str) -> list[tuple[int, str, bool]]; entry taskdagger.lint_comments:comments-of
  - `f-comments-text`: check-text(name: str, text: str) -> list[Diagnostic]; entry taskdagger.lint_comments:check-text

### c-lint-refs

- Owner: `c-lint-refs`, artifacts src/taskdagger/lint_refs.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: Ref fields are read from the vocab, not listed here: every field typed id, (ref ...), (list id) or (list (ref ...)) at any nesting depth (today :for :of :phase :exercises :validates :applies-to :blocks, :parties :provider and :consumers, and the aar id fields), plus every id in contains, sequence (through par seq gate) and refs (bind from/to, merge-into to/from).
- Invariant: Load order is file order (Model.files) then position; a reference to an id that appears later in load order is a forward reference.
- Invariant: The vocab has no forward-reference marker, so an unsafe reference is exactly an unresolved one; a resolved forward reference is legal and only counted.
- Invariant: Roots are whys and contracts that no contains holds; orphans are contracts of level function, method or class that no contains holds.
- Invariant: L101 error unresolved id (subject 'HEAD ID :field' naming the referring node and its vocab field, such as :for, :phase, :hierarchy, :ordering or :references). An :outputs row's :generator naming one of the tool's own generators (TOOL-GENERATORS in lint_refs: the writers of the expansion, the views, the work orders, the stubs and the freeze record) resolves in every suite: they live in the tool, so a user suite that declares views or other outputs names them without defining them; any other unresolved generator is L101.
- Invariant: L102 error duplicate edge: the same id twice in one ref list, or the same bind stated twice in one refs (subject 'HEAD ID :field').
- Invariant: L103 info forward reference (subject 'HEAD ID :field'); counted in LintReport forward-refs.
- Invariant: L104 warning orphan contract (subject = contract id).
- Invariant: L105 info more than one root contract (subject = suite id); listing the roots in the message.
- Invariant: Multi-file suites are linted as one tree; ids need not follow any section numbering.
  - `f-refs-check`: check(model: Model) -> list[Diagnostic]; entry tests.adapters.lint_common:check-codes
  - `f-ref-edges`: ref-edges(model: Model) -> list[tuple[str, str, str]] of (source-id, field, target-id) in load order, duplicates kept; entry tests.adapters.lint_refs:ref-edges-text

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

### c-manifest

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: (-> (bundle :root Str :profile StrOrNil :cli Dict) (bundle :manifest Dict :diagnostics DiagList))
- Invariant: Manifest is a plain dict with kebab-case str keys mirroring vocab/manifest.tdg: version, environment, readiness, enforcement{mode chunk-gate start-on-observed drift-policy per-contract{id->mode}}, concurrency{max-chunks-building max-tasks-per-chunk global-max-in-progress}, retry{max backoff-seconds max-total-failures checkpoint-interval}, quality{threshold}, stubs{enabled languages output-path style include-fixtures overwrite}, fixture-runner{runner args timeout-seconds failure-behavior max-retries report-path}, wash{design blueprint executor worker record-path slot options}, design{sources recursion-depth-limit decomposition-mode}, drone{default-provider providers{name->{endpoint model timeout-seconds max-rounds}} eligible-tiers}, human-gates [{pattern approvers timeout-minutes}], task-overrides [{pattern settings}], file-index{enabled include entries{path->{identity purpose connections}}}.
- Invariant: Defaults: version 3, environment development, readiness parallel, enforcement mode validated, chunk-gate contract, start-on-observed false, drift-policy notify, concurrency 4/8/16, retry max 3 backoff-seconds 30 max-total-failures 10 checkpoint-interval 1, quality threshold 50, stubs enabled false output-path .taskdagger/stubs overwrite if-contract-changed, fixture-runner taskdagger timeout 120 fail-chunk max-retries 2 report-path .taskdagger/fixture-reports, wash design/blueprint/executor true worker false record-path .taskdagger/wash slot (preset v2-wash) options (), design sources ask recursion-depth-limit 3 decomposition-mode inline, drone none, no gates, no overrides, file-index disabled.
- Invariant: Override order, lowest first: defaults < base manifest < selected profile < per-task overrides (task-settings only) < CLI flags. Merge is a deep merge of dicts; lists and scalars replace; task-overrides and human-gates lists concatenate, later layers last.
- Invariant: sections log{sink}, secrets{resolve}, health-checks (list of name -> {entry before on-fail}), notify{sink on}, and per provider requests-per-minute and key. Defaults: log.sink records, secrets.resolve env, health-checks (), notify.sink none, notify.on (gate stuck failed), requests-per-minute 0 (no limit), health-check before dispatch on-fail halt. get-setting accepts log.sink, secrets.resolve, notify.sink, notify.on and drone.providers. A secret value never lands in the manifest, the tree or a record: a provider names its key by :key and the resolver returns it at call time. N011 error: a health-check entry or a program sink that is not a module:function string (subject = the name or section). N012 error: a provider :key while secrets.resolve is a program that cannot be imported (subject = provider).
- Invariant: the wash section is wash{design blueprint executor worker record-path slot options}; default slot (preset v2-wash), options (); closure-count, skepticism-after, emphasis-after, escalate-after and token-budget leave the core (they are v2-wash preset options, read only by that preset), so N003 no longer checks them. New section log{sink}, default records; get-setting accepts wash.slot, wash.options and log.sink.
- Invariant: the manifest layers are settings reached from the root: RECORDS is c-tree records-dir(ROOT) (default .taskdagger, cv-records), so the paths below read RECORDS/manifest.tdg and RECORDS/manifests/*.tdg.
- Invariant: load-manifest reads ROOT/.taskdagger/manifest.tdg and every ROOT/.taskdagger/manifests/*.tdg (sorted), checks forms with the vocabulary (V codes pass through), and never raises for user errors; a missing .taskdagger directory gives defaults with no diagnostics.
- Invariant: Every consumer reads settings through get-setting(manifest, 'a.b') with the dotted key paths of the layout above (dc-settings): readiness, enforcement.mode (spec-only|validated|enforced), enforcement.chunk-gate (contract|stub|verified), enforcement.start-on-observed (bool), enforcement.drift-policy, retry.max, retry.backoff-seconds, quality.threshold (int 0..100), stubs.*, wash.*, drone.*; an unknown key raises KeyError.
- Invariant: Human gates match task ids by fnmatch glob; a gated task must pass waiting-human and human-approve events before start (c-state S008).
- Invariant: List indexes in subjects are 0-based.
- Invariant: Diagnostic codes: N001 requested profile not found, N002 more than one base manifest, N003 value out of range (minimums: concurrency.* 1, retry.max 0, retry.backoff-seconds 0, retry.max-total-failures 1, retry.checkpoint-interval 1, fixture-runner.timeout-seconds 1, max-retries 0, design.recursion-depth-limit 1; quality.threshold 0..100), N004 max-tasks-per-chunk greater than global-max-in-progress, N005 duplicate manifest name, N006 empty gate or override pattern, N007 drone default-provider or per-task provider not declared, N008 file matching file-index include has no entry (warning), N009 absolute or home path in a path setting, N010 file-index entry names a missing file.
  - `f-defaults`: defaults() -> Manifest (a fresh dict each call); entry tests.adapters.manifest:manifest-defaults-pick
  - `f-get-setting`: get-setting(manifest: dict, key: str) -> value at the dotted key path; KeyError for an unknown key; entry tests.adapters.manifest:manifest-get-setting
  - `f-records-path`: records-path(root: str, value: str) -> str, ROOT-relative; entry taskdagger.manifest:records-path
  - `f-merge-layers`: merge-layers(layers: list[dict]) -> dict; never mutates its inputs; entry taskdagger.manifest:merge-layers
  - `f-load-manifest`: load-manifest(root: str, profile: str|None = None, cli: dict|None = None) -> tuple[Manifest, list[Diagnostic]]; entry tests.adapters.manifest:manifest-load-retry
  - `f-validate-manifest`: validate-manifest(manifest: dict) -> list[Diagnostic]; entry tests.adapters.manifest:manifest-validate-over-defaults
  - `f-task-settings`: task-settings(manifest: dict, task-id: str, cli: dict|None = None) -> dict, after matching task-overrides in order and then cli. Keys: readiness <- readiness, retry-max <- retry.max, wash <- wash.worker, drone <- false unless overridden, drone-provider <- drone.default-provider, drone-max-rounds <- that provider's max-rounds or nil, mode <- enforcement.per-contract[id] else enforcement.mode; task-overrides :settings use these same flat keys.; entry tests.adapters.manifest:manifest-task-settings
  - `f-human-gates`: human-gates(manifest: dict, task-ids: list[str]) -> list[str], sorted ids matching any gate pattern; entry tests.adapters.manifest:manifest-human-gates
  - `f-check-file-index`: check-file-index(manifest: dict, root: str) -> list[Diagnostic]; () when file-index is disabled; entry tests.adapters.manifest:manifest-file-index

### c-maturity

- Owner: `c-maturity`, artifacts src/taskdagger/maturity.hy
- Signature: Maturity in {observed, provisional, frozen, broken}; target may also be discarded (observed only)
- Invariant: Legal moves: observed->provisional (adopt), observed->frozen (promote only), observed->discarded, provisional->frozen (gate-ok required), frozen->broken (reason required), broken->provisional (reopen). Nothing else; frozen is otherwise immutable.
- Invariant: transition returns (new-maturity, diagnostics); on any error new-maturity equals current.
- Invariant: promote via fixtures needs at least one Evidence item and every item ok; via ratification needs a non-empty rationale and reviewer; either path alone suffices; the result records via, by, rationale and evidence count for provenance.
- Invariant: is-stale compares a recorded v2 full hash with hash-v2 of a re-extracted subset.
- Invariant: Diagnostic codes: C101 illegal transition, C102 no-op transition (warning), C103 freeze without passing gate, C104 break without reason, C110 promote from non-observed, C111 fixture evidence empty or failing, C112 ratification without rationale or reviewer, C120 touched parameter untyped in a skeleton.
- Invariant: Bad argument values (unknown maturity, unknown via) raise ValueError.
  - `f-transition`: transition(current: str, target: str, subject: str, gate-ok: bool = False, reason: str|None = None, via-promote: bool = False) -> tuple[str, list[Diagnostic]]; entry taskdagger.maturity:transition
  - `f-promote`: promote(current: str, subject: str, via: 'fixtures'|'ratification', evidence: list[Evidence]|None = None, rationale: str|None = None, by: str|None = None) -> tuple[str, dict, list[Diagnostic]]  ; dict = {via, by, rationale, evidence-count}; entry tests.adapters.maturity:promote-sample
  - `f-is-stale`: is-stale(recorded-full: str, current: HashSubset) -> bool; entry tests.adapters.maturity:is-stale-case
  - `f-extract-skeleton`: extract-skeleton(source: str, name: str, source-file: str, commit: str, at: str) -> Node  ; Python source only, via ast; entry tests.adapters.maturity:skeleton-text
  - `f-skeleton-complete`: skeleton-complete(signature: str, subject: str, touched: list[str]) -> list[Diagnostic]  ; complete when every touched parameter and the return ('return') are annotated; entry taskdagger.maturity:skeleton-complete
  - `f-retire-seam`: retire-seam(model: Model, contract-id: str, merged-into: str, reason: str) -> Node  ; the how-not recording that the seam existed and why it was removed; entry tests.adapters.maturity:retire-seam-text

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

### c-pack

- Owner: `c-pack`, artifacts src/taskdagger/pack.hy, tests/adapters/pack.hy
- Signature: (-> (bundle :root Str) (bundle :pack Str))
- Invariant: Pack text = write-canonical of (taskdagger-pack :version 2 :root ID FILE ... RECORD ...) and one newline. FILE = (file PATH TEXT) for each reached-files path in order and TEXT is that file's text as read (UTF-8, line ends kept). RECORD = (record PATH TEXT) for every .tdg file under the root's records dir, PATH root-relative, sorted and TEXT verbatim, because the freeze record holds every frozen contract's maturity (dc-fix6-D, r6d-10). Views are not packed; the root form carries their declarations.
- Invariant: Members and records are carried as source text, never re-read or re-written (dc-fix6-A): any syntax the root's :reader takes, Hy brackets, backtick, comments anywhere and layout included, packs. A file holding a control character other than newline and tab, which a canonical string cannot spell, raises PackError P001 (subject = path).
- Invariant: pack-tree calls c-tree read-root; its first error diagnostic raises PackError P005 carrying that code.
- Invariant: unpack-tree(text, out-dir) reads exactly one taskdagger-pack form whose file entries are each (file PATH TEXT) and record entries each (record PATH TEXT) (else PackError P002), refuses a path that is absolute, escapes out-dir or repeats (P003) and an out-dir that exists and is not empty (P004), then writes each member and record TEXT unchanged with atomic-write. It returns the written paths in pack order. pack-files ignores record entries, pack-records lists them, and pack-texts gives {PATH: source text} of the files alone.
- Invariant: pack-tree(unpack-tree(P)) equals P byte for byte for every pack P, and unpack-tree(pack-tree(S)) reproduces every member file and run record of S byte for byte.
- Invariant: pack-check(root) gives P010 (warning, subject = path) for each reached file the pack cannot carry (P001's condition), else ().
- Invariant: Test suites under tests/data/t1/pack/: ok = suite.tdg (header :contains ("a.tdg")) and a.tdg holding one comment line, a blank line and (why w1 :term t :text "x"); loose = ok with extra spaces inside the why; inner-comment = ok with a comment line inside the why; crlf = suite.tdg alone, its one line ended by CR LF; records = ok plus .taskdagger/freezes.tdg holding one freeze line.
  - `f-pack-tree`: pack-tree(root: str, vocab: Vocab|None = None) -> str; entry tests.adapters.pack:pack-summary
  - `f-unpack-tree`: unpack-tree(text: str, out-dir: str) -> list[str]; entry tests.adapters.pack:roundtrip
  - `f-pack-check`: pack-check(root: str) -> list[Diagnostic]; entry taskdagger.pack:pack-check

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

### c-state

- Owner: `c-state`, artifacts src/taskdagger/state.hy, tests/adapters/state.hy
- Signature: (-> (bundle :state Dict :event Dict :plan Plan :now Str) (bundle :state Dict :diagnostics DiagList))
- Invariant: block requires the event field reason; it adds the marker "manual" to blocked-by and records reason in the task's error; unblock clears the marker. S020 accepts "manual" as a blocker.
- Invariant: cascade blocking (exhausted fail, break-contract) never overwrites in_progress, waiting_human or partial tasks: they keep their status and each gets an S017 warning (subject task id) so the executor decides.
- Invariant: Event field types are checked before any change: ids are strings, window-seconds and check are ints (check 1..7), evidence-kind is a string; a wrong type is S014 and the state is unchanged.
- Invariant: The sync event (field contracts, the contract view id -> {maturity hash current}) runs sync-state(state, plan, contracts, now), which makes state follow the plan and the contract view: plan tasks missing from state are added pending; state tasks absent from the plan are removed when pending, ready or blocked, otherwise kept with an S027 warning; chunks are added, removed and their members, children, boundary and pool rewritten from the plan; contracts{id} maturity and hash are set from the contracts view (id -> {maturity hash}); a frozen contract whose current hash differs from its freeze hash is set broken with broken-reason "edited after freeze" and cascades; then roll-up and recompute; the sync event is appended like any other. f-apply-event fixtures with :base-suite build the state from that suite's plan and apply events to the plan of :suite, ending with a sync event carrying :sync-contracts (a view entry with :current unlike :hash means edited after freeze). Run state never invents maturity.
- Invariant: record-evidence takes task or chunk or contract, check (int 1..7 or nil), evidence-kind, ok, detail; report-done with an evidence field appends that evidence item for the task in the same event and refuses ok false (S018, state unchanged).
- Invariant: New codes: S017 cascade skipped an active task (warning), S018 report-done with failing evidence, S027 state task no longer in the plan (warning), S028 contract maturity in state differs from the contract view (verify-state, given the view).
- Invariant: State is a dict of plain data (to-data renders it; c-store writes it as one run-state form): schema 3, revision int (0 when new; c-store owns increments), created-at, updated-at, policy{readiness chunk-gate mode start-on-observed retry-max backoff-seconds drift-policy gated: sorted task ids}, halted bool, tasks{id->{status attempts started-at completed-at eligible-at error reported bool provenance blocked-by: sorted ids partial-artifacts approved bool dispatch{worker dispatched-at window-seconds last-signal}|null}}, chunks{id->{status members children parent boundary pool started-at verified-at held bool evidence: ids}}, contracts{id->{maturity stub observed-at provenance hash broken-reason}}, evidence[{id ev-N, task|chunk|contract, check int|null, kind (from the record-evidence event field evidence-kind, default fixture), ok, detail, at}], events[{seq at kind ...event fields}], metrics{by-status counts, attempts, failures, verified-pools, unverified-pools}.
- Invariant: Task states: pending ready in_progress completed failed blocked skipped waiting_human partial. Transitions (event: from -> to): start ready|partial -> in_progress; report-done in_progress -> in_progress (sets reported); dispatch ready -> ready, sets dispatch{worker dispatched-at=now window-seconds last-signal=now}; complete in_progress -> completed only when reported; fail in_progress -> ready while attempts < retry-max, else failed; partial in_progress -> partial; skip pending|ready|blocked|waiting_human|failed|partial -> skipped; retry failed -> ready; block pending|ready -> blocked; unblock blocked -> pending; waiting-human ready -> waiting_human; human-approve waiting_human -> ready. resume and complete clear dispatch. Recompute moves pending -> ready via ready-fn after every event. Any other move is S001 and leaves the state unchanged.
- Invariant: complete records provenance from the event: worker-reported (default), executor-verified (needs an ok evidence item for the task, else S009) or executor-authored. A task is never completed unreported (S005).
- Invariant: fail increments attempts and sets eligible-at = now + backoff-seconds * 2^(attempts-1) (advisory for dispatchers; start does not check it); at attempts = retry-max the task fails (S011 warning, assess its contract) and every transitive dependent not completed or skipped becomes blocked with the failed id in blocked-by. retry, skip or completion of a blocker removes it from every blocked-by; a task whose blocked-by empties becomes pending, then recompute.
- Invariant: start of a gated task that is not approved is S008; waiting-human then human-approve sets approved.
- Invariant: break-contract sets maturity broken; every task requiring it and not completed or skipped becomes blocked by the contract id; a chunk whose child chunk's boundary contract broke becomes blocked; drift-policy halt sets halted. freeze-contract (provisional|broken|observed -> frozen, records hash; an already frozen contract is S016 and leaves the state unchanged) removes the id from every blocked-by and recomputes; a blocked chunk returns to building or pending by roll-up.
- Invariant: Chunk states: pending building verifying verified failed blocked. Roll-up after every event: pending -> building when any member left pending/ready or any child chunk left pending (a chunk with only sub-chunks builds through them); building -> verifying when every member is completed or skipped and every child chunk is verified; a member failed -> failed. verified only by verify-chunk; fail-chunk verifying -> failed; restart-chunk failed -> building, clears its evidence and sets held; roll-up leaves a held chunk building, not moving it to verifying, until after a later event that changes a member's status or records evidence for that chunk, which clears held. Illegal chunk moves are S012.
- Invariant: verify-chunk needs status verifying (else S012), every boundary contract frozen (else S007, one per contract, by contract id) and an ok evidence item for that chunk for each check 1..7 (member suites, internal composition, boundary fixtures vs real, interaction, semantic alignment, metric, no undeclared boundaries; else one S006 naming the missing checks, emitted after the S007s); a chunk with pool ui also needs ok evidence of kind screenshot (else S013). Only then verified, and its outputs become visible (visible-outputs).
- Invariant: new-state fills policy from the manifest with c-manifest get-setting: readiness, enforcement.chunk-gate, enforcement.mode, enforcement.start-on-observed, retry.max, retry.backoff-seconds, enforcement.drift-policy, and gated = human-gates over the plan's task ids. Every contract starts with stub false.
- Invariant: Readiness is recomputed through the injected ready-fn(plan, state) -> list of task ids (default c-readiness ready-tasks), which reads only task status, contract maturity and stub, chunk status and policy.
- Invariant: record-stub sets contracts[id].stub = true for a frozen contract; a contract not frozen is S015 and leaves the state unchanged.
- Invariant: record-evidence appends an evidence item; it never changes a status. note appends an event with its timestamp; notes never overwrite.
- Invariant: apply-event never mutates its input state or the plan; the plan is immutable and never stored in state; events append in order with seq.
- Invariant: Diagnostic codes: S001 illegal task transition, S002 unknown task, S003 unknown chunk, S004 unknown contract, S005 complete without report-done, S006 chunk verification evidence missing, S007 boundary contract not frozen at verify, S008 start of an unapproved gated task, S009 executor-verified without evidence, S010 unknown event kind, S011 retries exhausted (warning), S012 illegal chunk transition, S013 ui pool without screenshot evidence, S014 event missing a required field, S015 record-stub on a contract that is not frozen, S016 freeze-contract on a contract already frozen. verify-state: S020 blocked with no broken contract or failed task in blocked-by, S021 chunk status disagrees with roll-up, S022 chunk member not in tasks, S023 in_progress without started-at, S024 completed without provenance, S025 schema version not 3, S026 plan task missing from state. reconcile: S030 in_progress task with now - dispatched-at > window-seconds and worker not in live-workers (warning). preflight: S040 no state, S042 boundary contract not frozen, S043 frozen contract without passing fixture evidence, S044 stub missing while stubs enabled; S042-S044 are errors in enforced mode and warnings otherwise.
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

### f-apply-event

- Owner: `c-state`, artifacts src/taskdagger/state.hy, tests/adapters/state.hy
- Signature: apply-event(state: dict, event: dict, plan: Plan, model: Model, now: str = utc-now(), ready-fn = ready-tasks (called as ready-fn(plan, state))) -> tuple[dict, list[Diagnostic]]
- Invariant: []

### f-apply-mode

- Owner: `c-freeze`, artifacts src/taskdagger/freeze.hy
- Signature: apply-mode(diagnostics: list[Diagnostic], mode: 'spec-only'|'validated'|'enforced') -> list[Diagnostic]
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

### f-ascii

- Owner: `c-views`, artifacts src/taskdagger/views.hy, tests/adapters/views.hy
- Signature: ascii(source: Model|Plan, view: str) -> str
- Invariant: []

### f-base-env

- Owner: `c-base`, artifacts src/taskdagger/base.hy, tests/adapters/base.hy
- Signature: base-env(macros: MacroTable|None = None, effects: dict|None = None) -> Env
- Invariant: []

### f-build-bundle

- Owner: `c-package`, artifacts src/taskdagger/package.hy, tests/adapters/package.hy
- Signature: build-bundle(skill-dir, out-path, reserved-terms, check) -> (diags, Bundle|None)
- Invariant: []

### f-build-request

- Owner: `c-cite`, artifacts src/taskdagger/cite.hy, tests/adapters/cite.hy
- Signature: build-request(url: str) -> urllib.request.Request; raises ValueError unless the scheme is http or https
- Invariant: []

### f-bundle-fields

- Owner: `c-lint-contract`, artifacts src/taskdagger/lint_contract.hy
- Signature: bundle-fields(signature: Node, side: 'in'|'out') -> list[str]|None; None when the signature is not (-> (bundle ...) (bundle ...)); the row variable after | is not a field
- Invariant: []

### f-check-contract-json

- Owner: `c-aliases`, artifacts src/taskdagger/aliases.hy, tests/adapters/aliases.hy
- Signature: check-contract-json(contract: dict) -> list[Diagnostic]; run on a normalised contract
- Invariant: []

### f-check-docs

- Owner: `c-render`, artifacts src/taskdagger/render.hy, tests/adapters/render.hy
- Signature: check-docs(root: str, out-dir: str, audience: str = "human") -> list[Diagnostic]
- Invariant: []

### f-check-env

- Owner: `c-commands-common`, artifacts src/taskdagger/commands/common.hy, src/taskdagger/commands/__init__.hy, tests/adapters/commands_common.hy
- Signature: check-env(env) -> dict
- Invariant: []

### f-check-expansion

- Owner: `c-lint-expansion`, artifacts src/taskdagger/lint_expansion.hy, tests/adapters/lint_expansion.hy, src/taskdagger/lint_comments.hy, tests/t2/test_lint_comments.py
- Signature: check-expansion(root: str, generators: tuple = ()) -> list[Diagnostic]
- Invariant: []

### f-check-file-index

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: check-file-index(manifest: dict, root: str) -> list[Diagnostic]; () when file-index is disabled
- Invariant: []

### f-check-form

- Owner: `c-vocab`, artifacts src/taskdagger/vocab.hy
- Signature: check-form(vocab: Vocab, node: Node, allowed: frozenset[str]|None = None, path: str = '') -> list[Diagnostic]
- Invariant: []

### f-check-preset

- Owner: `c-wash-presets`, artifacts src/taskdagger/wash_presets/__init__.hy, src/taskdagger/wash_presets/v2_wash.hy, tests/adapters/wash_presets.hy
- Signature: check-preset(preset: Preset) -> list[Diagnostic]
- Invariant: []

### f-check-table

- Owner: `c-gloss`, artifacts src/taskdagger/gloss.hy, tests/adapters/gloss.hy
- Signature: check-table(vocab: Vocab, table: dict[str, Callable]|None = None) -> list[Diagnostic]; None checks the shipped dispatch table
- Invariant: []

### f-check-value

- Owner: `c-vocab`, artifacts src/taskdagger/vocab.hy
- Signature: check-value(vocab: Vocab, type: Type, node: Node, path: str) -> list[Diagnostic]
- Invariant: []

### f-check-views

- Owner: `c-derive`, artifacts src/taskdagger/derive.hy, tests/adapters/derive.hy
- Signature: check-views(root: str) -> list[Diagnostic]
- Invariant: []

### f-checks-check

- Owner: `c-lint-checks`, artifacts src/taskdagger/lint_checks.hy, tests/adapters/lint_checks.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: []

### f-children

- Owner: `c-model`, artifacts src/taskdagger/model.hy
- Signature: children(model: Model, contract-id: str) -> list[Form]
- Invariant: []

### f-chunk-events

- Owner: `c-state`, artifacts src/taskdagger/state.hy, tests/adapters/state.hy
- Signature: apply-event as above, observed through chunk statuses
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

### f-compile-findings

- Owner: `c-aar`, artifacts src/taskdagger/aar.hy, src/taskdagger/vocab/aar.tdg, tests/adapters/aar.hy
- Signature: compile-findings(texts: dict[str, str]) -> list[Check]
- Invariant: []

### f-contract-check

- Owner: `c-lint-contract`, artifacts src/taskdagger/lint_contract.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: []

### f-contract-digest

- Owner: `c-expand`, artifacts src/taskdagger/expand.hy, tests/adapters/expand.hy
- Signature: contract-digest(expansion: Expansion, id: str, hasher: Callable[[Node], str]) -> str
- Invariant: []

### f-contract-handlers

- Owner: `c-commands-contract`, artifacts src/taskdagger/commands/contract.hy, tests/adapters/commands_contract.hy
- Signature: sorted(HANDLERS) of the contract module
- Invariant: []

### f-contract-to-form

- Owner: `c-bridge`, artifacts src/taskdagger/bridge.hy, tests/adapters/bridge.hy
- Signature: contract-to-form(contract: dict) -> tuple[SList, list[Diagnostic]]
- Invariant: []

### f-coverage-check

- Owner: `c-lint-coverage`, artifacts src/taskdagger/lint_coverage.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: []

### f-default-fetch

- Owner: `c-cite`, artifacts src/taskdagger/cite.hy, tests/adapters/cite.hy
- Signature: default-fetch(url: str, timeout: int = 20, opener: Callable = urllib.request.urlopen) -> tuple[int, str]; sends build-request(url)
- Invariant: []

### f-defaults

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: defaults() -> Manifest (a fresh dict each call)
- Invariant: []

### f-digest

- Owner: `c-writer`, artifacts src/taskdagger/writer.hy
- Signature: digest(node: Node) -> str  (64 hex chars)
- Invariant: []

### f-digest-forms

- Owner: `c-writer`, artifacts src/taskdagger/writer.hy
- Signature: digest-forms(nodes: list[Node]) -> str  = sha256 of canonical forms joined by a single newline
- Invariant: []

### f-doc-lint

- Owner: `c-doclint`, artifacts src/taskdagger/doclint.hy
- Signature: doc-lint(path, headings, budget, skill-root='skill', terms=None) -> list[Diagnostic]
- Invariant: []

### f-dot

- Owner: `c-views`, artifacts src/taskdagger/views.hy, tests/adapters/views.hy
- Signature: dot(source: Model|Plan, view: str) -> str
- Invariant: []

### f-dual-check

- Owner: `c-hyreader`, artifacts src/taskdagger/hyreader.hy
- Signature: dual-check(text: str, origin: str = "<text>") -> list[Diagnostic]
- Invariant: []

### f-eval-form

- Owner: `c-base`, artifacts src/taskdagger/base.hy, tests/adapters/base.hy
- Signature: eval-form(node: Node, env: Env) -> Any
- Invariant: []

### f-exec-handlers

- Owner: `c-commands-exec`, artifacts src/taskdagger/commands/exec.hy, tests/adapters/commands_exec.hy
- Signature: sorted(HANDLERS) of the exec module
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

### f-export-schema

- Owner: `c-schema-export`, artifacts src/taskdagger/schema_export.hy, tests/adapters/schema_export.hy
- Signature: export-schema(vocab: Vocab) -> Node
- Invariant: []

### f-extract-skeleton

- Owner: `c-maturity`, artifacts src/taskdagger/maturity.hy
- Signature: extract-skeleton(source: str, name: str, source-file: str, commit: str, at: str) -> Node  ; Python source only, via ast
- Invariant: Result is (contract f-NAME :level function :maturity observed :interface (interface :signature SIG :side-effects (unknown)) :provenance (provenance :source-file F :commit C :extractor "taskdagger.maturity:extract-skeleton" :extracted-at AT)); SIG = name + '(' + ast.unparse(args) + ')' + (' -> ' + ast.unparse(returns) when present); the id is f- plus name with _ replaced by -.

### f-field

- Owner: `c-model`, artifacts src/taskdagger/model.hy
- Signature: field(form: Form, name: str, default=None) -> Node|default
- Invariant: []

### f-file-aar

- Owner: `c-aar`, artifacts src/taskdagger/aar.hy, src/taskdagger/vocab/aar.tdg, tests/adapters/aar.hy
- Signature: file-aar(root: str, text: str, now=utc-now) -> str root-relative path
- Invariant: []

### f-freeze-check

- Owner: `c-freeze`, artifacts src/taskdagger/freeze.hy
- Signature: freeze-check(model: Model, contract-id: str, evidence: list[Evidence]|None = None, registry: dict|None = None, mode: str = 'validated', legacy-object: Callable|None = None) -> FreezeReport
- Invariant: []

### f-freeze-record

- Owner: `c-tree`, artifacts src/taskdagger/tree.hy, tests/adapters/tree.hy
- Signature: freeze-record(root: str, root-info: Root|None = None) -> tuple[dict[str, dict], list[Diagnostic]]
- Invariant: []

### f-from-data

- Owner: `c-fixtures`, artifacts src/taskdagger/fixtures.hy
- Signature: from-data(node: Node) -> Python value
- Invariant: []

### f-gate-questions

- Owner: `c-workorder`, artifacts src/taskdagger/workorder.hy, tests/adapters/workorder.hy
- Signature: gate-questions(model: Model, contract-id: str) -> list[Diagnostic] for S7, S8, S9
- Invariant: []

### f-generate-stub

- Owner: `c-stubs`, artifacts src/taskdagger/stubs.hy, tests/adapters/stubs.hy
- Signature: generate-stub(model: Model, contract-id: str, language: str = 'python') -> str
- Invariant: []

### f-generate-work-order

- Owner: `c-workorder`, artifacts src/taskdagger/workorder.hy, tests/adapters/workorder.hy
- Signature: generate-work-order(model: Model, plan: Plan, task-id: str, manifest: Manifest, archive: str|None = None, now=utc-now, read-files: bool = True, template: str|None = None) -> str
- Invariant: []

### f-get-setting

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: get-setting(manifest: dict, key: str) -> value at the dotted key path; KeyError for an unknown key
- Invariant: []

### f-graph-of

- Owner: `c-views`, artifacts src/taskdagger/views.hy, tests/adapters/views.hy
- Signature: graph-of(source: Model|Plan, view: str) -> Graph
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

### f-integrity

- Owner: `c-lint`, artifacts src/taskdagger/lint.hy
- Signature: integrity(diagnostics: list[Diagnostic], model: Model, load-diagnostics: list[Diagnostic]) -> LintReport
- Invariant: []

### f-is-stale

- Owner: `c-maturity`, artifacts src/taskdagger/maturity.hy
- Signature: is-stale(recorded-full: str, current: HashSubset) -> bool
- Invariant: []

### f-json-to-tree

- Owner: `c-bridge`, artifacts src/taskdagger/bridge.hy, tests/adapters/bridge.hy
- Signature: json-to-tree(dag: dict) -> tuple[list[SList], list[Diagnostic]]
- Invariant: []

### f-k-break

- Owner: `c-commands-contract`, artifacts src/taskdagger/commands/contract.hy, tests/adapters/commands_contract.hy
- Signature: k-break(args, ctx) -> Result
- Invariant: []

### f-k-freeze

- Owner: `c-commands-contract`, artifacts src/taskdagger/commands/contract.hy, tests/adapters/commands_contract.hy
- Signature: k-freeze(args, ctx) -> Result
- Invariant: []

### f-k-lint

- Owner: `c-commands-contract`, artifacts src/taskdagger/commands/contract.hy, tests/adapters/commands_contract.hy
- Signature: k-lint(args, ctx) -> Result(data: LintReport counts, diagnostics)
- Invariant: []

### f-layers-check

- Owner: `c-lint-layers`, artifacts src/taskdagger/lint_layers.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: []

### f-legacy-object

- Owner: `c-bridge`, artifacts src/taskdagger/bridge.hy, tests/adapters/bridge.hy
- Signature: legacy-object?(node: Node) -> bool
- Invariant: []

### f-level-rank

- Owner: `c-lint-contract`, artifacts src/taskdagger/lint_contract.hy
- Signature: level-rank(level: str) -> int; project 4, module 3, class 2, method 1, function 1
- Invariant: []

### f-lint

- Owner: `c-lint`, artifacts src/taskdagger/lint.hy
- Signature: lint(model, rules=None, reserved=('chl',), load-diagnostics=(), root=None, generators=(), effects=None) -> tuple[LintReport, list[Diagnostic]]
- Invariant: []

### f-list-tools

- Owner: `c-package`, artifacts src/taskdagger/package.hy, tests/adapters/package.hy
- Signature: list-tools(files: list[str]) -> list[str] (sorted)
- Invariant: []

### f-load-expanded

- Owner: `c-expand`, artifacts src/taskdagger/expand.hy, tests/adapters/expand.hy
- Signature: load-expanded(root: str, vocab: Vocab|None = None) -> tuple[Model, list[Diagnostic]]
- Invariant: []

### f-load-forms

- Owner: `c-loader`, artifacts src/taskdagger/loader.hy
- Signature: load-forms(named: dict[str, list[Node]], root: str = '.', vocab: Vocab|None = None) -> tuple[Model, list[Diagnostic]]
- Invariant: []

### f-load-json-forms

- Owner: `c-bridge`, artifacts src/taskdagger/bridge.hy, tests/adapters/bridge.hy
- Signature: load-json-forms(path: str, allow-conflict: bool = False) -> tuple[list[SList], list[Diagnostic]]; reads UTF-8 JSON, runs c-aliases normalise (diagnostics kept), then json-to-tree; the loader's entry for *.json (F-bridge-02)
- Invariant: []

### f-load-manifest

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: load-manifest(root: str, profile: str|None = None, cli: dict|None = None) -> tuple[Manifest, list[Diagnostic]]
- Invariant: []

### f-load-model

- Owner: `c-commands-common`, artifacts src/taskdagger/commands/common.hy, src/taskdagger/commands/__init__.hy, tests/adapters/commands_common.hy
- Signature: load-model(ctx: Ctx) -> tuple[Model, list[Diagnostic]]
- Invariant: []

### f-load-preset

- Owner: `c-wash-presets`, artifacts src/taskdagger/wash_presets/__init__.hy, src/taskdagger/wash_presets/v2_wash.hy, tests/adapters/wash_presets.hy
- Signature: load-preset(name: str) -> Preset
- Invariant: []

### f-load-record

- Owner: `c-wash`, artifacts src/taskdagger/wash.hy, tests/adapters/wash.hy
- Signature: load-record(root: str, id: str, manifest: Manifest|None = None, env: dict|None = None) -> WashRecord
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

### f-match-quote

- Owner: `c-cite`, artifacts src/taskdagger/cite.hy, tests/adapters/cite.hy
- Signature: match-quote(quote: str, text: str) -> bool
- Invariant: []

### f-me-dry-run

- Owner: `c-multiedit`, artifacts src/taskdagger/multiedit.py, tests/t5/test_multiedit.py, tests/t5/test_multiedit_v2.py, tests/adapters/multiedit.hy
- Signature: apply(dry-run=True) -> ApplyReport
- Invariant: []

### f-me-edit

- Owner: `c-multiedit`, artifacts src/taskdagger/multiedit.py, tests/t5/test_multiedit.py, tests/t5/test_multiedit_v2.py, tests/adapters/multiedit.hy
- Signature: MultiEdit.edit + apply
- Invariant: []

### f-me-legacy-tests

- Owner: `c-multiedit`, artifacts src/taskdagger/multiedit.py, tests/t5/test_multiedit.py, tests/t5/test_multiedit_v2.py, tests/adapters/multiedit.hy
- Signature: the 73 carried-over cbtdag tests
- Invariant: []

### f-me-pipe

- Owner: `c-multiedit`, artifacts src/taskdagger/multiedit.py, tests/t5/test_multiedit.py, tests/t5/test_multiedit_v2.py, tests/adapters/multiedit.hy
- Signature: CLI under a closed stdout pipe
- Invariant: []

### f-me-session

- Owner: `c-multiedit`, artifacts src/taskdagger/multiedit.py, tests/t5/test_multiedit.py, tests/t5/test_multiedit_v2.py, tests/adapters/multiedit.hy
- Signature: read --session S --check; stale
- Invariant: []

### f-me-transact

- Owner: `c-multiedit`, artifacts src/taskdagger/multiedit.py, tests/t5/test_multiedit.py, tests/t5/test_multiedit_v2.py, tests/adapters/multiedit.hy
- Signature: transact(ops) -> ApplyReport
- Invariant: []

### f-me-work-order

- Owner: `c-multiedit`, artifacts src/taskdagger/multiedit.py, tests/t5/test_multiedit.py, tests/t5/test_multiedit_v2.py, tests/adapters/multiedit.hy
- Signature: main(['edit', '--work-order', F, ...])
- Invariant: []

### f-merge-layers

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: merge-layers(layers: list[dict]) -> dict; never mutates its inputs
- Invariant: []

### f-mermaid

- Owner: `c-views`, artifacts src/taskdagger/views.hy, tests/adapters/views.hy
- Signature: mermaid(source: Model|Plan, view: str) -> str
- Invariant: []

### f-migrate-tdag

- Owner: `c-migrate`, artifacts src/taskdagger/migrate.hy, tests/adapters/migrate.hy
- Signature: migrate-tdag(tdag: dict) -> tuple[list[SList], dict|None, list[Diagnostic]] = json-to-tree of migrate-to-json's dag; diagnostics of both concatenated
- Invariant: []

### f-migrate-to-json

- Owner: `c-migrate`, artifacts src/taskdagger/migrate.hy, tests/adapters/migrate.hy
- Signature: migrate-to-json(tdag: dict) -> tuple[dict|None, dict|None, list[Diagnostic]]  (taskdagger dag, report, diagnostics)
- Invariant: []

### f-new-state

- Owner: `c-state`, artifacts src/taskdagger/state.hy, tests/adapters/state.hy
- Signature: new-state(plan: Plan, model: Model, manifest: dict|None = None, now: str = utc-now(), ready-fn = ready-tasks (called as ready-fn(plan, state))) -> dict
- Invariant: []

### f-newly-ready

- Owner: `c-state`, artifacts src/taskdagger/state.hy, tests/adapters/state.hy
- Signature: newly-ready(before: dict, after: dict) -> list[str], sorted ids ready in after and not ready in before (BG-003)
- Invariant: []

### f-normalise

- Owner: `c-aliases`, artifacts src/taskdagger/aliases.hy, tests/adapters/aliases.hy
- Signature: normalise(dag: dict, allow-conflict: bool = False) -> tuple[dict, list[Diagnostic]]
- Invariant: []

### f-now-of

- Owner: `c-commands-common`, artifacts src/taskdagger/commands/common.hy, src/taskdagger/commands/__init__.hy, tests/adapters/commands_common.hy
- Signature: now-of(env) -> str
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

### f-pack-check

- Owner: `c-pack`, artifacts src/taskdagger/pack.hy, tests/adapters/pack.hy
- Signature: pack-check(root: str) -> list[Diagnostic]
- Invariant: []

### f-pack-suite

- Owner: `c-render`, artifacts src/taskdagger/render.hy, tests/adapters/render.hy
- Signature: pack-suite(root: str, author: str = 'taskdagger', now: str|None = None) -> str; None means utc-now()
- Invariant: []

### f-pack-tree

- Owner: `c-pack`, artifacts src/taskdagger/pack.hy, tests/adapters/pack.hy
- Signature: pack-tree(root: str, vocab: Vocab|None = None) -> str
- Invariant: []

### f-plist

- Owner: `c-model`, artifacts src/taskdagger/model.hy
- Signature: plist(node: SList) -> dict[str, Node]
- Invariant: []

### f-preflight

- Owner: `c-state`, artifacts src/taskdagger/state.hy, tests/adapters/state.hy
- Signature: preflight(plan: Plan, state: dict|None, manifest: dict, root: str) -> list[Diagnostic]; boundary checks per chunk in plan order, then fixture evidence per contract in id order, then stubs; state None gives exactly one S040 (subject "state") and no other check
- Invariant: []

### f-promote

- Owner: `c-maturity`, artifacts src/taskdagger/maturity.hy
- Signature: promote(current: str, subject: str, via: 'fixtures'|'ratification', evidence: list[Evidence]|None = None, rationale: str|None = None, by: str|None = None) -> tuple[str, dict, list[Diagnostic]]  ; dict = {via, by, rationale, evidence-count}
- Invariant: []

### f-provenance-check

- Owner: `c-lint-provenance`, artifacts src/taskdagger/lint_provenance.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: []

### f-query-handlers

- Owner: `c-commands-query`, artifacts src/taskdagger/commands/query.hy, tests/adapters/commands_query.hy
- Signature: sorted(HANDLERS) of the query module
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

### f-read-json

- Owner: `c-bridge`, artifacts src/taskdagger/bridge.hy, tests/adapters/bridge.hy
- Signature: read-json(path: str) -> dict; the UTF-8 JSON object at PATH, unchanged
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

### f-ref-edges

- Owner: `c-lint-refs`, artifacts src/taskdagger/lint_refs.hy
- Signature: ref-edges(model: Model) -> list[tuple[str, str, str]] of (source-id, field, target-id) in load order, duplicates kept
- Invariant: []

### f-reflect-plugin

- Owner: `c-package`, artifacts src/taskdagger/package.hy, tests/adapters/package.hy
- Signature: reflect-plugin(bundle: Bundle, plugin-dir: str, check: bool = False) -> list[Diagnostic]
- Invariant: []

### f-refs-check

- Owner: `c-lint-refs`, artifacts src/taskdagger/lint_refs.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: []

### f-render-docs

- Owner: `c-render`, artifacts src/taskdagger/render.hy, tests/adapters/render.hy
- Signature: render-docs(model: Model, audience: str = "human") -> dict[str, str]
- Invariant: []

### f-render-gloss

- Owner: `c-gloss`, artifacts src/taskdagger/gloss.hy, tests/adapters/gloss.hy
- Signature: render-gloss(gloss: Node, subject: str, terms: dict[str,str]|None = None) -> str
- Invariant: []

### f-render-view

- Owner: `c-derive`, artifacts src/taskdagger/derive.hy, tests/adapters/derive.hy
- Signature: render-view(model: Model, kind: str, checks: list[Diagnostic] = (), template: str|None = None) -> str|dict[str, str]
- Invariant: []

### f-rendered

- Owner: `c-derive`, artifacts src/taskdagger/derive.hy, tests/adapters/derive.hy
- Signature: rendered(root: str) -> tuple[dict[str, str], list[str]]
- Invariant: []

### f-replay-events

- Owner: `c-state`, artifacts src/taskdagger/state.hy, tests/adapters/state.hy
- Signature: replay-events(plan: Plan, model: Model, events: list[dict], manifest: dict|None = None, created-at: str) -> tuple[dict, list[Diagnostic]]; equals folding apply-event over new-state, each event applied at its recorded at
- Invariant: []

### f-replay-report

- Owner: `c-archive`, artifacts src/taskdagger/archive.hy, tests/adapters/archive.hy
- Signature: replay-report(archive: str, model: Model, plan: Plan) -> list[dict] {task verdict verify-chunk} in plan task order
- Invariant: []

### f-resolve-slot

- Owner: `c-wash`, artifacts src/taskdagger/wash.hy, tests/adapters/wash.hy
- Signature: resolve-slot(manifest: dict|None = None, root: str = '.') -> Slot
- Invariant: []

### f-resume

- Owner: `c-state`, artifacts src/taskdagger/state.hy, tests/adapters/state.hy
- Signature: resume(state: dict, now: str = utc-now()) -> dict; every in_progress task becomes ready, attempts unchanged, dispatch cleared, one resume event appended
- Invariant: []

### f-retire-seam

- Owner: `c-maturity`, artifacts src/taskdagger/maturity.hy
- Signature: retire-seam(model: Model, contract-id: str, merged-into: str, reason: str) -> Node  ; the how-not recording that the seam existed and why it was removed
- Invariant: []

### f-rules-check

- Owner: `c-lint-rules`, artifacts src/taskdagger/lint_rules.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: []

### f-run-check

- Owner: `c-base`, artifacts src/taskdagger/base.hy, tests/adapters/base.hy
- Signature: run-check(check: Node, model: Model, env: Env) -> dict|Diagnostic
- Invariant: []

### f-run-checks

- Owner: `c-aar`, artifacts src/taskdagger/aar.hy, src/taskdagger/vocab/aar.tdg, tests/adapters/aar.hy
- Signature: run-checks(checks: list[Check], root: str) -> list[Diagnostic]
- Invariant: []

### f-run-contract

- Owner: `c-fixtures`, artifacts src/taskdagger/fixtures.hy
- Signature: run-contract(model: Model, contract-id: str, ...) -> list[Evidence], one per fixture in order; contracts without an :entry give one failed item 'no entry'
- Invariant: []

### f-run-fixture

- Owner: `c-fixtures`, artifacts src/taskdagger/fixtures.hy
- Signature: run-fixture(model: Model, contract: Form, fixture: Node, resolve=import-entry, now=utc-now) -> Evidence
- Invariant: []

### f-run-pass

- Owner: `c-wash`, artifacts src/taskdagger/wash.hy, tests/adapters/wash.hy
- Signature: run-pass(record: WashRecord, call-model: Callable, options: dict|None = None) -> WashRecord
- Invariant: []

### f-s-expand

- Owner: `c-commands-suite`, artifacts src/taskdagger/commands/suite.hy, tests/adapters/commands_suite.hy
- Signature: s-expand(args, ctx) -> Result
- Invariant: []

### f-s-legacy-input

- Owner: `c-commands-suite`, artifacts src/taskdagger/commands/suite.hy, tests/adapters/commands_suite.hy
- Signature: schema-check, to-sexpr and migrate (and every --dag command) on unusable legacy input -> Result with CS007
- Invariant: []

### f-s-pack

- Owner: `c-commands-suite`, artifacts src/taskdagger/commands/suite.hy, tests/adapters/commands_suite.hy
- Signature: s-pack(args, ctx) -> Result; s-unpack(args, ctx) -> Result
- Invariant: []

### f-s-package

- Owner: `c-commands-suite`, artifacts src/taskdagger/commands/suite.hy, tests/adapters/commands_suite.hy
- Signature: s-package(args, ctx) -> Result
- Invariant: []

### f-s-render-docs

- Owner: `c-commands-suite`, artifacts src/taskdagger/commands/suite.hy, tests/adapters/commands_suite.hy
- Signature: s-render-docs(args, ctx) -> Result
- Invariant: []

### f-s-render-views

- Owner: `c-commands-suite`, artifacts src/taskdagger/commands/suite.hy, tests/adapters/commands_suite.hy
- Signature: s-render-views(args, ctx) -> Result
- Invariant: []

### f-save-record

- Owner: `c-wash`, artifacts src/taskdagger/wash.hy, tests/adapters/wash.hy
- Signature: save-record(root: str, record: WashRecord, manifest: Manifest|None = None, env: dict|None = None) -> str root-relative path
- Invariant: []

### f-save-state

- Owner: `c-store`, artifacts src/taskdagger/store.hy, tests/adapters/store.hy
- Signature: save-state(root: str, state: dict, expected-revision: int|None) -> int
- Invariant: []

### f-scaffold-aar

- Owner: `c-aar`, artifacts src/taskdagger/aar.hy, src/taskdagger/vocab/aar.tdg, tests/adapters/aar.hy
- Signature: scaffold-aar(type: str, id: str, harness: str, now=utc-now) -> str
- Invariant: []

### f-scaffold-suite

- Owner: `c-scaffold`, artifacts src/taskdagger/scaffold.hy, tests/adapters/scaffold.hy
- Signature: scaffold-suite(brief: str|dict, root: str) -> list[str] root-relative paths
- Invariant: []

### f-scan-base64

- Owner: `c-package`, artifacts src/taskdagger/package.hy, tests/adapters/package.hy
- Signature: scan-base64(name: str, data: bytes) -> list[Diagnostic]; binary data returns []
- Invariant: []

### f-scan-home-paths

- Owner: `c-package`, artifacts src/taskdagger/package.hy, tests/adapters/package.hy
- Signature: scan-home-paths(name: str, text: str) -> list[Diagnostic]
- Invariant: []

### f-scan-reserved

- Owner: `c-package`, artifacts src/taskdagger/package.hy, tests/adapters/package.hy
- Signature: scan-reserved(name: str, text: str|None, terms: dict) -> list[Diagnostic]
- Invariant: []

### f-schema-check

- Owner: `c-aliases`, artifacts src/taskdagger/aliases.hy, tests/adapters/aliases.hy
- Signature: schema-check(dag: dict, allow-conflict: bool = False) -> SchemaReport(tasks: int, with-contract-ids: tuple[int, int], contract-ready: tuple[int, int], mapped: dict[str, int], conflicts: int, diagnostics: list[Diagnostic]); pairs are (before, after)
- Invariant: []

### f-self-contained-check

- Owner: `c-workorder`, artifacts src/taskdagger/workorder.hy, tests/adapters/workorder.hy
- Signature: self-contained-check(text: str, known-ids: frozenset[str] = frozenset(), own-outputs: frozenset[str] = frozenset(), contract-ids: frozenset[str]|None = None) -> list[Diagnostic]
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

### f-split-adversarial

- Owner: `c-workorder`, artifacts src/taskdagger/workorder.hy, tests/adapters/workorder.hy
- Signature: split-adversarial(text: str) -> tuple[str, str] (implementation brief, test-authoring brief)
- Invariant: []

### f-ste-check

- Owner: `c-gloss`, artifacts src/taskdagger/gloss.hy, tests/adapters/gloss.hy
- Signature: ste-check(sentences: list[str], meanings: dict[str, list[str]]|None = None) -> list[Diagnostic]
- Invariant: []

### f-suite-handlers

- Owner: `c-commands-suite`, artifacts src/taskdagger/commands/suite.hy, tests/adapters/commands_suite.hy
- Signature: sorted(HANDLERS) of the suite module
- Invariant: []

### f-task-settings

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: task-settings(manifest: dict, task-id: str, cli: dict|None = None) -> dict, after matching task-overrides in order and then cli. Keys: readiness <- readiness, retry-max <- retry.max, wash <- wash.worker, drone <- false unless overridden, drone-provider <- drone.default-provider, drone-max-rounds <- that provider's max-rounds or nil, mode <- enforcement.per-contract[id] else enforcement.mode; task-overrides :settings use these same flat keys.
- Invariant: []

### f-terms-check

- Owner: `c-lint-terms`, artifacts src/taskdagger/lint_terms.hy
- Signature: check(model: Model, reserved: tuple[str, ...] = ('chl',)) -> list[Diagnostic]
- Invariant: []

### f-to-data

- Owner: `c-fixtures`, artifacts src/taskdagger/fixtures.hy
- Signature: to-data(x) -> Node
- Invariant: []

### f-transition

- Owner: `c-maturity`, artifacts src/taskdagger/maturity.hy
- Signature: transition(current: str, target: str, subject: str, gate-ok: bool = False, reason: str|None = None, via-promote: bool = False) -> tuple[str, list[Diagnostic]]
- Invariant: []

### f-tree-to-json

- Owner: `c-bridge`, artifacts src/taskdagger/bridge.hy, tests/adapters/bridge.hy
- Signature: tree-to-json(model: Model) -> dict
- Invariant: []

### f-unpack-tree

- Owner: `c-pack`, artifacts src/taskdagger/pack.hy, tests/adapters/pack.hy
- Signature: unpack-tree(text: str, out-dir: str) -> list[str]
- Invariant: []

### f-utc-now

- Owner: `c-fsutil`, artifacts src/taskdagger/fsutil.hy
- Signature: utc-now() -> str like 2026-12-22T03:04:47Z
- Invariant: []

### f-v2-parse-items

- Owner: `c-wash-presets`, artifacts src/taskdagger/wash_presets/__init__.hy, src/taskdagger/wash_presets/v2_wash.hy, tests/adapters/wash_presets.hy
- Signature: parse-items(text: str) -> tuple[list[tuple[str, str]], bool] (items as (tag, text), escalate)
- Invariant: []

### f-v2-stop

- Owner: `c-wash-presets`, artifacts src/taskdagger/wash_presets/__init__.hy, src/taskdagger/wash_presets/v2_wash.hy, tests/adapters/wash_presets.hy
- Signature: v2-closed(passes: tuple[Pass]) -> bool
- Invariant: []

### f-validate-aar

- Owner: `c-aar`, artifacts src/taskdagger/aar.hy, src/taskdagger/vocab/aar.tdg, tests/adapters/aar.hy
- Signature: validate-aar(texts: dict[str, str]) -> list[Diagnostic]
- Invariant: []

### f-validate-form

- Owner: `c-schema-export`, artifacts src/taskdagger/schema_export.hy, tests/adapters/schema_export.hy
- Signature: validate-form(schema: Node, node: Node) -> list[str]
- Invariant: []

### f-validate-manifest

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: validate-manifest(manifest: dict) -> list[Diagnostic]
- Invariant: []

### f-verify-claims

- Owner: `c-cite`, artifacts src/taskdagger/cite.hy, tests/adapters/cite.hy
- Signature: verify-claims(model: Model, fetch: Callable = default-fetch, cache: str|None = None, now: str|None = None) -> tuple[list[CiteResult], list[Diagnostic]]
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

### f-wash-allowed

- Owner: `c-wash`, artifacts src/taskdagger/wash.hy, tests/adapters/wash.hy
- Signature: allowed(phase: str, boundary: str, manifest: dict|None = None, task-override: bool|None = None) -> bool
- Invariant: []

### f-wash-start

- Owner: `c-wash`, artifacts src/taskdagger/wash.hy, tests/adapters/wash.hy
- Signature: start(phase: str, about: str, washer: str, slot: Slot, kind='session-sweep', existing: tuple[str] = ()) -> WashRecord
- Invariant: []

### f-work-orders

- Owner: `c-workorder`, artifacts src/taskdagger/workorder.hy, tests/adapters/workorder.hy
- Signature: work-orders(model: Model, plan: Plan, manifest: Manifest) -> dict[str, str]
- Invariant: []

### f-worker-counts

- Owner: `c-wash`, artifacts src/taskdagger/wash.hy, tests/adapters/wash.hy
- Signature: worker-counts(root: str) -> list[tuple[str, int, int, bool]]
- Invariant: []

### f-write-canonical

- Owner: `c-writer`, artifacts src/taskdagger/writer.hy
- Signature: write-canonical(node: Node) -> str
- Invariant: []

### f-write-docs

- Owner: `c-render`, artifacts src/taskdagger/render.hy, tests/adapters/render.hy
- Signature: write-docs(root: str, out-dir: str, audience: str = "human") -> list[str]; loads the suite at root, renders, writes
- Invariant: []

### f-write-pretty

- Owner: `c-writer`, artifacts src/taskdagger/writer.hy
- Signature: write-pretty(nodes: list[Node], width: int = 100) -> str: forms separated by a blank line; a list that fits in width stays on one line, otherwise head and first arg on the first line and each keyword field on its own line indented two spaces
- Invariant: []

### f-write-source

- Owner: `c-writer`, artifacts src/taskdagger/writer.hy
- Signature: write-source(node: Node) -> str
- Invariant: []

### f-write-stub

- Owner: `c-stubs`, artifacts src/taskdagger/stubs.hy, tests/adapters/stubs.hy
- Signature: write-stub(root: str, model: Model, contract-id: str, language: str = 'python', manifest: Manifest|None = None) -> str|None root-relative path, None when the policy skipped it
- Invariant: []

### f-write-views

- Owner: `c-derive`, artifacts src/taskdagger/derive.hy, tests/adapters/derive.hy
- Signature: write-views(root: str) -> list[str]
- Invariant: []

### f-write-work-order

- Owner: `c-workorder`, artifacts src/taskdagger/workorder.hy, tests/adapters/workorder.hy
- Signature: write-work-order(root: str, task-id: str, text: str) -> str root-relative path
- Invariant: []

### i-t0

- Owner: `i-t0`, artifacts tests/t0/test_integration.py
- Signature: (no signature)
- Invariant: Runs against the real files, not fixtures.


## Fixtures
Every fixture must pass.

Contract `f-main`:
```lisp
(fixture "help lists commands" :input (:argv ("--help")) :expected-output (:exit 0 :contains ("ready" "freeze-contract" "record-evidence")) :notes "adapter returns :contains as the listed words found in the stdout text")
(fixture "ready as sexp" :input (:argv ("ready" "--sexp" "--suite" "tests/data/t5/mini")) :expected-output (:exit 0 :out (:data ("c-a") :diagnostics () :exit 0)) :notes "tests/data/t5/mini: suite header; why w1; what t1 :for (w1); phase p0; project c-p :ordering (sequence t0 tz); module t0 :hierarchy (contains c-a c-b c-c i-t0) :ordering (sequence c-a (par c-b c-c) i-t0); module tz (c-d, i-tz) keeps the project in the size band (L415); c-a, c-b, c-c, c-d build tasks with distinct test paths and artifacts, one passing and one error fixture each (L405), c-b c-c c-d :readiness sequential so ready gives (c-a); i-t0, i-tz integration tasks; scenarios, walkthrough, open question, term, prior art, convention, why-not and decision forms so the suite lints clean (L5xx); (records :dir \"records\"); records/evidence/c-a.tdg a passing Evidence record, a run record under the records dir; expansion output under the default expanded/; no state yet (ready reads a fresh state without writing)")
(fixture "unknown command" :input (:argv ("frobnicate" "--sexp" "--suite" "tests/data/t5/mini")) :expected-output (:exit 2 :out (:data nil :diagnostics ((:code "CL001" :message "unknown command frobnicate" :severity "error" :subject "frobnicate")) :exit 2)))
(fixture "missing suite" :input (:argv ("status" "--sexp" "--suite" "tests/data/t5/absent")) :expected-output (:exit 1 :out (:data nil :diagnostics ((:code "CL002" :message "suite root not found" :severity "error" :subject "tests/data/t5/absent")) :exit 1)))
(fixture "unusable legacy dag" :input (:argv ("ready" "--sexp" "--dag" "tests/data/t5/legacy/bad.json")) :expected-output (:exit 1 :out (:data nil :diagnostics ((:code "CS007" :message "legacy input unusable: tests/data/t5/legacy/bad.json: Expecting value: line 2 column 1 (char 12)" :severity "error" :subject "tests/data/t5/legacy/bad.json")) :exit 1)) :notes "tests/data/t5/legacy/bad.json holds the one line {\"tasks\": [ (invalid JSON)")
(fixture "argv not a list" :input (:argv "ready") :expected-error TypeError)
```

Contract `f-make-ctx`:
```lisp
(fixture "dag beats env" :input (:argv ("--dag" "tests/data/t5/legacy/dag.json") :env (:TASKDAGGER_FILE "other.json")) :expected-output (:dag "tests/data/t5/legacy/dag.json" :diagnostics ()))
(fixture "env used when no flag" :input (:argv () :env (:TASKDAGGER_FILE "tests/data/t5/legacy/dag.json")) :expected-output (:dag "tests/data/t5/legacy/dag.json" :diagnostics ()))
(fixture "missing dag file" :input (:argv ("--dag" "tests/data/t5/legacy/none.json") :env ()) :expected-output (:dag "tests/data/t5/legacy/none.json" :diagnostics ("CL003")))
(fixture "design root from the project folder" :input (:argv () :env () :cwd ".") :expected-output (:dag nil :diagnostics () :root "design") :notes "the package root holds design/suite.tdg (dc-fix6-D S3)")
(fixture "suite root in the working directory" :input (:argv () :env () :cwd "tests/data/t5/mini") :expected-output (:dag nil :diagnostics () :root "."))
(fixture "legacy run root beside the dag" :input (:argv ("--dag" "tests/data/t5/legacy/dag.json") :env () :cwd ".") :expected-output (:dag "tests/data/t5/legacy/dag.json" :diagnostics () :root "tests/data/t5/legacy/dag-progress"))
(fixture "env not a dict" :input (:argv () :env "x") :expected-error TypeError)
```

Contract `f-archive-paths`:
```lisp
(fixture "order and dedupe" :input (:root "r" :flags ("a" "b") :env (:TASKDAGGER_ARCHIVE "b:c")) :expected-output ("a" "b" "c" "r/.taskdagger/contract-archive") :notes "os.pathsep is ':' on the test platform")
(fixture "default only" :input (:root "r" :flags () :env ()) :expected-output ("r/.taskdagger/contract-archive"))
(fixture "flags not a list" :input (:root "r" :flags "a" :env ()) :expected-error TypeError)
```

Contract `f-emit`:
```lisp
(fixture "error raises exit" :input (:exit 0 :data nil :diags (("L001" "error")) :out false) :expected-output (:exit 1 :text "" :err "-: error L001: m\n") :notes "adapter gives every diagnostic message m and no pos")
(fixture "warnings keep zero" :input (:exit 0 :data nil :diags (("L010" "warning")) :out false) :expected-output (:exit 0 :text "" :err "-: warning L010: m\n"))
(fixture "result not a Result" :input (:raw 5) :expected-error TypeError)
```

## Semantic Conventions
- `cv-time` (timezone): Timestamps are UTC ISO 8601 with a Z suffix.
- `cv-encoding` (encoding): All text is UTF-8; canonical forms end without a trailing newline.
- `cv-index` (index-base): Line and column numbers are 1-based.
- `cv-records` (other): ROOT/.taskdagger in any contract means RECORDS, the directory the root's (records :dir ...) names, default .taskdagger (resolved from the root by records-dir). Records are id-keyed s-expression files written by the tool, never authored and never JSON.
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
Test path: tests/t5/test_cli.py
- Tests are part of this task, not a follow-up: the task is not done until they pass. They cover only this task's own artifacts (src/taskdagger/cli.hy, src/taskdagger/__main__.py, scripts/taskdagger-cli.py, src/taskdagger/commands/purposes.hy, tests/adapters/cli.hy, tests/data/t5/make_minis.py).
- Test scope: assert over your own artifacts only. Do not scan directories other tasks will write into: a test that asserts the exact contents of a shared directory fails the moment a later task adds a file. Where you own a repo-wide invariant (a layout contract), assert the invariant (superset, boundary), not a snapshot of current contents.
- The contract fixtures are the floor of your test suite, not the ceiling: beyond them, write unit tests for internal correctness, meaning state transitions, side effects, sub-component interactions and semantic alignment with the conventions.
- Prefer tests that set up a realistic condition with exactly one provably correct outcome, so any deviation, from any failure mode anticipated or not, registers as a failure: one correct alignment state, infinitely many detectable wrongs. Avoid tests that only check whether one specific thing went wrong one specific way.

## Write Safety
- Write existing files atomically: write a temporary file, then rename it.
- If write, swap and cleanup fit in one tool call, write atomically everywhere. If the swap needs a separate call, use atomic writes strategically: every tool call re-sends your whole context, so a separate swap roughly doubles the write's token cost; weigh your token, quota and context situation first.
- For a very large write that quota or tokens could cut off midway, split it into several smaller appends or parts, so an interruption loses one part, not the whole operation.

## Chunk Context
- Chunk: `c-t5-commands`
- Members: `c-cli`, `c-commands-common`, `c-commands-contract`, `c-commands-exec`, `c-commands-query`, `c-commands-suite`
- Boundary contracts: none
- Cross-chunk stubs consumed: none
- Verification task: none

## Files
This order is generated from the tree alone, so it lists no file: read each artifact before you change it.

## Spec Citations
- wt-cli
  text: Expose every capability as a command with --sexp output (one canonical s-expression), one dispatcher, and modules that stay importable.
  why chain: wt-cli -> w-agent-first
- w-agent-first
  text: Almost every file this system reads or writes is read by an agent, not a person. Formats are built for exact parsing and low token cost; human-facing documents are generated from them.
  type 0 source: type 0 saved memory (stated)
  type 0 quote: "Formats agents read/write optimized for token efficiency and AI ergonomics, not humans"
- cv-build-paths
  why: w-portable (no home paths); one creator per test data path keeps ownership single, and later tasks read it.
  rule: Paths are relative to the project folder that holds the suite root and the package. Test data lives under tests/data/tN/ (N the tier) and is created by the first task whose fixtures name it. No file contains an absolute or home path.
- cv-records
  why: w-one-source and wt-tree: one records dir that the root names keeps every run record reachable from the root (dc-redo-tree).
  rule: ROOT/.taskdagger in any contract means RECORDS, the directory the root's (records :dir ...) names, default .taskdagger (resolved from the root by records-dir). Records are id-keyed s-expression files written by the tool, never authored and never JSON.
- dc-aimpack
  chose: minimal-mime-pack
  why: pack-suite writes a multipart/mixed MIME text, one text/plain part per file with name, sha256, timestamp and author headers, readable by munpack.
- dc-cite-freshness
  chose: always-refetch
  why: cite-verify fetches every url each run when a fetcher is available; the cache only supplies the last known text and verdict when the fetch fails, reported as unreachable with that detail.
- dc-diag-multiset
  chose: diagnostics-as-multisets
  why: When a fixture's expected output is a list made only of Diagnostic forms, the runner compares it with the actual list as sorted multisets.
- dc-fix6-A
  chose: maturity-in-record-and-runnable-tree
  why: Fix round 6, group A (build/review/r6a.md all findings, r6d blocker 1, r6c-5, r6c-7; shared decisions S1, S2, S5 of the fix6 brief, executor). Contracts are compiled from the one tree and locked to it (wt-expand, 09:48), so their gate outcomes live in the freeze record the gate writes, and the record holds the whole expanded contract's digest; the tree's predicates and citations are code and run (09:41); conventions trace to a type 0 or need node (10:21).
- dc-fix6-D
  chose: cli-runs-from-the-project-folder
  why: Fix round 6, group D (reviews r6d; brief shared decision S3): the CLI runs from the project directory, finds the root at ./design/suite.tdg else ./suite.tdg, and resolves path arguments against the working directory; only tree-internal defaults are root-relative (dc-suite-root keeps the design folder as the root). The rest closes the end-to-end journey r6d walked: a legacy dag.json reaches a build, lint refuses what every command refuses, evidence is checked against its subject, and pack carries the run records.
- dc-fix6-b
  chose: plan-state-and-work-orders-follow-the-tree
  why: Fix round 6, group B (reviews r6b-1 to r6b-10, executor brief fix6). Each item restores what the contract or type 0's rulings already said: the lifecycle closes on the project's own design, work-order prose comes from tree nodes (2026-12-23 09:48 and 09:52), paths and settings come from the project folder, the root's records dir and the project's manifest, and the why reaches the worker.
- dc-fix6-c
  chose: fix-round-6-group-c
  why: Fix round 6, group C (build/review/r6c.md, r6d.md; executor brief shared decisions S4 and S6). Each item restores a rule of type 0 or of v2 that the build had dropped or contradicted, or makes a safeguard check what its ruling says.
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
- dc-multiedit-python
  chose: keep-python
  why: multiedit stays a single Python file, extended with its new features and tests.
- dc-prose-view
  chose: prose-is-rendered-view
  why: design/prose/ is the render-docs output of the whole suite, declared on the root as a docs view and checked byte for byte by c-derive check-views. Hand edits are overwritten. The earlier hand-written view is replaced by the rendering.
  type 0 source: claude.ai chat 94999792 (Spec linter for citation verification) t52, 2026-10-21
  type 0 quote: "extractive generators that generate human facing dcs from the IR"
- dc-redo-core
  chose: executable-homoiconic-core
  why: Renegotiated 2026-12-23 on type 0's rulings (frozen, broken, re-frozen): 09:41 'THE POINT IS HOMOICONICITY', 09:43 'IT FUCKING CUT MACROS?!', 09:48 contracts 'COMPILE DIRECTLY TO FUCKING CONTRACTS', 09:52 human docs generated from the spec, 09:38 wash as a hot-swappable plugin and 'why wouldn't it be sexpr?'. (1) The tree is Hy code. The base language (vocab files plus c-base macros and runtime) is the only tool-side part; project forms are (macro NAME (PARAM ...) BODY) definitions in the tree, reached from the root. (2) Pipeline (c-expand): load by walking from the root, collect macros, macro-expand every reached form to base forms, and compile every contract with fixtures, fixture stub, work-order section and generated doc from the expansion into the expansion dir; nothing there is hand-written. (3) Identity: canonical serializer plus SHA-256 over expanded output only; the freeze hashes expanded output; c-lint-expansion (L601-L604) fails when output differs from re-expansion. (4) Never-eval reversed: hn-eval becomes hn-inert-specs, xn-exec-dags removed, dc-hy and dc-vocab-data rewritten; citations evaluate to verdicts, glosses to sentences, (check ...) predicates run. Hy reads and evaluates; the in-house reader stays as the dual check of canonical text and the user-selectable reader (dc-reader-choice), because type 0 asked for the choice and a token comparison, and a second reader catches grammar drift; it never decides evaluation. (5) Migration: taskdagger's own design/contracts/*.tdg stay the interim source until c-expand is built; unit m-contracts-to-source then moves them to design/modules/ as macro calls with design/macros.tdg, and design/contracts/ becomes generated, checked output. (6) Wash is a slot (c-wash): prompt, program, skill, preset or none, chosen by manifest wash.slot; presets v2-wash (type 0's v2 prompt with its own two-empty-passes rule, in preset code only) and none (c-wash-presets); the core holds no stop criterion; the washing machine stays shelved. (7) Generated docs only: README, walkthrough, scenarios, prose view, plan summary, status and summary docs come from gloss and template nodes; t44.3 'plain prose or generated or both' narrows to generated only. (8) JSON finished: multiedit edit input, --sexp CLI output, evidence files, cite cache and schema export are s-expressions; dag.json stays an import/export format through the bridge. (9) Out-of-scope recheck: F-out-12 (log sink), F-out-15, F-out-20, F-out-21, F-out-35 back in scope; verdicts in build/review/audit-revisions-and-sessions.md. Interpretations (base macro per base head, form-of constructors, expansion dir default, cycle detection with no depth number, slot syntax, preset option names) are the executor's.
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
- dc-reneg-build7
  chose: one-work-order-format
  why: Build conventions apply to the project contract, so every work order carries them, as v2's applies_to "*" did. Executor decision 2026-12-24: there is one work-order format, the product's own generator (c-workorder generate-work-order and work-orders), because taskdagger builds itself with its own output (dc-dogfood, type 0) and an interim tool's format must not outlive its job. Compared section by section with v2's work-order template (cbtdag references/work_order_template.md, type 0's design) and with tools/workorder.py's output, the generator lacked acceptance criteria with how to verify, the mode, the required modules' function signatures, the build conventions, the owned and shared paths, v2's testing, write-safety, wash and worker-protocol text, cross-chunk stubs, the warm-start suggestion and the docs tasks' source material; all are added, generated from the tree. The work-orders :outputs row loses :interim, so expand writes build/workorders and the expansion lint checks it.
- dc-reneg-r4
  chose: lint-fixture-kinds-shared-by-gate
  why: Renegotiated 2026-12-22 after independent review r4 (build/review/r4.md; frozen, broken, re-frozen; errata in build/errata.md). One fixture-kinds definition in c-lint-contract, reused by c-freeze-fields check-preconditions: :expected-error or a Diagnostic or :severity error|warning in :expected-output is an error fixture, other :expected-output is an output fixture, fixture-file is both, and a checker whose cases all report diagnostics (two or more, one an :expected-output) has both. L304 scans every string at any depth of a form's fields except :fixtures, skipping quoted mentions, so contracts that document the reserved word still pass their own lint (r4-1). L101-L103 subjects name the vocab field (:hierarchy, :ordering, :references; r4-4). L408 checks each contract's ordering on its own (r4-5). Every t2-lint check and lint raise TypeError on a non-Model (r4-3).
- dc-reneg-review
  chose: tree-is-maturity-source-with-freeze-ledger
  why: Renegotiated 2026-12-22 after independent review (build/review/r1.md, r2.md, r3.md, r3-e2e.md; frozen, broken, re-frozen; errata in build/errata.md; work split in build/review/fix-plan.md). The .tdg tree is the one source of contract maturity: freeze-contract, break-contract and promote-contract rewrite the :maturity token (c-commands-common set-maturity); the freeze hash lives in a freeze ledger ROOT/.taskdagger/freezes.json (c-store), outside run state, so init --force keeps freezes. State follows the plan through a c-state sync event (add new tasks and chunks, drop idle removed ones, keep active ones with S027, contract view from tree plus ledger, an edited frozen contract becomes broken); every handler that loads state syncs in memory first. record-evidence records task and chunk evidence, so chunk-verify can pass; report-done stores its Evidence and refuses a failing one; completion-report is complete only with every chunk verified. verify-hashes and verify-state detect frozen-contract edits (CC008). Legacy reads normalise with allow-conflict, so U001 is a warning and data is returned; the bridge round-trips dependencies, contracts, fixtures, maturity and kind. One AAR directory .taskdagger/aar; aar-validate rejects TODO placeholders. Scaffold writes design/ with stub scenarios and an open question and lints with zero errors; the brief format and the :review freeze requirement are documented (d-design-phase, d-orchestrator). Writer refuses unreadable Sym/Kw text (W002); v2 hashing counts string invariants. Manual block sets blocked-by; archive evidence matches the contract; work orders carry referenced contracts. i-t5-surface gains the documented-lifecycle case: per-unit fixtures missed user-journey gaps.
- dc-settings
  chose: dotted-settings-from-c-manifest
  why: Settings are read only through c-manifest get-setting(manifest, 'a.b'); keys: readiness, enforcement.mode (spec-only|validated|enforced, default validated), enforcement.chunk-gate (default contract), enforcement.start-on-observed (default false), quality.threshold (int 0..100, default 50, from v2's 0.5).
- dc-short-hash
  chose: sixteen-hex-everywhere
  why: Displayed and recorded short hashes are the first 16 hex of SHA-256; comparisons against a short hash compare that prefix.
- dc-suite-root
  chose: design-folder-is-root
  why: This suite's root is taskdagger/design; the inventory lives in design/inventory so local cites resolve inside the root.
- dc-t2c-dragonglass
  chose: vendor-frozen-29-test-in-t4
  why: The 29 frozen Dragonglass contracts are vendored verbatim as tests/data/t4/dragonglass/frozen-contracts.json with PROVENANCE.md. i-t4-legacy imports them via c-bridge and runs the freeze checks with no evidence and no registry, expecting no error-severity freeze codes. i-t2-contracts keeps the same regression on taskdagger's own design/ contracts.
- dc-tier-direction
  chose: inject-upward-dependencies
  why: A lower tier never imports a higher one. Converters, settings and clocks are passed in as parameters; the CLI wires them.
- dc-wash-v2
  chose: restore-v2-wash-prompt
  why: The wash doc is type 0's v2 wash prompt, restored; the washing machine stays shelved; the stop criterion stays out of the shipped skill and out of anything an agent reads. Executor decision taken from type 0's rulings (t-wash-v2-prompt: 'I don't wanna change anything about the wash in this repo'; r-wash-19: 'put the washing machine on ice'); the prose restore is a later step.
- r-wash-6
  text: A, stuff you actually found: real findings, things actually wrong. A made-up finding is worse than useless: it sends the next pass chasing a ghost. If you cannot name what breaks and where, it is not an A.
- r-wash-7
  text: B, stuff you looked at and ruled out: an actual decision, you looked and concluded no. Recording it means nobody chases it twice, and it shows the sweep really ran.
- r-work-order-template-12
  text: Write existing files atomically: write a temporary file, then rename it.
- r-work-order-template-16
  text: Worker wash: passing tests is not finished; sort into A, B, C; stay inside your own patch; a hunch about anything beyond it is a C.
- r-work-order-template-6
  text: Where a convention and a contract in the work order disagree, the contract governs, and the disagreement is a defect in one of them: report stuck rather than resolving it yourself, because a silent resolution hides the defect until integration.
- r-work-order-template-9
  text: Test scope: assert over your own artifacts only. Do not scan directories other tasks will write into: a test that asserts the exact contents of a shared directory fails the moment a later task adds a file. Where you own a repo-wide invariant (a layout contract), assert the invariant (superset, boundary), not a snapshot of current contents.
- t-design-phase
  doc: Skill doc skill/references/design-phase.md, generated (dc-redo-rules).
- t-skill
  doc: Skill doc skill/SKILL.md, generated (dc-redo-rules).
- t-wash-v2-prompt
  doc: The v2-wash preset prompt, verbatim.
  type 0 source: cbtdag v2 wash reference doc; session cbtdag skill packaging setup, 2026-08-02
  type 0 quote: "I don't wanna change anything about the wash in this repo (it's great as it is)"
- t-work-order
  doc: The worker-facing wording of every work order (c-workorder), generated into the package so any project's orders use it (dc-fix6-b). Each ## section is a work-order section; each ### heading names one slot the generator fills; {name} marks a value the generator puts in.
- t0-composability
  text: Composability is structural, not cosmetic: single responsibility, independently testable, dependencies injected, state separate from computation, helpers extractable. The contract is the complexity budget.
  type 0 source: claude.ai chat aad05add (Python LSP integration) 2026-10-26, via the Taskdagger Revisions artifact
  type 0 quote: "rock solid clean code which is endlessly reusable"
- t0-no-comment-meaning
  text: In s-expression files, never store semantic content in ; comments: that shatters homoiconicity. All meaning lives in the tree as data. A comment may only be a bare section label.
  type 0 source: type 0 saved memory, code-style, [stated] line (memory paraphrase, not a chat turn)
  type 0 quote: "In s-expression files, never store semantic content in ';' comments: that shatters homoiconicity. All meaning lives in the tree as data."
- t0-unsure-c
  text: C, stuff you could not settle, and anything else worth recording. Unsure goes in C, never in B and never on the floor: C is the queue for a fresh agent, a stronger model or a human.
  type 0 source: session cbtdag skill packaging setup, 2026-08-02 05:25
  type 0 quote: "unsure should go in C not B"
- wt-aar
  text: Validate after-action reports and compile their findings into checks that run before the next wash.
  why chain: wt-aar -> w-learn
- w-learn
  text: A fix without a safeguard against its next occurrence is half a fix. Each failure is recorded and, where it can be, compiled into a check that runs before the next gate.
- wt-archive
  text: Store fulfilled contracts by hash with their evidence and look them up with exact, convention-mismatch, partial and near-miss verdicts.
  why chain: wt-archive -> w-durable
- w-durable
  text: A contract outlives every implementation written for it. Fulfilled contracts are the durable unit of value: they can be cached, replayed and reused across projects, while implementations are disposable proofs that the contract can be met.
  type 0 source: claude.ai chat aad05add (Python LSP integration), 2026-10-26 t42, Taskdagger Revisions artifact section 1
  type 0 quote: "rock solid clean code which is endlessly reusable and easily debuggable would more than offset the contract size"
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
- wt-bridge
  text: Map legacy dag.json and contracts losslessly to and from the tree, normalising field aliases and the orchestrator contract shape, and migrate tdag DAGs.
  why chain: wt-bridge -> w-portable -> w-durable
- w-portable
  text: Work must be movable and reusable anywhere: no hard-coded home paths, every unit self-contained, every dependency declared.
  type 0 source: type 0 saved memory (stated)
  type 0 quote: "Portability always: no hardcoded home paths, self-contained units"
- wt-cite
  text: Check that every claim's quote appears verbatim at its url or local file, with cached verdicts and an explicit verdict for sites that refuse scripts. A citation is a function call: evaluating it runs its own check.
  why chain: wt-cite -> w-checkable
- wt-contracts
  text: Move contracts through observed, provisional, frozen and broken by legal transitions only; refuse to freeze a contract that fails the freeze gate, and explain each failure; promote observed contracts by fixtures or recorded ratification.
  why chain: wt-contracts -> w-parallel -> w-proof -> w-durable
- w-parallel
  text: Work that depends on other work should still start as soon as the interface between them is agreed. Freezing the contract, not finishing the upstream code, is what makes a task ready, so chains of dependent work become pools of parallel work.
- w-proof
  text: A part is done when evidence shows it does what its contract says, not when its author says so. Every part is proven against its fixtures in isolation, and composition is proven again at each chunk and tier boundary.
- wt-docs
  text: Generate every human-facing document (README, walkthrough, scenarios, prose view, plan summary, status and summary docs) and diagram view by expanding gloss and template nodes of the tree; readable prose comes from nowhere else; detect stale or hand-edited output byte for byte.
  why chain: wt-docs -> w-agent-first -> w-one-source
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
- wt-manifest
  text: Load and validate manifests with defaults, profiles and an override order; expose enforcement mode, limits, human gates and providers.
  why chain: wt-manifest -> w-portable -> w-proof
- wt-model
  text: Load a suite into one typed tree with a single id namespace, collecting every error with its file, line and column instead of stopping at the first.
  why chain: wt-model -> w-checkable -> w-one-source
- wt-multiedit
  text: Read and edit many files in one call with atomic validate-then-apply, file operations, dry-run diffs and hash drift reports; edit requests are s-expressions.
  why chain: wt-multiedit -> w-agent-first
- wt-package
  text: Build the installable skill bundle, refusing reserved terms, binary payloads and hard-coded home paths.
  why chain: wt-package -> w-portable
- wt-read
  text: Read .tdg files into position-tagged nodes under one grammar both an in-house reader and Hy's reader accept, and write any node back in canonical form whose SHA-256 is its identity. Reading never decides whether a form may be evaluated: every form is code that Hy can evaluate and macro-expand.
  why chain: wt-read -> w-one-source -> w-agent-first -> w-checkable
- wt-ready
  text: Compute which tasks may start under parallel, sequential or hybrid readiness and the contract, stub or verified chunk gate.
  why chain: wt-ready -> w-parallel
- wt-scaffold
  text: Start a new suite from an intent brief: header, mission skeleton and empty spec files that already lint.
  why chain: wt-scaffold -> w-design-first
- wt-schema
  text: Export the vocabulary as s-expression schema forms, plus the legacy dag.json shape as data.
  why chain: wt-schema -> w-agent-first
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
- wt-stubs
  text: Generate stubs from a frozen contract's signature and fixtures so consumers can build before the provider exists.
  why chain: wt-stubs -> w-parallel
- wt-tree
  text: Hold a suite as one tree reached from one root form: load it by walking from the root, report any file the root does not reach, pack the whole tree into one literal s-expression file and unpack it back, render every human-facing view from it, and keep run records as id-keyed s-expressions the root points to.
  why chain: wt-tree -> w-one-source -> w-why-survives -> w-agent-first
  type 0 source: cbtdag session Session handoff setup, 2026-09-08
  type 0 quote: "writing multiple versions of the data is stupid, it should be one conceptual object which can be traversed"
- wt-vocab
  text: Define the base language: every base form, its positional arguments and its typed fields, shipped with the tool, with a base macro per form; check any node against a type. Project forms are macro definitions in the tree.
  why chain: wt-vocab -> w-checkable -> w-one-source
- wt-wash
  text: Run and record context washes at gate boundaries through a hot-swappable slot the manifest selects (a prompt, code that generates and runs prompts, a skill, a shipped preset, or nothing); the core records passes and holds no stop criterion; each preset carries its own.
  why chain: wt-wash -> w-surface
- wt-workorder
  text: Generate one self-contained work order per task holding only its contract, the contracts it depends on, fixtures, conventions, relevant how-nots, composability requirements, its test path and cited spec nodes.
  why chain: wt-workorder -> w-isolation -> w-learn
- wk-01
  text: The example project is a two-module greeter: one module formats a name, the other prints a greeting. The agent reads the skill doc (t-skill), sees it is in phase 0, and runs 'taskdagger scaffold brief.tdg greeter/'. The command refuses a non-empty directory and writes suite.tdg, mission.tdg with the brief and one draft why per success criterion, and spec.tdg with phases.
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
- wk-07
  text: 'taskdagger work-order f-print-greeting' emits a self-contained brief: its contract, the f-format-name contract it depends on, both fixtures, the how-not on concatenation, the composability requirements and the test path tests/test_print.py. The self-containment check finds no skill paths.
- wk-08
  text: Fixture runs are recorded as evidence. verify-chunk on c-format succeeds only after the chunk verification evidence S006 requires exists; archive-save stores f-format-name by hash with its evidence, and a later project's lookup returns hit.
- wk-09
  text: render-docs writes Markdown for mission, spec, contracts and glossary with each gloss rendered as one controlled-English sentence; check-docs is clean; cite-verify confirms the one claim's quote in its local file; schema-export writes the JSON Schema.
- wk-10
  text: At the build gate the agent runs a wash scoped to build through the manifest's wash slot; the slot, not the core, decides when it is done. The completion after-action report validates, and its one finding with a detector becomes a check for the next project's pre-wash pass.
- wk-11
  text: A colleague's v2 dag.json for a third module is loaded with --dag; aliases are normalised, and tree-to-json gives back byte-identical canonical JSON.
- wk-12
  text: Every step above was one 'taskdagger' command with --sexp output. Finally 'taskdagger package --check' builds the skill bundle, refusing reserved terms and home paths, and multiedit applied the last batch of doc edits in one call with a dry-run diff first.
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
- sc-claim-rot
  text: A cited page changes its wording after the spec was written. cite-verify refetches the page on every run (dc-cite-freshness) and reports a mismatch on the refreshed fetch instead of trusting the cached ok, and a site that answers a script with a bot page is reported as blocked, not as a mismatch.
- sc-gate-wash
  text: At the end of design the agent runs a wash scoped to the design phase. The manifest's wash slot supplies the wash (the default preset, a user's own prompt or program, a skill, or none); the core puts the scope first in every prompt and records each pass, and only the slot decides when the wash is done; findings that keep recurring become after-action checks rather than prompt text.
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

