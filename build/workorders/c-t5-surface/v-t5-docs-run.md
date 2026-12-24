# Work Order: v-t5-docs-run

Generated: suite 63a295f467619c3b

## Contract Hash
Full: c33a094907b6f7cfc9b6221b1be010fbd08837c867a74110e3c1c29a6d261cb1
Short: c33a094907b6f7cf
Archive: not consulted; build from scratch.

## Task
- ID: `v-t5-docs-run`
- Kind: verification
- Description: Chunk verification for c-t5-docs-run: c-doclint doc-lint over every document of the chunk, together.
- Artifacts: tests/t5/test_verify_docs_run.py, tests/adapters/t5_docs_run.hy
- Yours to create or modify: tests/t5/test_verify_docs_run.py, tests/adapters/t5_docs_run.hy, tests/data/t5/docs-run-broken, tests/data/t5/docs-run-broken/references/orchestrator.md
- Shared, read only (an earlier task creates them; if one is absent when you need it, report STUCK): tests/data/t5/absent
- Chunk: `c-t5-docs-run`

## Acceptance Criteria
Run every command from the project folder, the folder that holds design/.
1. Every fixture passes: `taskdagger --suite design contract-validate ID` reports every fixture ok for each of v-t5-docs-run.
2. The tests at tests/t5/test_verify_docs_run.py pass, run with the test command the Semantic Conventions give; they include every fixture above plus tests of your own.
3. You do not edit design/: `taskdagger --suite design expand --check` and `taskdagger --suite design lint` still report no errors.
4. Your code uses only the contracts listed under Dependency Contracts and Referenced Contracts, the standard library and what the Semantic Conventions allow.
5. You create or modify only the paths listed as yours under Task.

## Mode
validated: every fixture of the contracts above must pass before you report done.

## Contract
Frozen. Implement exactly these; they are the whole specification.

```lisp
(contract v-t5-docs-run
  :level function
  :maturity frozen
  :for (wt-skill)
  :interface (interface
               :description "Chunk verification for c-t5-docs-run: c-doclint doc-lint over every document of the chunk, together."
               :invariants ("also runs c-derive check-views on the package root and reports each D010 or D011 whose subject is a member's artifact, as (member-id code subject): a hand-edited or stale skill doc fails here." "Runs against real files: for each member d-* contract, doc-lint on its artifact with the headings and budget of its \"real file clean\" fixture."
                             "Returns every diagnostic as (member-id code subject), sorted; a clean chunk returns ()."
                             "Members: d-orchestrator d-executor d-verification d-workers d-handoff d-wash d-aar d-economics d-readme.")
               :side-effects (reads-files)
               :entry "tests.adapters.t5_docs_run:verify")
  :fixtures ((fixture "chunk docs clean" :input (:root "skill") :expected-output ()) (fixture "defect reported with member"
                                                                                       :input (:root "tests/data/t5/docs-run-broken")
                                                                                       :expected-output (("d-orchestrator" "DL006" "tests/data/t5/docs-run-broken/references/orchestrator.md"))
                                                                                       :notes "a copy of skill/ in which the first member's file has its trailing newline removed")
              (fixture "missing root"
                :input (:root "tests/data/t5/absent")
                :expected-error FileNotFoundError))
  :task (task
          :kind verification
          :test-path "tests/t5/test_verify_docs_run.py"
          :artifacts ("tests/t5/test_verify_docs_run.py" "tests/adapters/t5_docs_run.hy")))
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
- `c-cli`: provider task `c-cli`, status frozen
  - artifacts: src/taskdagger/cli.hy, src/taskdagger/__main__.py, scripts/taskdagger-cli.py, src/taskdagger/commands/purposes.hy, tests/adapters/cli.hy, tests/data/t5/make_minis.py
  - signature: main(argv: list[str]|None = None, env: dict|None = None, stdout: TextIO|None = None) -> int; Ctx, Result and Handler come from c-commands-common
  - `f-main`: main(argv, env, stdout) -> int; entry tests.adapters.cli:run-cli
  - `f-make-ctx`: make-ctx(ns: Namespace, env: dict) -> (Ctx, list[Diagnostic]); entry tests.adapters.cli:ctx-of
  - `f-archive-paths`: archive-paths(root: str, flags: list[str], env: dict) -> tuple[str]; entry taskdagger.cli:archive-paths
  - `f-emit`: emit(result: Result, as-sexp: bool, view: Callable|None, stdout, stderr) -> int (final exit code); entry tests.adapters.cli:emit-of
- `c-commands-common`: provider task `c-commands-common`, status frozen
  - artifacts: src/taskdagger/commands/common.hy, src/taskdagger/commands/__init__.hy, tests/adapters/commands_common.hy
  - signature: Ctx(root: str, dag: str|None, archives: tuple[str], as-sexp: bool, env: dict) frozen; Result(exit: int, data: any, diagnostics: tuple[Diagnostic]) frozen; Handler = (args: Namespace, ctx: Ctx) -> Result; LegacyInputError(path, reason); diag, ok, fail, read-legacy, load-model, load-world, fresh-state, save-world-state, write-in-root, arg-path(rel) -> str, write-arg(ctx, rel, text) -> str, now-of(env) -> str, check-env(env) -> dict
  - `f-check-env`: check-env(env) -> dict; entry tests.adapters.commands_common:env-keys
  - `f-now-of`: now-of(env) -> str; entry taskdagger.commands.common:now-of
  - `f-load-model`: load-model(ctx: Ctx) -> tuple[Model, list[Diagnostic]]; entry tests.adapters.commands_common:model-contracts
- `c-commands-contract`: provider task `c-commands-contract`, status frozen
  - artifacts: src/taskdagger/commands/contract.hy, tests/adapters/commands_contract.hy
  - signature: HANDLERS: dict[str, Handler]
  - `f-contract-handlers`: sorted(HANDLERS) of the contract module; entry tests.adapters.commands_contract:handler-names
  - `f-k-lint`: k-lint(args, ctx) -> Result(data: LintReport counts, diagnostics); entry tests.adapters.commands_contract:run-cli-codes
  - `f-k-freeze`: k-freeze(args, ctx) -> Result; entry tests.adapters.commands_contract:run-cli-script
  - `f-k-break`: k-break(args, ctx) -> Result; entry tests.adapters.commands_contract:run-cli-codes-in-copy
- `c-commands-exec`: provider task `c-commands-exec`, status frozen
  - artifacts: src/taskdagger/commands/exec.hy, tests/adapters/commands_exec.hy
  - signature: HANDLERS: dict[str, Handler]
  - `f-exec-handlers`: sorted(HANDLERS) of the exec module; entry tests.adapters.commands_exec:handler-names
  - `f-e-record-evidence`: e-record-evidence(args, ctx) -> Result; entry tests.adapters.commands_exec:run-cli-script
  - `f-e-report-done`: e-report-done(args, ctx) -> Result; entry tests.adapters.commands_exec:run-cli-script
  - `f-e-complete`: e-complete(args, ctx) -> Result; entry tests.adapters.commands_exec:run-cli-script
- `c-commands-query`: provider task `c-commands-query`, status frozen
  - artifacts: src/taskdagger/commands/query.hy, tests/adapters/commands_query.hy
  - signature: HANDLERS: dict[str, Handler]; every handler (args, ctx) -> Result
  - `f-query-handlers`: sorted(HANDLERS) of the query module; entry tests.adapters.commands_query:handler-names
  - `f-q-ready`: q-ready(args, ctx) -> Result(data: list[task-id]); entry tests.adapters.commands_query:run-cli
  - `f-q-task`: q-task(args, ctx) -> Result(data: plist with :id :status :deps :artifacts); entry tests.adapters.commands_query:run-cli-codes
  - `f-q-completion-report`: q-completion-report(args, ctx) -> Result; entry tests.adapters.commands_query:run-cli-codes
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
- `d-aar`: provider task `d-aar`, status frozen
  - artifacts: design/skill/aar.tdg, skill/references/aar.md
  - signature: (no signature)
- `d-economics`: provider task `d-economics`, status frozen
  - artifacts: design/skill/economics.tdg, skill/references/economics.md
  - signature: (no signature)
- `d-executor`: provider task `d-executor`, status frozen
  - artifacts: design/skill/executor.tdg, skill/references/executor.md
  - signature: (no signature)
- `d-handoff`: provider task `d-handoff`, status frozen
  - artifacts: design/skill/handoff.tdg, skill/references/handoff.md
  - signature: (no signature)
- `d-orchestrator`: provider task `d-orchestrator`, status frozen
  - artifacts: design/skill/orchestrator.tdg, skill/references/orchestrator.md
  - signature: (no signature)
- `d-readme`: provider task `d-readme`, status frozen
  - artifacts: design/readme.tdg, README.md, skill/llms.txt
  - signature: (no signature)
- `d-verification`: provider task `d-verification`, status frozen
  - artifacts: design/skill/verification.tdg, skill/references/verification.md
  - signature: (no signature)
- `d-wash`: provider task `d-wash`, status frozen
  - artifacts: design/skill/wash.tdg, skill/references/wash.md, skill/wash/v2-wash.md
  - signature: (no signature)
- `d-workers`: provider task `d-workers`, status frozen
  - artifacts: design/skill/workers.tdg, skill/references/workers.md
  - signature: (no signature)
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
### c-doclint

- Owner: `c-doclint`, artifacts src/taskdagger/doclint.hy
- Signature: doc-lint(path: str, headings: list[str], budget: int|None, skill-root: str = 'skill', terms: dict|None = None) -> list[Diagnostic]
- Invariant: Headings are Markdown ATX headings of any level, compared by exact text.
- Invariant: References are markdown link targets and backticked paths whose first folder is references or scripts, resolved against skill-root.
- Invariant: Words are whitespace-separated tokens outside code fences; budget None means no budget.
- Invariant: Reserved terms: c-package scan-reserved over the file text with terms (None means c-package's default terms); each PK001 becomes DL003 with subject the term. doclint imports c-package at load; no local fallback scan.
- Invariant: Codes, all errors: DL001 required heading missing (subject the heading), DL002 referenced file missing (subject the reference as written), DL003 reserved term (subject the term), DL004 over word budget (subject the path), DL005 a line repeated verbatim on the next non-blank line (subject 'path:LINE' of the repeat), DL006 truncated: no trailing newline or an unclosed code fence (subject the path).
- Invariant: Missing path raises FileNotFoundError; a non-str path, non-list headings or a budget that is neither int nor None raises TypeError.
  - `f-doc-lint`: doc-lint(path, headings, budget, skill-root='skill', terms=None) -> list[Diagnostic]; entry taskdagger.doclint:doc-lint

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

### c-package

- Owner: `c-package`, artifacts src/taskdagger/package.hy, tests/adapters/package.hy
- Signature: build-bundle(skill-dir: str, out-path: str|None, reserved-terms: dict[str,str] = {"chl": "CHL companion"}, check: bool = False) -> (list[Diagnostic], Bundle|None); Bundle(path: str, files: tuple[str], manifest: dict)
- Invariant: Scans run on every file before anything is written; any error diagnostic means no bundle is written and None is returned.
- Invariant: check=True runs every scan and the manifest build, writes nothing, and returns (diagnostics, None); it is the gate before shipping, and shipping is only of a bundle rebuilt after the last skill edit.
- Invariant: Reserved terms match case-insensitively as whole tokens ([A-Za-z0-9]+ runs) in every file name and in every text file's content.
- Invariant: A file is text when it decodes as UTF-8 and holds no NUL byte; other files are binary and skip the content scans but not the name scan.
- Invariant: Base64 scan: a text file holding a run of 200 or more base64 characters ([A-Za-z0-9+/=]) is refused.
- Invariant: Home path scan: /home/<name>/, /root/, /Users/<name>/ and C:\Users\ (either slash) are refused in text files.
- Invariant: Zip entries are sorted, timestamps fixed at 1980-01-01, so the same input gives byte-identical bundles.
- Invariant: out-path names NAME.skill, a zip with the extension renamed; build-bundle also writes NAME.aimpack beside it (the aimpack format, dc-aimpack) and NAME.aimpack.txt as a hardlink to it. Only skill/ is bundled: the design suite and test projects never are. The .skill is committed; the aimpack outputs are untracked.
- Invariant: reflect-plugin(bundle, plugin-dir, check) writes the bundle's files into the plugin copy and removes files the bundle no longer holds; it never reads the plugin copy as a source. With check true it writes nothing and gives PK010 (error, subject = the differing path) for each file that differs, is missing or is extra.
- Invariant: The bundle stores its manifest as manifest.tdg, one canonical s-expression (skill-manifest :name N :description D :files (F ...) :tools (T ...)) with every value a string; no JSON (dc-json-ban).
- Invariant: The manifest lists every file in the skill dir's references folder ending .py or .hy as a tool with its path relative to the skill dir; the skill file (the view of template t-skill) tells agents to run tools, never read their source.
- Invariant: Diagnostic codes: PK001 reserved term in content (subject 'path:term'), PK002 reserved term in a file name, PK003 base64 payload in a text file, PK004 hard-coded home path, PK005 the skill file missing or without name/description frontmatter, PK006 skill dir missing, PK010 plugin copy differs from the bundle.
  - `f-build-bundle`: build-bundle(skill-dir, out-path, reserved-terms, check) -> (diags, Bundle|None); entry tests.adapters.package:bundle-of
  - `f-scan-reserved`: scan-reserved(name: str, text: str|None, terms: dict) -> list[Diagnostic]; entry taskdagger.package:scan-reserved
  - `f-scan-base64`: scan-base64(name: str, data: bytes) -> list[Diagnostic]; binary data returns []; entry tests.adapters.package:scan-base64-of
  - `f-scan-home-paths`: scan-home-paths(name: str, text: str) -> list[Diagnostic]; entry taskdagger.package:scan-home-paths
  - `f-list-tools`: list-tools(files: list[str]) -> list[str] (sorted); entry taskdagger.package:list-tools
  - `f-reflect-plugin`: reflect-plugin(bundle: Bundle, plugin-dir: str, check: bool = False) -> list[Diagnostic]; entry tests.adapters.package:reflect-of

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

### c-t5-docs-run

- Owner: no build task
- Signature: (no signature)
- Invariant: []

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

### f-archive-paths

- Owner: `c-cli`, artifacts src/taskdagger/cli.hy, src/taskdagger/__main__.py, scripts/taskdagger-cli.py, src/taskdagger/commands/purposes.hy, tests/adapters/cli.hy, tests/data/t5/make_minis.py
- Signature: archive-paths(root: str, flags: list[str], env: dict) -> tuple[str]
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

### f-collect-macros

- Owner: `c-expand`, artifacts src/taskdagger/expand.hy, tests/adapters/expand.hy
- Signature: collect-macros(model: Model) -> tuple[MacroTable, list[Diagnostic]]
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

### f-e-complete

- Owner: `c-commands-exec`, artifacts src/taskdagger/commands/exec.hy, tests/adapters/commands_exec.hy
- Signature: e-complete(args, ctx) -> Result
- Invariant: []

### f-e-record-evidence

- Owner: `c-commands-exec`, artifacts src/taskdagger/commands/exec.hy, tests/adapters/commands_exec.hy
- Signature: e-record-evidence(args, ctx) -> Result
- Invariant: []

### f-e-report-done

- Owner: `c-commands-exec`, artifacts src/taskdagger/commands/exec.hy, tests/adapters/commands_exec.hy
- Signature: e-report-done(args, ctx) -> Result
- Invariant: []

### f-emit

- Owner: `c-cli`, artifacts src/taskdagger/cli.hy, src/taskdagger/__main__.py, scripts/taskdagger-cli.py, src/taskdagger/commands/purposes.hy, tests/adapters/cli.hy, tests/data/t5/make_minis.py
- Signature: emit(result: Result, as-sexp: bool, view: Callable|None, stdout, stderr) -> int (final exit code)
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

### f-export-schema

- Owner: `c-schema-export`, artifacts src/taskdagger/schema_export.hy, tests/adapters/schema_export.hy
- Signature: export-schema(vocab: Vocab) -> Node
- Invariant: []

### f-file-aar

- Owner: `c-aar`, artifacts src/taskdagger/aar.hy, src/taskdagger/vocab/aar.tdg, tests/adapters/aar.hy
- Signature: file-aar(root: str, text: str, now=utc-now) -> str root-relative path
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

### f-graph-of

- Owner: `c-views`, artifacts src/taskdagger/views.hy, tests/adapters/views.hy
- Signature: graph-of(source: Model|Plan, view: str) -> Graph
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

### f-make-ctx

- Owner: `c-cli`, artifacts src/taskdagger/cli.hy, src/taskdagger/__main__.py, scripts/taskdagger-cli.py, src/taskdagger/commands/purposes.hy, tests/adapters/cli.hy, tests/data/t5/make_minis.py
- Signature: make-ctx(ns: Namespace, env: dict) -> (Ctx, list[Diagnostic])
- Invariant: []

### f-match-quote

- Owner: `c-cite`, artifacts src/taskdagger/cite.hy, tests/adapters/cite.hy
- Signature: match-quote(quote: str, text: str) -> bool
- Invariant: []

### f-me-work-order

- Owner: `c-multiedit`, artifacts src/taskdagger/multiedit.py, tests/t5/test_multiedit.py, tests/t5/test_multiedit_v2.py, tests/adapters/multiedit.hy
- Signature: main(['edit', '--work-order', F, ...])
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

### f-provenance-check

- Owner: `c-lint-provenance`, artifacts src/taskdagger/lint_provenance.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: []

### f-q-completion-report

- Owner: `c-commands-query`, artifacts src/taskdagger/commands/query.hy, tests/adapters/commands_query.hy
- Signature: q-completion-report(args, ctx) -> Result
- Invariant: []

### f-q-ready

- Owner: `c-commands-query`, artifacts src/taskdagger/commands/query.hy, tests/adapters/commands_query.hy
- Signature: q-ready(args, ctx) -> Result(data: list[task-id])
- Invariant: []

### f-q-task

- Owner: `c-commands-query`, artifacts src/taskdagger/commands/query.hy, tests/adapters/commands_query.hy
- Signature: q-task(args, ctx) -> Result(data: plist with :id :status :deps :artifacts)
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

### f-records-dir

- Owner: `c-tree`, artifacts src/taskdagger/tree.hy, tests/adapters/tree.hy
- Signature: records-dir(root: str) -> str
- Invariant: []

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

### f-resolve-slot

- Owner: `c-wash`, artifacts src/taskdagger/wash.hy, tests/adapters/wash.hy
- Signature: resolve-slot(manifest: dict|None = None, root: str = '.') -> Slot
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

### f-terms-check

- Owner: `c-lint-terms`, artifacts src/taskdagger/lint_terms.hy
- Signature: check(model: Model, reserved: tuple[str, ...] = ('chl',)) -> list[Diagnostic]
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

### f-verify-claims

- Owner: `c-cite`, artifacts src/taskdagger/cite.hy, tests/adapters/cite.hy
- Signature: verify-claims(model: Model, fetch: Callable = default-fetch, cache: str|None = None, now: str|None = None) -> tuple[list[CiteResult], list[Diagnostic]]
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

Contract `v-t5-docs-run`:
```lisp
(fixture "chunk docs clean" :input (:root "skill") :expected-output ())
(fixture "defect reported with member" :input (:root "tests/data/t5/docs-run-broken") :expected-output (("d-orchestrator" "DL006" "tests/data/t5/docs-run-broken/references/orchestrator.md")) :notes "a copy of skill/ in which the first member's file has its trailing newline removed")
(fixture "missing root" :input (:root "tests/data/t5/absent") :expected-error FileNotFoundError)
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
Test path: tests/t5/test_verify_docs_run.py
- Tests are part of this task, not a follow-up: the task is not done until they pass. They cover only this task's own artifacts (tests/t5/test_verify_docs_run.py, tests/adapters/t5_docs_run.hy).
- Test scope: assert over your own artifacts only. Do not scan directories other tasks will write into: a test that asserts the exact contents of a shared directory fails the moment a later task adds a file. Where you own a repo-wide invariant (a layout contract), assert the invariant (superset, boundary), not a snapshot of current contents.
- The contract fixtures are the floor of your test suite, not the ceiling: beyond them, write unit tests for internal correctness, meaning state transitions, side effects, sub-component interactions and semantic alignment with the conventions.
- Prefer tests that set up a realistic condition with exactly one provably correct outcome, so any deviation, from any failure mode anticipated or not, registers as a failure: one correct alignment state, infinitely many detectable wrongs. Avoid tests that only check whether one specific thing went wrong one specific way.

## Write Safety
- Write existing files atomically: write a temporary file, then rename it.
- If write, swap and cleanup fit in one tool call, write atomically everywhere. If the swap needs a separate call, use atomic writes strategically: every tool call re-sends your whole context, so a separate swap roughly doubles the write's token cost; weigh your token, quota and context situation first.
- For a very large write that quota or tokens could cut off midway, split it into several smaller appends or parts, so an interruption loses one part, not the whole operation.

## Chunk Context
- Chunk: `c-t5-docs-run`
- Members: `d-aar`, `d-economics`, `d-executor`, `d-handoff`, `d-orchestrator`, `d-readme`, `d-verification`, `d-wash`, `d-workers`
- Boundary contracts: none
- Cross-chunk stubs consumed: none
- Verification task: `v-t5-docs-run`

## Files
This order is generated from the tree alone, so it lists no file: read each artifact before you change it.

## Spec Citations
- wt-skill
  text: Tell the agent how to run each phase: concise, modular reference files, procedure only where tools cannot enforce it.
  why chain: wt-skill -> w-design-first -> w-isolation -> w-surface
- w-design-first
  text: Building without a settled design turns every misunderstanding into rework. Each part's purpose, interface and failure behaviour is decided and checked before any code for it is written.
- w-isolation
  text: A worker that sees only its own contract, the contracts it depends on and its fixtures cannot couple its code to things it cannot see. Isolation enforces composability without a style guide.
  type 0 source: claude.ai chat aad05add (Python LSP integration), 2026-10-26 t40, Taskdagger Revisions artifact section 2
  type 0 quote: "give the task of writing each function to a separate, isolated subagent"
- w-surface
  text: Items that were noticed once and never written down are the ones that break a build late. At each gate the working context is swept for anything not yet surfaced, and the sweep stops when it runs dry.
  type 0 source: type 0 saved memory (stated)
  type 0 quote: "Context wash stops when it runs dry"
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
- dc-doc-audience
  chose: split-docs-by-audience
  why: Docs split by audience, every one generated from the tree: README.md for humans (view of t-readme); the skill doc (view of t-skill), its references and skill/llms.txt for agents (llms.txt indexes the agent docs, view of t-llms); operator notes that carry a data hazard, such as a wash stop rule, live only on an off-source page, never in the tree, the bundle or the repo working tree. That last item is the one deliberate exception to 'everything derives from the tree', because type 0 ruled it off the source.
  type 0 source: cbtdag session packaging setup, 2026-08-02
  type 0 quote: "human oriented stuff in a simple readme.md, agent oriented stuff in an llms.txt ... human eyes only in a concise pdf"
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
- dc-prose-view
  chose: prose-is-rendered-view
  why: design/prose/ is the render-docs output of the whole suite, declared on the root as a docs view and checked byte for byte by c-derive check-views. Hand edits are overwritten. The earlier hand-written view is replaced by the rendering.
  type 0 source: claude.ai chat 94999792 (Spec linter for citation verification) t52, 2026-10-21
  type 0 quote: "extractive generators that generate human facing dcs from the IR"
- dc-reader-choice
  chose: both-readers-user-picks
  why: Revised (dc-redo-final) after source became ordinary Hy. Hy reads source by default; the root's :reader canonical is the user's choice to keep source in the canonical grammar, which the in-house reader then reads and Hy dual-checks. The in-house reader always checks canonical expanded output, the text identity hashes, so a reader or serializer bug cannot silently change every hash. A token-cost comparison of the two source forms stays a deliverable (d-economics receipts). The tool itself stays in Hy.
  type 0 source: claude.ai chat 94999792 (Spec linter for citation verification) t44.1, 2026-10-21
  type 0 quote: "we'd probably want to compare them ... I almost wanna say just make it an end-user choice"
- dc-redo-core
  chose: executable-homoiconic-core
  why: Renegotiated 2026-12-23 on type 0's rulings (frozen, broken, re-frozen): 09:41 'THE POINT IS HOMOICONICITY', 09:43 'IT FUCKING CUT MACROS?!', 09:48 contracts 'COMPILE DIRECTLY TO FUCKING CONTRACTS', 09:52 human docs generated from the spec, 09:38 wash as a hot-swappable plugin and 'why wouldn't it be sexpr?'. (1) The tree is Hy code. The base language (vocab files plus c-base macros and runtime) is the only tool-side part; project forms are (macro NAME (PARAM ...) BODY) definitions in the tree, reached from the root. (2) Pipeline (c-expand): load by walking from the root, collect macros, macro-expand every reached form to base forms, and compile every contract with fixtures, fixture stub, work-order section and generated doc from the expansion into the expansion dir; nothing there is hand-written. (3) Identity: canonical serializer plus SHA-256 over expanded output only; the freeze hashes expanded output; c-lint-expansion (L601-L604) fails when output differs from re-expansion. (4) Never-eval reversed: hn-eval becomes hn-inert-specs, xn-exec-dags removed, dc-hy and dc-vocab-data rewritten; citations evaluate to verdicts, glosses to sentences, (check ...) predicates run. Hy reads and evaluates; the in-house reader stays as the dual check of canonical text and the user-selectable reader (dc-reader-choice), because type 0 asked for the choice and a token comparison, and a second reader catches grammar drift; it never decides evaluation. (5) Migration: taskdagger's own design/contracts/*.tdg stay the interim source until c-expand is built; unit m-contracts-to-source then moves them to design/modules/ as macro calls with design/macros.tdg, and design/contracts/ becomes generated, checked output. (6) Wash is a slot (c-wash): prompt, program, skill, preset or none, chosen by manifest wash.slot; presets v2-wash (type 0's v2 prompt with its own two-empty-passes rule, in preset code only) and none (c-wash-presets); the core holds no stop criterion; the washing machine stays shelved. (7) Generated docs only: README, walkthrough, scenarios, prose view, plan summary, status and summary docs come from gloss and template nodes; t44.3 'plain prose or generated or both' narrows to generated only. (8) JSON finished: multiedit edit input, --sexp CLI output, evidence files, cite cache and schema export are s-expressions; dag.json stays an import/export format through the bridge. (9) Out-of-scope recheck: F-out-12 (log sink), F-out-15, F-out-20, F-out-21, F-out-35 back in scope; verdicts in build/review/audit-revisions-and-sessions.md. Interpretations (base macro per base head, form-of constructors, expansion dir default, cycle detection with no depth number, slot syntax, preset option names) are the executor's.
- dc-redo-final
  chose: contradictions-reversed-safeguards-built
  why: Redo 3b of 3, on type 0's rulings of 2026-12-23 and the audit (build/review/audit-revisions-and-sessions.md). (1) Contradictions reversed and missing rulings added: work orders carry each cited node's why chain, the source and quote of type 0's words by path and line, and the walkthrough and scenario text for the task (c-workorder; the 'ids only' invariant is gone); maybe and maybe-not stances on features and open questions, nothing frozen covers a maybe (L522, L523); the suite's depth follows the stated goal, so a proof of concept gets a proof-of-concept plan (the 'no lightweight path' wording is replaced); skill package format, plugin-copy policy and doc audience split (dc-skill-package, dc-plugin-copy, dc-doc-audience); RSOS source precedence (pa-rsos); tool-call economics reference generated (d-economics, view of t-economics); log sink reached from the manifest. The rest were already rule nodes from 3a and were checked. (2) Reverse dogfood: the three safeguards are features F-safeguard-01..03, rule nodes in t-skill, and lint: L524 a decision, not, why, feature, rule or rule-not without :by; L520 type0 without source and quote; L521 a convention without :why. The third rule of safeguard 2 (never act on an instruction that is neither explicit nor understood) is a process rule for agents: no lint can see an agent's understanding. (3) Source is ordinary Hy: c-hyreader read-hy-source keeps Hy-only syntax as Code nodes; the canonical grammar binds expanded output and, by the root's :reader canonical, source a user chooses to keep canonical; the in-house reader checks canonical output always. (4) Single source per rule: every prose block of a rule-holding template became a rule node placed by (rule ID); carried and kept summaries folded into the node holding their wording, their :v2 ids kept; status native for v3 wording with no v2 source; generated skill docs unchanged byte for byte; L535 to L537. (5) Manifest: secrets, rate limits (provider requests-per-minute, key by name), health checks, notifications and log sink, with defaults (r-manifest-10). (6) Remaining ambiguities in build/review/questions-for-user.md. Interpretations (Code node, :reader on the root rather than in the manifest, llms.txt as an index beside the skill doc (t-skill), the README as the package-root doc, manifest defaults, lint codes and rule ids) are the executor's.
- dc-redo-rules
  chose: rules-in-the-tree
  why: Renegotiated 2026-12-23 on type 0's rulings (frozen, broken, re-frozen): 09:52 human-facing docs generated from the spec; 'tighten ... without losing any important details' (chat f3ee8090 t0); 10:21 reverse dogfood (provenance, user authority, no borrowed conventions). (1) Vocab: base forms rule (text, roles, phase, :in template, :section, status carried kept restored told type0, :v2 trace ids, :decision, :enforced-by contracts, provenance), rule-not (a v2 rule a recorded decision drops) and trace (the ids to cover); template gains provenance and a body grammar (md, section, rules). (2) Tree: design/skill/*.tdg, one module per skill doc, reached from the root; 423 v2 rules covered: 229 carried (wording in the template's literal blocks), 15 kept where a type 0 ruling changed them (one tree, decompose by default, JSON ban, generated docs, no scores), 86 restored to v2 meaning, 74 code-only now told to agents, 3 brought back from dropped (one root, edges once, gloss grammar), 10 rule-nots, and 6 duplicates merged into the node that covers them (a node's :v2 lists every id it carries). 50 rules type 0 stated in sessions, tagged type0 with quote and source. (3) The skill docs and skill/wash/v2-wash.md are template views on the root (c-derive kind template); v3 doc text that contradicted type 0 was corrected in the templates: the stop rule in aar.md's worked example and design-phase's exit gate (data hazard), the open sweep put to type 0, JSON in evidence, state, freeze record, --json and multiedit edits, multiedit limited to more than two files. New doc t-wash (d-wash). (4) The v2-wash preset's prompt is type 0's v2 prompt verbatim; its closing rule stays in preset code only, and check-preset Y008 no longer flags the word stop, which the prompt uses as encouragement. (5) c-lint-rules (L530-L534) fails when a trace id is uncovered or covered twice, so a rule can never be lost silently again; check_tdg runs it now. (6) d-* docs contracts check generation (check-views D010 and D011 via v-t5-docs-*) instead of word budgets; headings come from the templates. Interpretations (rule statuses, section placement, merged duplicates, wording of code-only rules, Y008 word list, no header line on template views) are the executor's. Open for type 0: procedure-first execution (TypeSafe chat t31) was not added because it may belong to delegation rather than taskdagger.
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
- t-aar
  doc: Skill doc skill/references/aar.md, generated (dc-redo-rules).
- t-design-phase
  doc: Skill doc skill/references/design-phase.md, generated (dc-redo-rules).
- t-economics
  doc: Skill doc skill/references/economics.md, generated (dc-redo-final).
- t-executor
  doc: Skill doc skill/references/executor.md, generated (dc-redo-rules).
- t-handoff
  doc: Skill doc skill/references/handoff.md, generated (dc-redo-rules).
- t-llms
  doc: Agent index of the skill docs, generated (dc-doc-audience). It holds no behavioural rules; its md blocks are descriptive glosses of the tree.
- t-orchestrator
  doc: Skill doc skill/references/orchestrator.md, generated (dc-redo-rules).
- t-readme
  doc: Human README of the package, generated (dc-doc-audience). It holds no behavioural rules; its md blocks are descriptive glosses of the tree.
- t-skill
  doc: Skill doc skill/SKILL.md, generated (dc-redo-rules).
- t-verification
  doc: Skill doc skill/references/verification.md, generated (dc-redo-rules).
- t-wash
  doc: Skill doc skill/references/wash.md, generated (dc-redo-rules).
- t-wash-v2-prompt
  doc: The v2-wash preset prompt, verbatim.
  type 0 source: cbtdag v2 wash reference doc; session cbtdag skill packaging setup, 2026-08-02
  type 0 quote: "I don't wanna change anything about the wash in this repo (it's great as it is)"
- t-work-order
  doc: The worker-facing wording of every work order (c-workorder), generated into the package so any project's orders use it (dc-fix6-b). Each ## section is a work-order section; each ### heading names one slot the generator fills; {name} marks a value the generator puts in.
- t-workers
  doc: Skill doc skill/references/workers.md, generated (dc-redo-rules).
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
- w-checkable
  text: Specs fail quietly when their statements cannot be checked: undefined terms, dangling references, claims with no source, prose that names fields the schema lacks. Every statement in the tree is addressable and every reference is checked by code.
- wt-cli
  text: Expose every capability as a command with --sexp output (one canonical s-expression), one dispatcher, and modules that stay importable.
  why chain: wt-cli -> w-agent-first
- w-agent-first
  text: Almost every file this system reads or writes is read by an agent, not a person. Formats are built for exact parsing and low token cost; human-facing documents are generated from them.
  type 0 source: type 0 saved memory (stated)
  type 0 quote: "Formats agents read/write optimized for token efficiency and AI ergonomics, not humans"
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
- wt-hash
  text: Give every contract a reproducible identity: recipe v2 over the canonical s-expression serialization of the hash-bearing subset, the same for a legacy JSON contract through the bridge, and a signature-only hash for near misses; record the hash at freeze.
  why chain: wt-hash -> w-durable
- wt-lint
  text: Check the tree: references resolve, ids and terms are declared once, nothing cycles, every what serves a why and every how a what, every not has a reason and a revisit condition and is not silently reintroduced, contract structure follows the design/13 rules, scenarios and the walkthrough cover the spec, and names follow the naming rule.
  why chain: wt-lint -> w-checkable -> w-why-survives -> w-design-first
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

