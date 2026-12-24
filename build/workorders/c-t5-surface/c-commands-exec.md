# Work Order: c-commands-exec

Generated: suite 63a295f467619c3b

## Contract Hash
Full: 7e39d3f49ae39724d31107f6c3a1631062b7048fbca127d9b311b0a385c86f4f
Short: 7e39d3f49ae39724
Archive: not consulted; build from scratch.

## Task
- ID: `c-commands-exec`
- Kind: build
- Description: Handlers that move execution state, and the work-order and plan commands.
- Artifacts: src/taskdagger/commands/exec.hy, tests/adapters/commands_exec.hy
- Yours to create or modify: src/taskdagger/commands/exec.hy, tests/adapters/commands_exec.hy, tests/t5/test_commands_exec.py
- Shared, read only (an earlier task creates them; if one is absent when you need it, report STUCK): tests/data/t5/mini-built, tests/data/t5/mini
- Chunk: `c-t5-commands`

## Acceptance Criteria
Run every command from the project folder, the folder that holds design/.
1. Every fixture passes: `taskdagger --suite design contract-validate ID` reports every fixture ok for each of f-exec-handlers, f-e-record-evidence, f-e-report-done, f-e-complete.
2. The tests at tests/t5/test_commands_exec.py pass, run with the test command the Semantic Conventions give; they include every fixture above plus tests of your own.
3. You do not edit design/: `taskdagger --suite design expand --check` and `taskdagger --suite design lint` still report no errors.
4. Your code uses only the contracts listed under Dependency Contracts and Referenced Contracts, the standard library and what the Semantic Conventions allow.
5. You create or modify only the paths listed as yours under Task.

## Mode
validated: every fixture of the contracts above must pass before you report done.

## Contract
Frozen. Implement exactly these; they are the whole specification.

```lisp
(contract c-commands-exec
  :level module
  :maturity frozen
  :for (wt-cli wt-state wt-workorder)
  :covers ("F-cli-05" "F-cli-09")
  :interface (interface
               :description "Handlers that move execution state, and the work-order and plan commands."
               :signature "HANDLERS: dict[str, Handler]"
               :invariants ("record-evidence (--task ID | --chunk ID) --check N --evidence FILE [--kind K] -> e-record-evidence: FILE is an Evidence s-expression record (evidence :check N :ok B :detail S) (no JSON); its ok and detail go into one record-evidence event. This is how chunk-verify gets checks 1..7." "Evidence files are run records: they live under the suite's records dir (c-tree records-dir; for example RECORDS/evidence/), never among spec files, so c-tree never reports them as orphans (M010). FILE is a path argument, relative to the working directory (c-commands-common arg-path; dc-fix6-D S3)."
                             "report-done reads the Evidence file, refuses one that is not an Evidence record (CE006) or whose ok is false (CE007), and stores it with the report (c-state report-done with evidence), so the completion report counts it."
                             "Evidence is about its subject (dc-fix6-D, r6d-9): report-done refuses a record whose :contract is absent or names another contract than the task (CE008); record-evidence refuses one whose :contract, when present, is not the task or chunk named, or whose :check differs from --check (CE008)."
                             "init on an existing state without --force is CE002; init --force rebuilds run state from the plan and the contract view (maturity and hashes from the freeze record), so freezes are never lost; sync -> e-sync applies a c-state sync event and saves, and every handler that loads state syncs in memory first (load-world)."
                             "A handler may apply several events in order and save once; chunk-start on a chunk that is already building or later prints that and changes nothing."
                             "verify-state adds freeze-drift (CC008, CC009) and S028 against the contract view."
                             "New codes: CE006 evidence file is not an Evidence record, CE007 evidence reports failure, CE008 evidence is for another contract, chunk or check."
                             "Command -> handler (owning call): plan -> e-plan (c-plan derive-plan, c-plan-check check-plan); init [--mode M] [--force] -> e-init (c-state new-state, c-store save-state; refuses an existing state without --force: CE002); start ID -> e-start; report-done ID --evidence FILE -> e-report-done (records the worker's done report with its Evidence file; CE004 when the file is missing); complete ID [MSG] -> e-complete (c-state refuses completion without a prior report-done: S005); fail ID ERROR -> e-fail; skip ID [--reason R] -> e-skip; force-retry ID -> e-force-retry (resets attempts of a failed task, recorded); note ID TEXT -> e-note; verify-state -> e-verify-state (c-state verify-state)."
                             "chunk-start ID -> e-chunk-start; chunk-verify, verify-chunk ID -> e-chunk-verify; chunk-fail, fail-chunk ID REASON -> e-chunk-fail; expose-outputs ID -> e-expose-outputs; restart-chunk ID -> e-restart-chunk (failed chunk back to pending, members reset, recorded)."
                             "work-order ID [--out F] -> e-work-order (c-workorder generate plus self-containment lint with the model's contract ids as the ids that need a definition section; the template is c-derive template-text(model, 't-work-order'), the shipped one when the root holds none; output is the work order text, or with --out the path written (write-arg, CS002 when it escapes the working directory) and nothing else)."
                             "Every mutation is one c-state apply-event on the loaded state, saved with c-store save-state; c-state diagnostics pass through unchanged."
                             "Diagnostic codes: CE001 unknown task or chunk, CE002 state exists (use --force), CE003 no state (run init), CE004 evidence file missing, CE005 state changed underneath.")
               :side-effects (reads-files writes-files))
  :hierarchy (contains f-exec-handlers f-e-record-evidence f-e-report-done f-e-complete)
  :task (task
          :kind build
          :test-path "tests/t5/test_commands_exec.py"
          :artifacts ("src/taskdagger/commands/exec.hy" "tests/adapters/commands_exec.hy")))
(contract f-exec-handlers
  :level function
  :maturity frozen
  :for (wt-cli)
  :interface (interface
               :signature "sorted(HANDLERS) of the exec module"
               :side-effects (none)
               :entry "tests.adapters.commands_exec:handler-names")
  :fixtures ((fixture "exec names" :input (:module "exec") :expected-output ("chunk-fail" "chunk-start" "chunk-verify" "complete" "expose-outputs" "fail" "fail-chunk" "force-retry" "init" "note" "plan" "record-evidence" "report-done" "restart-chunk" "skip" "start" "sync" "verify-chunk" "verify-state" "work-order")) (fixture "unknown module"
                                                                                                                                                                                                                                                                                                                               :input (:module "nope")
                                                                                                                                                                                                                                                                                                                               :expected-error ModuleNotFoundError)))
(contract f-e-record-evidence
  :level function
  :maturity frozen
  :for (wt-state)
  :interface (interface
               :signature "e-record-evidence(args, ctx) -> Result"
               :side-effects (writes-files)
               :entry "tests.adapters.commands_exec:run-cli-script"
               :description "same adapter as f-e-complete")
  :fixtures ((fixture "chunk verifies after seven checks" :input (:suite "tests/data/t5/mini-built" :steps (("record-evidence" "--chunk" "t0" "--check" "1" "--evidence" "records/evidence/chunk-ok.tdg") ("record-evidence" "--chunk" "t0" "--check" "2" "--evidence" "records/evidence/chunk-ok.tdg") ("record-evidence" "--chunk" "t0" "--check" "3" "--evidence" "records/evidence/chunk-ok.tdg") ("record-evidence" "--chunk" "t0" "--check" "4" "--evidence" "records/evidence/chunk-ok.tdg") ("record-evidence" "--chunk" "t0" "--check" "5" "--evidence" "records/evidence/chunk-ok.tdg") ("record-evidence" "--chunk" "t0" "--check" "6" "--evidence" "records/evidence/chunk-ok.tdg") ("record-evidence" "--chunk" "t0" "--check" "7" "--evidence" "records/evidence/chunk-ok.tdg") ("chunk-verify" "t0"))) :expected-output (:exit 0 :codes ()) :notes "mini-built: mini whose state has every member of chunk t0 completed with evidence, chunk t0 verifying, boundary contracts frozen") (fixture "chunk without evidence"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                        :input (:suite "tests/data/t5/mini-built"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                 :steps (("chunk-verify" "t0")))
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                        :expected-output (:exit 1
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                           :codes ("S006")))
              (fixture "evidence for another subject refused"
                :input (:suite "tests/data/t5/mini-built"
                         :steps (("record-evidence" "--chunk" "t0" "--check" "1" "--evidence" "records/evidence/c-a.tdg")))
                :expected-output (:exit 1 :codes ("CE008"))
                :notes "records/evidence/c-a.tdg names :contract c-a, not chunk t0")
              (fixture "check out of range"
                :input (:suite "tests/data/t5/mini-built"
                         :steps (("record-evidence" "--chunk" "t0" "--check" "9" "--evidence" "records/evidence/chunk-ok.tdg")))
                :expected-output (:exit 1 :codes ("S014")))
              (fixture "steps not a list"
                :input (:suite "tests/data/t5/mini-built" :steps 3)
                :expected-error TypeError)))
(contract f-e-report-done
  :level function
  :maturity frozen
  :for (wt-state)
  :interface (interface
               :signature "e-report-done(args, ctx) -> Result"
               :side-effects (writes-files)
               :entry "tests.adapters.commands_exec:run-cli-script"
               :description "same adapter as f-e-complete")
  :fixtures ((fixture "failing evidence refused" :input (:suite "tests/data/t5/mini" :steps (("init") ("start" "c-a") ("report-done" "c-a" "--evidence" "records/evidence/c-a-fail.tdg"))) :expected-output (:exit 1 :codes ("CE007")) :notes "records/evidence/c-a-fail.tdg: an Evidence record with ok false") (fixture "not an evidence record"
                                                                                                                                                                                                                                                                                                                   :input (:suite "tests/data/t5/mini"
                                                                                                                                                                                                                                                                                                                            :steps (("init") ("start" "c-a")
                                                                                                                                                                                                                                                                                                                                     ("report-done" "c-a"
                                                                                                                                                                                                                                                                                                                                       "--evidence"
                                                                                                                                                                                                                                                                                                                                       "records/evidence/notes.txt")))
                                                                                                                                                                                                                                                                                                                   :expected-output (:exit 1
                                                                                                                                                                                                                                                                                                                                      :codes ("CE006")))
              (fixture "report with evidence"
                :input (:suite "tests/data/t5/mini"
                         :steps (("init") ("start" "c-a")
                                  ("report-done" "c-a" "--evidence" "records/evidence/c-a.tdg")))
                :expected-output (:exit 0 :codes ()))
              (fixture "missing evidence"
                :input (:suite "tests/data/t5/mini"
                         :steps (("init") ("start" "c-a")
                                  ("report-done" "c-a" "--evidence" "nope.tdg")))
                :expected-output (:exit 1 :codes ("CE004")))
              (fixture "evidence for another contract refused"
                :input (:suite "tests/data/t5/mini"
                         :steps (("init") ("start" "c-a")
                                  ("report-done" "c-a" "--evidence" "records/evidence/c-a.tdg")
                                  ("complete" "c-a")
                                  ("start" "c-b")
                                  ("report-done" "c-b" "--evidence" "records/evidence/c-a.tdg")))
                :expected-output (:exit 1 :codes ("CE008")))
              (fixture "steps not a list"
                :input (:suite "tests/data/t5/mini" :steps 3)
                :expected-error TypeError)))
(contract f-e-complete
  :level function
  :maturity frozen
  :for (wt-state)
  :interface (interface
               :signature "e-complete(args, ctx) -> Result"
               :side-effects (writes-files)
               :entry "tests.adapters.commands_exec:run-cli-script"
               :description "adapter copies the suite to a temp dir, runs each argv in :steps in order, returns the (:exit N :codes C) of the last")
  :fixtures ((fixture "complete after report-done" :input (:suite "tests/data/t5/mini" :steps (("init") ("start" "c-a") ("report-done" "c-a" "--evidence" "records/evidence/c-a.tdg") ("complete" "c-a"))) :expected-output (:exit 0 :codes ())) (fixture "complete without report-done"
                                                                                                                                                                                                                                                   :input (:suite "tests/data/t5/mini"
                                                                                                                                                                                                                                                            :steps (("init") ("start" "c-a")
                                                                                                                                                                                                                                                                     ("complete" "c-a")))
                                                                                                                                                                                                                                                   :expected-output (:exit 1
                                                                                                                                                                                                                                                                      :codes ("S005")))
              (fixture "no state"
                :input (:suite "tests/data/t5/mini" :steps (("start" "c-a")))
                :expected-output (:exit 1 :codes ("CE003")))
              (fixture "steps not a list"
                :input (:suite "tests/data/t5/mini" :steps 3)
                :expected-error TypeError)))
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
- `c-commands-common`: provider task `c-commands-common`, status frozen
  - artifacts: src/taskdagger/commands/common.hy, src/taskdagger/commands/__init__.hy, tests/adapters/commands_common.hy
  - signature: Ctx(root: str, dag: str|None, archives: tuple[str], as-sexp: bool, env: dict) frozen; Result(exit: int, data: any, diagnostics: tuple[Diagnostic]) frozen; Handler = (args: Namespace, ctx: Ctx) -> Result; LegacyInputError(path, reason); diag, ok, fail, read-legacy, load-model, load-world, fresh-state, save-world-state, write-in-root, arg-path(rel) -> str, write-arg(ctx, rel, text) -> str, now-of(env) -> str, check-env(env) -> dict
  - `f-check-env`: check-env(env) -> dict; entry tests.adapters.commands_common:env-keys
  - `f-now-of`: now-of(env) -> str; entry taskdagger.commands.common:now-of
  - `f-load-model`: load-model(ctx: Ctx) -> tuple[Model, list[Diagnostic]]; entry tests.adapters.commands_common:model-contracts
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

### c-graph

- Owner: `c-graph`, artifacts src/taskdagger/graph.hy
- Signature: nodes: list[str]; edges: list[tuple[str, str]]; weights: dict[str, int]|None
- Invariant: Every function is deterministic: ties break by lexicographic node order.
- Invariant: Errors raise GraphError(code): G001 edge names a node not in nodes, G002 cycle where an acyclic graph is required, G003 negative or non-int weight.
- Invariant: topo-order is Kahn's algorithm taking the smallest ready node; on a cycle it returns the nodes it could place plus the cycle path from find-cycle, never raising.
- Invariant: find-cycle runs DFS from nodes in sorted order, successors in sorted order, and returns the first cycle as a closed path (first node repeated last), or None.
- Invariant: levels returns level 0 for sources, else 1 + max predecessor level; nodes on or after a cycle are returned as unplaced, never dropped (BG-016).
- Invariant: critical-path computes the maximum-weight path (weight = sum of node weights, default 1 per node) whenever asked, never reading stored metadata (BG-017); ties prefer the lexicographically smaller predecessor; raises G002 on a cycle.
- Invariant: reachable returns the sorted nodes reachable from start by one or more edges (start included only if on a cycle).
- Invariant: communities is synchronous label propagation over the undirected graph: every label starts as the node id; each round every node takes the most frequent label among itself and its neighbours from the previous round, the smallest label when tied; isolated nodes keep theirs; so two nodes joined by one edge end as one group; stops when stable or after 100 rounds; returns groups sorted internally and by first member.
  - `f-topo-order`: topo-order(nodes, edges) -> dict(order: list[str], cycle: list[str]|None); entry taskdagger.graph:topo-order
  - `f-find-cycle`: find-cycle(nodes, edges) -> list[str]|None; entry taskdagger.graph:find-cycle
  - `f-levels`: levels(nodes, edges) -> dict(levels: dict[str, int], unplaced: list[str]); entry taskdagger.graph:levels
  - `f-critical-path`: critical-path(nodes, edges, weights=None) -> dict(path: list[str], length: int); entry taskdagger.graph:critical-path
  - `f-reachable`: reachable(nodes, edges, start: str) -> list[str]; entry taskdagger.graph:reachable
  - `f-communities`: communities(nodes, edges) -> list[list[str]]; entry taskdagger.graph:communities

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

### c-plan

- Owner: `c-plan`, artifacts src/taskdagger/plan.hy, tests/adapters/plan.hy
- Signature: Plan(project: str, tasks: dict id->Task, edges: tuple[Edge], chunks: dict id->Chunk, tiers: tuple[str], gates: tuple[GateRecord], deferred: tuple[str]) frozen; Edge(src: str, dst: str, kind: 'order'|'bind'|'contract') frozen, dst depends on src; Task(id, kind, test-path, artifacts: tuple[str], deps: tuple[str], requires: tuple[str], chunk: str|None, pool: str|None, tier: str|None, readiness: 'parallel'|'sequential'|'hybrid'|None, phase: str|None, effort: int|None, shared-resources: tuple[str], human-gate: bool, drone: bool, wash: bool) frozen; Chunk(id, members: tuple[str], children: tuple[str], boundary-contracts: tuple[str], internal-contracts: tuple[str], parent: str|None, pool: str|None, verification-task: str|None, quality-metric: int) frozen; GateRecord(at: str, condition: str, branch: bool) frozen
- Invariant: The chunk listing views (plan, chunks) show members plus the verification-task, labelled, so every task of the chunk appears.
- Invariant: The project contract is the one contract with :level project, or the one named by project-id; its :ordering steps are its sub-contracts.
- Invariant: Tiers (dc-tiers): every module contract in the project contract's :hierarchy contains is a tier and a chunk; Plan.tiers lists them in contains order; ordering only adds edges. A module contract nested deeper is a chunk whose parent is the enclosing chunk (sub-chunk), unless it has its own :task: then it is one build unit (a task whose function contracts are its internals) and no chunk, so plan never makes a chunk that holds no task (v2 chunks.md: a chunk's members are tasks, each task in exactly one chunk).
- Invariant: A contract with a :task is a task; Task.id is the contract id, other fields copy the task form, absent bools are false, absent lists are ().
- Invariant: A task form whose :test-path is the empty string (legacy tasks via the bridge) gives Task.test-path None; dependencies encoded as project binds (from DEP :port done) give bind edges like any other bind.
- Invariant: Task.chunk is the innermost enclosing chunk; Task.tier the enclosing tier; Task.phase the contract's :phase id; Task.pool the task form's :pool, else None.
- Invariant: Task.requires is the sorted unique ids of the contracts bound into the task: the contract ids of its dep tasks plus every non-task contract it binds to; c-readiness reads maturity of exactly these.
- Invariant: Chunk.children is the sorted ids of its direct sub-chunks; Chunk.pool is the common pool of its member tasks, else None.
- Invariant: A module's leaves are the tasks reachable through its :hierarchy; a step's leaves are its own task or its module's leaves.
- Invariant: (sequence|seq A B ...) adds an order edge from every leaf of each step to every leaf of the next step; (par ...) adds none; nested orderings inside a module apply within that module.
- Invariant: A chunk's verification-task is the member task of kind integration or verification named in its hierarchy; it is removed from members (chunk invariant).
- Invariant: (gate COND body...) is evaluated once at derivation: (maturity ID STATE) is true when ID's :maturity equals STATE; (manifest KEY+) is true when get-setting(manifest, the dotted key path) is true; all/any combine. Each evaluation is a GateRecord; a false gate places its body leaves in deferred, never drops them, with P107 info.
- Invariant: Each (bind (from A :port p) (to B :port q)) in any contract's :references adds a bind edge from the task of A to the task of B; a dependency on a contract without a task that is :maturity observed (brownfield external provider) adds no edge and no diagnostic.
- Invariant: deps of a task are the sorted unique srcs of its incoming edges plus any unknown id a bind into it names (kept with P103 so check-plan reports it as P202 dangling).
- Invariant: Chunk scope: for chunk C count each bind whose source task is a member of C: internal when its destination is a member of C, boundary otherwise; the bound contract is the source task's contract. quality-metric = internal*100//(internal+boundary), 100 when both are 0. Chunk.boundary-contracts / internal-contracts are the sorted source contract ids so counted.
- Invariant: critical-path uses c-graph critical-path with weight = effort, defaulting to 1 when effort is absent; ties prefer the lexicographically smaller predecessor (c-graph rule); it never fails for missing metadata.
- Invariant: plan-to-data returns canonical data (to-data) only; the command line emits it as one canonical s-expression (no JSON); no bridge call.
- Invariant: P101/P102 return an empty Plan (project nil, empty collections) with the diagnostic.
- Invariant: Never drops a node: every contract with a task appears in tasks or deferred; one that no ordering reaches is still a task, gets no order edges and a P104 warning.
- Invariant: derive-plan reads the Model it is given; callers pass the expanded model (c-expand load-expanded, dc-reneg-build6), so a contract written as a project macro call is a task like any other.
- Invariant: Diagnostic codes: P101 no project contract, P102 several project contracts and no project-id, P103 ordering or bind names an unknown id, P104 task not reached by any ordering, P105 malformed gate condition, P106 bind endpoint has no task and is not observed, P107 gate false, body deferred (info).
  - `f-derive-plan`: derive-plan(model: Model, project-id: str|None = None, manifest: dict|None = None) -> tuple[Plan, list[Diagnostic]]; entry tests.adapters.plan:plan-summary
  - `f-plan-critical-path`: critical-path(plan: Plan) -> tuple[list[str], int]: task ids on the heaviest path and its total effort; entry tests.adapters.plan:plan-critical-path
  - `f-plan-to-data`: plan-to-data(plan: Plan) -> Node; entry tests.adapters.plan:plan-data-head

### c-plan-check

- Owner: `c-plan-check`, artifacts src/taskdagger/plan_check.hy, tests/adapters/plan_check.hy
- Signature: check-plan(model: Model, plan: Plan, manifest: Manifest|None = None) -> list[Diagnostic] sorted by sort-diags
- Invariant: Cycles come from c-graph find-cycle over all edges; the subject is the cycle path 'a -> b -> a' starting at the smallest id; no task is dropped from the levels.
- Invariant: Threshold for quality-metric is get-setting(manifest, 'quality.threshold'), an int 0..100, default 50 (manifest None means defaults()); below it is a warning, never an error (dc-granularity).
- Invariant: Size band: P211 info effort absent; P217 warning effort >= 5 (split it); effort 1..4 silent; effort < 1 is P218 error.
- Invariant: Shared resources: two tasks with a common shared-resources entry and no path between them are a pair that must not run in parallel; subject 'a b' sorted.
- Invariant: Runtime closure: a tier with any task whose shared-resources is non-empty needs a task of kind scaffold in that tier or an earlier tier.
- Invariant: Test-only task: a build task whose artifacts are all under tests/ (integration and verification tasks may be).
- Invariant: Phase independence: a task may not depend on a task whose phase has a greater :order.
- Invariant: Diagnostic codes: P201 cycle (error), P202 dep names no task (error, subject 'task dep'), P203 id placed twice (error), P204 missing or empty test-path (error), P205 artifact claimed by two tasks (error, subject the path), P206 tier without an integration task (error, subject tier id), P207 task in no chunk or in two (error), P208 a chunk's members plus its verification task, with an undirected link from every member to the verification task and every plan edge among them, form more than one component (error), P209 verification task is a member (error), P210 quality-metric below threshold (warning, subject chunk id), P211 effort absent (info), P212 depends on a later phase (error, subject 'task dep'), P213 shared-resource pair (warning), P214 tier lacks a scaffold owner for its runtime closure (error), P215 test-only build task (error), P216 boundary contract between chunks not frozen while consumer readiness is parallel (warning), P217 effort >= 5 (warning), P218 effort < 1 (error).
  - `f-check-plan`: check-plan(model: Model, plan: Plan, manifest: Manifest|None = None) -> list[Diagnostic]; entry tests.adapters.plan_check:check-plan-codes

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

### f-append-checkpoint

- Owner: `c-store`, artifacts src/taskdagger/store.hy, tests/adapters/store.hy
- Signature: append-checkpoint(root: str, revision: int, event: dict, now: str = utc-now()) -> int, the line count after appending
- Invariant: []

### f-apply-event

- Owner: `c-state`, artifacts src/taskdagger/state.hy, tests/adapters/state.hy
- Signature: apply-event(state: dict, event: dict, plan: Plan, model: Model, now: str = utc-now(), ready-fn = ready-tasks (called as ready-fn(plan, state))) -> tuple[dict, list[Diagnostic]]
- Invariant: []

### f-ascii

- Owner: `c-views`, artifacts src/taskdagger/views.hy, tests/adapters/views.hy
- Signature: ascii(source: Model|Plan, view: str) -> str
- Invariant: []

### f-build-bundle

- Owner: `c-package`, artifacts src/taskdagger/package.hy, tests/adapters/package.hy
- Signature: build-bundle(skill-dir, out-path, reserved-terms, check) -> (diags, Bundle|None)
- Invariant: []

### f-build-request

- Owner: `c-cite`, artifacts src/taskdagger/cite.hy, tests/adapters/cite.hy
- Signature: build-request(url: str) -> urllib.request.Request; raises ValueError unless the scheme is http or https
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

### f-check-file-index

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: check-file-index(manifest: dict, root: str) -> list[Diagnostic]; () when file-index is disabled
- Invariant: []

### f-check-form

- Owner: `c-vocab`, artifacts src/taskdagger/vocab.hy
- Signature: check-form(vocab: Vocab, node: Node, allowed: frozenset[str]|None = None, path: str = '') -> list[Diagnostic]
- Invariant: []

### f-check-plan

- Owner: `c-plan-check`, artifacts src/taskdagger/plan_check.hy, tests/adapters/plan_check.hy
- Signature: check-plan(model: Model, plan: Plan, manifest: Manifest|None = None) -> list[Diagnostic]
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

### f-chunk-events

- Owner: `c-state`, artifacts src/taskdagger/state.hy, tests/adapters/state.hy
- Signature: apply-event as above, observed through chunk statuses
- Invariant: []

### f-collect-macros

- Owner: `c-expand`, artifacts src/taskdagger/expand.hy, tests/adapters/expand.hy
- Signature: collect-macros(model: Model) -> tuple[MacroTable, list[Diagnostic]]
- Invariant: []

### f-communities

- Owner: `c-graph`, artifacts src/taskdagger/graph.hy
- Signature: communities(nodes, edges) -> list[list[str]]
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

### f-critical-path

- Owner: `c-graph`, artifacts src/taskdagger/graph.hy
- Signature: critical-path(nodes, edges, weights=None) -> dict(path: list[str], length: int)
- Invariant: []

### f-default-fetch

- Owner: `c-cite`, artifacts src/taskdagger/cite.hy, tests/adapters/cite.hy
- Signature: default-fetch(url: str, timeout: int = 20, opener: Callable = urllib.request.urlopen) -> tuple[int, str]; sends build-request(url)
- Invariant: []

### f-defaults

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: defaults() -> Manifest (a fresh dict each call)
- Invariant: []

### f-derive-plan

- Owner: `c-plan`, artifacts src/taskdagger/plan.hy, tests/adapters/plan.hy
- Signature: derive-plan(model: Model, project-id: str|None = None, manifest: dict|None = None) -> tuple[Plan, list[Diagnostic]]
- Invariant: []

### f-diag-make

- Owner: `c-diag`, artifacts src/taskdagger/diag.hy
- Signature: Diagnostic(...)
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

### f-export-schema

- Owner: `c-schema-export`, artifacts src/taskdagger/schema_export.hy, tests/adapters/schema_export.hy
- Signature: export-schema(vocab: Vocab) -> Node
- Invariant: []

### f-file-aar

- Owner: `c-aar`, artifacts src/taskdagger/aar.hy, src/taskdagger/vocab/aar.tdg, tests/adapters/aar.hy
- Signature: file-aar(root: str, text: str, now=utc-now) -> str root-relative path
- Invariant: []

### f-find-cycle

- Owner: `c-graph`, artifacts src/taskdagger/graph.hy
- Signature: find-cycle(nodes, edges) -> list[str]|None
- Invariant: []

### f-freeze-record

- Owner: `c-tree`, artifacts src/taskdagger/tree.hy, tests/adapters/tree.hy
- Signature: freeze-record(root: str, root-info: Root|None = None) -> tuple[dict[str, dict], list[Diagnostic]]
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

### f-json-to-tree

- Owner: `c-bridge`, artifacts src/taskdagger/bridge.hy, tests/adapters/bridge.hy
- Signature: json-to-tree(dag: dict) -> tuple[list[SList], list[Diagnostic]]
- Invariant: []

### f-layers-check

- Owner: `c-lint-layers`, artifacts src/taskdagger/lint_layers.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: []

### f-legacy-object

- Owner: `c-bridge`, artifacts src/taskdagger/bridge.hy, tests/adapters/bridge.hy
- Signature: legacy-object?(node: Node) -> bool
- Invariant: []

### f-levels

- Owner: `c-graph`, artifacts src/taskdagger/graph.hy
- Signature: levels(nodes, edges) -> dict(levels: dict[str, int], unplaced: list[str])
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

### f-main

- Owner: `c-cli`, artifacts src/taskdagger/cli.hy, src/taskdagger/__main__.py, scripts/taskdagger-cli.py, src/taskdagger/commands/purposes.hy, tests/adapters/cli.hy, tests/data/t5/make_minis.py
- Signature: main(argv, env, stdout) -> int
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

### f-orphans

- Owner: `c-tree`, artifacts src/taskdagger/tree.hy, tests/adapters/tree.hy
- Signature: orphans(root: str, root-info: Root) -> list[Diagnostic]
- Invariant: []

### f-pack-suite

- Owner: `c-render`, artifacts src/taskdagger/render.hy, tests/adapters/render.hy
- Signature: pack-suite(root: str, author: str = 'taskdagger', now: str|None = None) -> str; None means utc-now()
- Invariant: []

### f-plan-critical-path

- Owner: `c-plan`, artifacts src/taskdagger/plan.hy, tests/adapters/plan.hy
- Signature: critical-path(plan: Plan) -> tuple[list[str], int]: task ids on the heaviest path and its total effort
- Invariant: []

### f-plan-to-data

- Owner: `c-plan`, artifacts src/taskdagger/plan.hy, tests/adapters/plan.hy
- Signature: plan-to-data(plan: Plan) -> Node
- Invariant: []

### f-preflight

- Owner: `c-state`, artifacts src/taskdagger/state.hy, tests/adapters/state.hy
- Signature: preflight(plan: Plan, state: dict|None, manifest: dict, root: str) -> list[Diagnostic]; boundary checks per chunk in plan order, then fixture evidence per contract in id order, then stubs; state None gives exactly one S040 (subject "state") and no other check
- Invariant: []

### f-provenance-check

- Owner: `c-lint-provenance`, artifacts src/taskdagger/lint_provenance.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: []

### f-query-handlers

- Owner: `c-commands-query`, artifacts src/taskdagger/commands/query.hy, tests/adapters/commands_query.hy
- Signature: sorted(HANDLERS) of the query module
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

### f-records-dir

- Owner: `c-tree`, artifacts src/taskdagger/tree.hy, tests/adapters/tree.hy
- Signature: records-dir(root: str) -> str
- Invariant: []

### f-records-path

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: records-path(root: str, value: str) -> str, ROOT-relative
- Invariant: A path setting (stubs.output-path, fixture-runner.report-path, wash.record-path) and every records-relative default (the AAR dir, work-orders, contract-archive) is ROOT-relative; a leading .taskdagger means RECORDS (cv-records), c-tree records-dir(root), so a root with (records :dir "records") keeps every record there; any other value comes back unchanged without a trailing slash. TypeError when root or value is not a str.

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

### f-resolve-slot

- Owner: `c-wash`, artifacts src/taskdagger/wash.hy, tests/adapters/wash.hy
- Signature: resolve-slot(manifest: dict|None = None, root: str = '.') -> Slot
- Invariant: []

### f-resume

- Owner: `c-state`, artifacts src/taskdagger/state.hy, tests/adapters/state.hy
- Signature: resume(state: dict, now: str = utc-now()) -> dict; every in_progress task becomes ready, attempts unchanged, dispatch cleared, one resume event appended
- Invariant: []

### f-rules-check

- Owner: `c-lint-rules`, artifacts src/taskdagger/lint_rules.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: []

### f-run-checks

- Owner: `c-aar`, artifacts src/taskdagger/aar.hy, src/taskdagger/vocab/aar.tdg, tests/adapters/aar.hy
- Signature: run-checks(checks: list[Check], root: str) -> list[Diagnostic]
- Invariant: []

### f-run-pass

- Owner: `c-wash`, artifacts src/taskdagger/wash.hy, tests/adapters/wash.hy
- Signature: run-pass(record: WashRecord, call-model: Callable, options: dict|None = None) -> WashRecord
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

### f-topo-order

- Owner: `c-graph`, artifacts src/taskdagger/graph.hy
- Signature: topo-order(nodes, edges) -> dict(order: list[str], cycle: list[str]|None)
- Invariant: []

### f-tree-to-json

- Owner: `c-bridge`, artifacts src/taskdagger/bridge.hy, tests/adapters/bridge.hy
- Signature: tree-to-json(model: Model) -> dict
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

### f-write-docs

- Owner: `c-render`, artifacts src/taskdagger/render.hy, tests/adapters/render.hy
- Signature: write-docs(root: str, out-dir: str, audience: str = "human") -> list[str]; loads the suite at root, renders, writes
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

Contract `f-exec-handlers`:
```lisp
(fixture "exec names" :input (:module "exec") :expected-output ("chunk-fail" "chunk-start" "chunk-verify" "complete" "expose-outputs" "fail" "fail-chunk" "force-retry" "init" "note" "plan" "record-evidence" "report-done" "restart-chunk" "skip" "start" "sync" "verify-chunk" "verify-state" "work-order"))
(fixture "unknown module" :input (:module "nope") :expected-error ModuleNotFoundError)
```

Contract `f-e-record-evidence`:
```lisp
(fixture "chunk verifies after seven checks" :input (:suite "tests/data/t5/mini-built" :steps (("record-evidence" "--chunk" "t0" "--check" "1" "--evidence" "records/evidence/chunk-ok.tdg") ("record-evidence" "--chunk" "t0" "--check" "2" "--evidence" "records/evidence/chunk-ok.tdg") ("record-evidence" "--chunk" "t0" "--check" "3" "--evidence" "records/evidence/chunk-ok.tdg") ("record-evidence" "--chunk" "t0" "--check" "4" "--evidence" "records/evidence/chunk-ok.tdg") ("record-evidence" "--chunk" "t0" "--check" "5" "--evidence" "records/evidence/chunk-ok.tdg") ("record-evidence" "--chunk" "t0" "--check" "6" "--evidence" "records/evidence/chunk-ok.tdg") ("record-evidence" "--chunk" "t0" "--check" "7" "--evidence" "records/evidence/chunk-ok.tdg") ("chunk-verify" "t0"))) :expected-output (:exit 0 :codes ()) :notes "mini-built: mini whose state has every member of chunk t0 completed with evidence, chunk t0 verifying, boundary contracts frozen")
(fixture "chunk without evidence" :input (:suite "tests/data/t5/mini-built" :steps (("chunk-verify" "t0"))) :expected-output (:exit 1 :codes ("S006")))
(fixture "evidence for another subject refused" :input (:suite "tests/data/t5/mini-built" :steps (("record-evidence" "--chunk" "t0" "--check" "1" "--evidence" "records/evidence/c-a.tdg"))) :expected-output (:exit 1 :codes ("CE008")) :notes "records/evidence/c-a.tdg names :contract c-a, not chunk t0")
(fixture "check out of range" :input (:suite "tests/data/t5/mini-built" :steps (("record-evidence" "--chunk" "t0" "--check" "9" "--evidence" "records/evidence/chunk-ok.tdg"))) :expected-output (:exit 1 :codes ("S014")))
(fixture "steps not a list" :input (:suite "tests/data/t5/mini-built" :steps 3) :expected-error TypeError)
```

Contract `f-e-report-done`:
```lisp
(fixture "failing evidence refused" :input (:suite "tests/data/t5/mini" :steps (("init") ("start" "c-a") ("report-done" "c-a" "--evidence" "records/evidence/c-a-fail.tdg"))) :expected-output (:exit 1 :codes ("CE007")) :notes "records/evidence/c-a-fail.tdg: an Evidence record with ok false")
(fixture "not an evidence record" :input (:suite "tests/data/t5/mini" :steps (("init") ("start" "c-a") ("report-done" "c-a" "--evidence" "records/evidence/notes.txt"))) :expected-output (:exit 1 :codes ("CE006")))
(fixture "report with evidence" :input (:suite "tests/data/t5/mini" :steps (("init") ("start" "c-a") ("report-done" "c-a" "--evidence" "records/evidence/c-a.tdg"))) :expected-output (:exit 0 :codes ()))
(fixture "missing evidence" :input (:suite "tests/data/t5/mini" :steps (("init") ("start" "c-a") ("report-done" "c-a" "--evidence" "nope.tdg"))) :expected-output (:exit 1 :codes ("CE004")))
(fixture "evidence for another contract refused" :input (:suite "tests/data/t5/mini" :steps (("init") ("start" "c-a") ("report-done" "c-a" "--evidence" "records/evidence/c-a.tdg") ("complete" "c-a") ("start" "c-b") ("report-done" "c-b" "--evidence" "records/evidence/c-a.tdg"))) :expected-output (:exit 1 :codes ("CE008")))
(fixture "steps not a list" :input (:suite "tests/data/t5/mini" :steps 3) :expected-error TypeError)
```

Contract `f-e-complete`:
```lisp
(fixture "complete after report-done" :input (:suite "tests/data/t5/mini" :steps (("init") ("start" "c-a") ("report-done" "c-a" "--evidence" "records/evidence/c-a.tdg") ("complete" "c-a"))) :expected-output (:exit 0 :codes ()))
(fixture "complete without report-done" :input (:suite "tests/data/t5/mini" :steps (("init") ("start" "c-a") ("complete" "c-a"))) :expected-output (:exit 1 :codes ("S005")))
(fixture "no state" :input (:suite "tests/data/t5/mini" :steps (("start" "c-a"))) :expected-output (:exit 1 :codes ("CE003")))
(fixture "steps not a list" :input (:suite "tests/data/t5/mini" :steps 3) :expected-error TypeError)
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

## Composability Requirements
- Composability is structural, not cosmetic: single responsibility, independently testable, dependencies injected, state separate from computation, helpers extractable. The contract is the complexity budget.

## Testing Requirements
Test path: tests/t5/test_commands_exec.py
- Tests are part of this task, not a follow-up: the task is not done until they pass. They cover only this task's own artifacts (src/taskdagger/commands/exec.hy, tests/adapters/commands_exec.hy).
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
- wt-state
  text: Track task and chunk status through legal transitions only, with roll-up, contract break cascades, retries, evidence-backed verification, locked persistence and a consistency check.
  why chain: wt-state -> w-proof -> w-parallel
- w-proof
  text: A part is done when evidence shows it does what its contract says, not when its author says so. Every part is proven against its fixtures in isolation, and composition is proven again at each chunk and tier boundary.
- w-parallel
  text: Work that depends on other work should still start as soon as the interface between them is agreed. Freezing the contract, not finishing the upstream code, is what makes a task ready, so chains of dependent work become pools of parallel work.
- wt-workorder
  text: Generate one self-contained work order per task holding only its contract, the contracts it depends on, fixtures, conventions, relevant how-nots, composability requirements, its test path and cited spec nodes.
  why chain: wt-workorder -> w-isolation -> w-learn
- w-isolation
  text: A worker that sees only its own contract, the contracts it depends on and its fixtures cannot couple its code to things it cannot see. Isolation enforces composability without a style guide.
  type 0 source: claude.ai chat aad05add (Python LSP integration), 2026-10-26 t40, Taskdagger Revisions artifact section 2
  type 0 quote: "give the task of writing each function to a separate, isolated subagent"
- w-learn
  text: A fix without a safeguard against its next occurrence is half a fix. Each failure is recorded and, where it can be, compiled into a check that runs before the next gate.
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
- dc-granularity
  chose: decompose-by-default
  why: Every unit with nontrivial logic gets its own contract; quality_metric below the threshold is a warning, not a split gate; a dense cut means find a narrower waist.
  type 0 source: claude.ai chat aad05add (Python LSP integration), 2026-10-26 t40 and t42, Taskdagger Revisions artifact section 2
  type 0 quote: "rock solid clean code which is endlessly reusable and easily debuggable would more than offset the contract size, even if it were larger than the code output itself"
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
- dc-reneg-build6
  chose: consumers-read-the-expansion
  why: Renegotiated 2026-12-24 for the last gap between the design and type 0's ruling that the spec compiles directly into contracts, locked to the spec (2026-12-23 09:48): only the freeze read the expanded model, so after the move to macro source the CLI would see no contracts (build/reports m-contracts-to-source.md, i-t5-surface.md; frozen, broken, re-frozen). c-expand gains expanded (moved from c-freeze-assembly) and load-expanded; every reader of contracts or of the tree for derived output loads through load-expanded.
- dc-reneg-build7
  chose: one-work-order-format
  why: Build conventions apply to the project contract, so every work order carries them, as v2's applies_to "*" did. Executor decision 2026-12-24: there is one work-order format, the product's own generator (c-workorder generate-work-order and work-orders), because taskdagger builds itself with its own output (dc-dogfood, type 0) and an interim tool's format must not outlive its job. Compared section by section with v2's work-order template (cbtdag references/work_order_template.md, type 0's design) and with tools/workorder.py's output, the generator lacked acceptance criteria with how to verify, the mode, the required modules' function signatures, the build conventions, the owned and shared paths, v2's testing, write-safety, wash and worker-protocol text, cross-chunk stubs, the warm-start suggestion and the docs tasks' source material; all are added, generated from the tree. The work-orders :outputs row loses :interim, so expand writes build/workorders and the expansion lint checks it.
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
- dc-tiers
  chose: contains-children-are-tiers
  why: Every module contract in the project contract's :contains is a tier and a chunk; ordering only adds edges.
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
- wt-cite
  text: Check that every claim's quote appears verbatim at its url or local file, with cached verdicts and an explicit verdict for sites that refuse scripts. A citation is a function call: evaluating it runs its own check.
  why chain: wt-cite -> w-checkable
- w-checkable
  text: Specs fail quietly when their statements cannot be checked: undefined terms, dangling references, claims with no source, prose that names fields the schema lacks. Every statement in the tree is addressable and every reference is checked by code.
- wt-docs
  text: Generate every human-facing document (README, walkthrough, scenarios, prose view, plan summary, status and summary docs) and diagram view by expanding gloss and template nodes of the tree; readable prose comes from nowhere else; detect stale or hand-edited output byte for byte.
  why chain: wt-docs -> w-agent-first -> w-one-source
- w-one-source
  text: When the design, the contracts and the build plan live in separate documents they drift apart, and nothing notices. One tree holds all three, so the plan is derived from the design and cannot disagree with it.
  type 0 source: cbtdag session Session handoff setup, 2026-09-08
  type 0 quote: "writing multiple versions of the data is stupid, it should be one conceptual object which can be traversed"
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
- wt-plan
  text: Derive tasks, dependency edges, chunks and tiers from the project contract's ordering and bindings, and validate the plan: no cycles, every task has a test path and unique artifacts, every tier has an integration task, chunk invariants hold, phases never depend on later phases.
  why chain: wt-plan -> w-one-source -> w-parallel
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
- w-surface
  text: Items that were noticed once and never written down are the ones that break a build late. At each gate the working context is swept for anything not yet surfaced, and the sweep stops when it runs dry.
  type 0 source: type 0 saved memory (stated)
  type 0 quote: "Context wash stops when it runs dry"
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

