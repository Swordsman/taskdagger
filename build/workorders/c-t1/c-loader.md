# Work Order: c-loader

Generated: suite 63a295f467619c3b

## Contract Hash
Full: 1df44329a621a54b25115b4e1e26c55bcaa4fd95ee8df45ddde3b25690bab630
Short: 1df44329a621a54b
Archive: not consulted; build from scratch.

## Task
- ID: `c-loader`
- Kind: build
- Description: Loads a suite by walking from its root (c-tree): the root file, then each :contains file in order; checks every form against the vocabulary, indexes ids and terms; never stops at the first error.
- Artifacts: src/taskdagger/loader.hy
- Yours to create or modify: src/taskdagger/loader.hy, tests/t1/test_loader.py, tests/data/t1/, tests/data/t1/clean, tests/data/t1/dup-id, tests/data/t1/one-bad-file, tests/data/t1/no-header, tests/data/t1/orphan-load
- Shared, read only (an earlier task creates them; if one is absent when you need it, report STUCK): tests/data/t1/absent
- Chunk: `c-t1`

## Acceptance Criteria
Run every command from the project folder, the folder that holds design/.
1. Every fixture passes: `taskdagger --suite design contract-validate ID` reports every fixture ok for each of f-load-suite, f-load-texts, f-load-forms.
2. The tests at tests/t1/test_loader.py pass, run with the test command the Semantic Conventions give; they include every fixture above plus tests of your own.
3. You do not edit design/: `taskdagger --suite design expand --check` and `taskdagger --suite design lint` still report no errors.
4. Your code uses only the contracts listed under Dependency Contracts and Referenced Contracts, the standard library and what the Semantic Conventions allow.
5. You create or modify only the paths listed as yours under Task.

## Mode
validated: every fixture of the contracts above must pass before you report done.

## Contract
Frozen. Implement exactly these; they are the whole specification.

```lisp
(contract c-loader
  :level module
  :maturity frozen
  :for (wt-model)
  :covers ("F-loader-01" "F-loader-02")
  :interface (interface
               :description "Loads a suite by walking from its root (c-tree): the root file, then each :contains file in order; checks every form against the vocabulary, indexes ids and terms; never stops at the first error."
               :signature (-> (bundle :root Str) (bundle :model Model :diagnostics DiagList))
               :invariants ("load-suite calls c-tree read-root, loads exactly the reached-files in order and appends c-tree orphans; it never lists the folder for members. Root diagnostics (M003, M004, M007, M008, M009) and orphan M010 are load diagnostics. Model.files is the reached-files tuple." "load-texts and load-forms take an in-memory file set, closed by construction: the root is the entry named suite.tdg, else the first entry holding a suite form; when that suite form has :contains, every other entry it does not list is M010 and every listed name that is absent is M008; without :contains no reachability check runs."
                             "inventory-decision joins the heads allowed at top level."
                             "source is read by the root's :reader: hy (default) reads every reached file with c-hyreader read-hy-source; canonical reads with c-reader read-text and runs dual-check, and a file that leaves the canonical grammar is M011 (error, subject = file). The reader comes from the parsed root suite form, never from a text match (dc-fix6-A): load-suite takes c-tree Root.reader; load-texts reads its in-memory root entry with Hy (a suite form is plain, so both readers agree on it) and takes that suite form's :reader, so a :reader on any line of the form counts and one inside a comment does not."
                             "load-suite returns a Model even when there are errors; forms that fail check-form are still indexed when their id is readable."
                             "A ReadError in one file becomes one diagnostic with the ReadError code and that file's other forms are skipped; other files still load."
                             "A top-level form whose vocab layer is meta is refused with M005 unless its head is one of suite, term, phase, open-question, scenario, walk, convention, feature, inventory-decision, macro, template, trace; every other meta form (cite, fixture, interface, contains and the like) appears only nested (subject = head)."
                             "Project macro calls (dc-reneg-build1): load-forms first collects the NAME of every top-level (macro NAME ...) form in the reached files. A top-level form whose head is one of those names and not a base head is a macro call: it is kept in source order but not checked with check-form (no V001) and not indexed; its ids exist only after expansion, where c-expand checks the expanded forms (X005 when the head never reaches a base head). Lint takes this model, so it accepts the same heads and checks the expanded output separately. c-vocab check-form stays a pure vocab check."
                             "M001 duplicate id (subject = id, message names both files), M002 duplicate term (subject = term), M003 no root (subject None), M004 more than one suite header, M005 meta form at top level; M007 to M010 come from c-tree."
                             "Adapters that take :texts read it as a flat list name text name text ... and build the dict; a list of odd length raises TypeError."
                             "Test suites under tests/data/t1/ (every on-disk suite has ROOT/suite.tdg; a single-file suite is that file): clean = suite.tdg (header :contains (\"why.tdg\")) + why.tdg holding one why (c-tree M007: suite.tdg holds only its suite form); dup-id = suite.tdg (header :contains (\"a.tdg\" \"b.tdg\")), a.tdg ((why w1 ...)) and b.tdg ((why w1 ...)); one-bad-file = suite.tdg (header :contains (\"bad.tdg\")) + bad.tdg holding \"(why w1\"; no-header = a.tdg with one why and no suite.tdg; orphan-load = clean plus stray.tdg holding one why; fixture-suite = suite.tdg with header + (contract f-add :level function :maturity frozen :interface (interface :entry \"tests.adapters.fixtures:add2\")) with fixtures (:a 1 :b 2) -> 3 and (:a 2 :b 2) -> 4."
                             "Ids are compared as plain strs, so the symbol a and the string \"a\" are the same id."
                             "load-texts(dict name->text) behaves exactly like load-suite over files with those names, for tests."
                             "load-suite and load-texts read their texts into forms and call load-forms; load-forms(dict name->list of nodes) does all indexing and checking, so forms from any source (the CLI legacy path: bridge load-json-forms) load the same way (dc-loader-forms)."
                             "c-loader is the source reader and stays pure (dc-reneg-build6): a contract written as a project macro call is not in its Model. A reader that needs every contract, or derives output from the tree, reads the expanded model, which is loaded through load-suite and then expanded.")
               :side-effects (reads-files))
  :hierarchy (contains f-load-suite f-load-texts f-load-forms)
  :task (task
          :kind build
          :test-path "tests/t1/test_loader.py"
          :artifacts ("src/taskdagger/loader.hy")))
(contract f-load-suite
  :level function
  :maturity frozen
  :interface (interface
               :signature "load-suite(root: str, vocab: Vocab|None = None) -> tuple[Model, list[Diagnostic]]"
               :side-effects (reads-files)
               :entry "tests.adapters.loader:load-codes")
  :fixtures ((fixture "clean suite" :input (:root "tests/data/t1/clean") :expected-output ()) (fixture "duplicate id across files"
                                                                                                :input (:root "tests/data/t1/dup-id")
                                                                                                :expected-output ((Diagnostic :code "M001" :severity error :subject "w1")))
              (fixture "read error isolated"
                :input (:root "tests/data/t1/one-bad-file")
                :expected-output ((Diagnostic :code "R001" :severity error :subject "bad.tdg")))
              (fixture "no header"
                :input (:root "tests/data/t1/no-header")
                :expected-output ((Diagnostic :code "M003" :severity error)))
              (fixture "file the root does not reach"
                :input (:root "tests/data/t1/orphan-load")
                :expected-output ((Diagnostic :code "M010" :severity error :subject "stray.tdg")))
              (fixture "missing root"
                :input (:root "tests/data/t1/absent")
                :expected-error FileNotFoundError)))
(contract f-load-texts
  :level function
  :maturity frozen
  :interface (interface
               :signature "load-texts(texts: dict[str, str], vocab: Vocab|None = None) -> tuple[Model, list[Diagnostic]]"
               :entry "tests.adapters.loader:load-texts-codes")
  :fixtures ((fixture "nested cite at top level" :input (:texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (cite :quote \"q\")")) :expected-output ((Diagnostic :code "M005" :severity error :subject "cite"))) (fixture "duplicate term"
                                                                                                                                                                                                                                     :input (:texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (term x :cat form :text \"a\") (term x :cat form :text \"b\")"))
                                                                                                                                                                                                                                     :expected-output ((Diagnostic :code "M002" :severity error :subject "x")))
              (fixture "bind ports are not ids"
                :input (:texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-m :level module :maturity provisional :hierarchy (contains f-a f-b) :ordering (sequence f-a f-b) :references (refs (bind (from f-a :port x) (to f-b :port y)) (bind (from f-a :port z) (to f-b :port w)))) (contract f-a :level function :maturity provisional) (contract f-b :level function :maturity provisional)"))
                :expected-output ()
                :notes "from and to name a contract by reference; they are never addressable, so two binds from f-a give no M001")
              (fixture "unlisted in-memory file"
                :input (:texts ("suite.tdg" "(suite s :title \"t\" :version \"1\" :status draft :contains (\"a.tdg\"))"
                                 "a.tdg"
                                 "(why w1 :term a :text \"x\")"
                                 "b.tdg"
                                 "(why w2 :term b :text \"y\")"))
                :expected-output ((Diagnostic :code "M010" :severity error :subject "b.tdg")))
              (fixture "project macro and its call"
                :input (:texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (macro leaf (id) :doc \"d\" (form-of \"contract\" id :level (sym \"function\") :maturity (sym \"provisional\"))) (leaf f-a)"))
                :expected-output ()
                :notes "macro is allowed at top level (M005) and its call head gives no V001")
              (fixture "reader on a continuation line"
                :input (:texts ("suite.tdg" "(suite s :title \"t\" :version \"1\" :status draft\n  :reader canonical :contains (\"a.tdg\"))"
                                 "a.tdg"
                                 "(why w1 :term a :text \"x\" :aspirational [true])"))
                :expected-output ((Diagnostic :code "R006" :severity error :subject "a.tdg") (Diagnostic
                                                                                               :code "M008"
                                                                                               :severity error
                                                                                               :subject "a.tdg"))
                :notes "the canonical reader refuses brackets; the file that fails to read is then absent")
              (fixture "odd-length texts"
                :input (:texts ("x"))
                :expected-error TypeError
                :notes "odd-length list")))
(contract f-load-forms
  :level function
  :maturity frozen
  :interface (interface
               :signature "load-forms(named: dict[str, list[Node]], root: str = '.', vocab: Vocab|None = None) -> tuple[Model, list[Diagnostic]]"
               :side-effects (none)
               :entry "tests.adapters.loader:load-forms-codes")
  :fixtures ((fixture "forms load like text" :input (:texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (term x :cat form :text \"a\") (term x :cat form :text \"b\")")) :expected-output ((Diagnostic :code "M002" :severity error :subject "x")) :notes "adapter reads each text with read-text into forms, calls load-forms with name -> forms, returns the diagnostics") (fixture "named must be a dict"
                                                                                                                                                                                                                                                                                                                                                                                                 :input (:raw ("x"))
                                                                                                                                                                                                                                                                                                                                                                                                 :expected-error TypeError
                                                                                                                                                                                                                                                                                                                                                                                                 :notes "adapter passes :raw straight to load-forms")))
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
- `c-tree`: provider task `c-tree`, status frozen
  - artifacts: src/taskdagger/tree.hy, tests/adapters/tree.hy
  - signature: (-> (bundle :root Str) (bundle :root-info Root :diagnostics DiagList))
  - `f-read-root`: read-root(root: str, vocab: Vocab|None = None) -> tuple[Root|None, list[Diagnostic]]; entry tests.adapters.tree:root-summary
  - `f-reached-files`: reached-files(root-info: Root) -> list[str]; entry tests.adapters.tree:reached
  - `f-orphans`: orphans(root: str, root-info: Root) -> list[Diagnostic]; entry tests.adapters.tree:orphan-codes
  - `f-records-dir`: records-dir(root: str) -> str; entry taskdagger.tree:records-dir
  - `f-freeze-record`: freeze-record(root: str, root-info: Root|None = None) -> tuple[dict[str, dict], list[Diagnostic]]; entry tests.adapters.tree:freeze-summary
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
### c-aliases

- Owner: `c-aliases`, artifacts src/taskdagger/aliases.hy, tests/adapters/aliases.hy
- Signature: (-> (bundle :dag Dict :allow-conflict Bool) (bundle :dag Dict :diagnostics DiagList))
- Invariant: Alias table, rows in this order, canonical <- aliases. task: contract_ids <- order-preserving union of contract_ids, metadata.contracts.provides, metadata.contracts.requires (metadata.contracts is kept, it carries the provides/requires split); chunk_id <- metadata.chunk_id. chunk: members <- member_task_ids, task_ids; boundary_contracts <- boundary_contract_ids. contract: contract_maturity <- maturity; parties.provider <- from (scalar, or first of a list); parties.consumers <- to (a scalar becomes a one-item list); definition.signature <- type_signature; definition.invariants <- invariants; definition.side_effects <- side_effects.
- Invariant: Maturity values renegotiating and violated become broken (orchestrator.md shape, HX-021); observed, provisional, frozen, broken pass; any other value is U004.
- Invariant: Output is canonical only: alias keys are removed after mapping, canonical keys hold the chosen value. The input is never mutated.
- Invariant: Conflict: two spellings both non-empty with different values. The canonical spelling wins. Without allow-conflict it is U001 error; with allow-conflict U001 warning. Deliberate deviation from the plugin (b8abf39), which preferred frozen for maturity: freezing on a disputed value would unlock parallel work on disputed data.
- Invariant: allow-conflict is a parameter; only the CLI reads TASKDAGGER_ALLOW_SCHEMA_CONFLICT=1 and passes it in. This module never reads the environment.
- Invariant: Empty values (None, "", [], {}) never conflict and never count as a source.
- Invariant: Diagnostics in table order per entity, entities in file order (tasks, chunks, contracts). Subject is 'ENTITY ID FIELD', e.g. 'contract c parties.provider'.
- Invariant: Codes: U001 conflicting spellings; U002 info, an alias supplied the canonical value; U003 warning, maturity renegotiating or violated mapped to broken (replaces U002 for that field); U004 error, unknown maturity value (left unchanged); U005 error, a field that must be a list or object has another JSON type (left unchanged).
- Invariant: schema-check counts, for HX-013: tasks; tasks with non-empty contract_ids before and after normalise; contract-ready tasks before and after, where contract-ready = non-empty contract_ids and every id in metadata.contracts.requires names a contract whose contract_maturity is frozen; per-row mapped counts (entities where U002 or U003 fired), keys 'ENTITY/FIELD' e.g. task/chunk_id; conflict count.
- Invariant: Canonical contract shape (contracts.md, F-vocab-12): required id, name, type in interface|schema|behavioral, parties{provider, consumers}, definition{description, signature unless type is behavioral, side_effects}, contract_maturity in observed|provisional|frozen|broken; optional scope in internal|boundary, fixtures, stub{path, language}, provenance, verification_strategy in type_check|schema_validation|test_assertion|human_review, blocking, contract_hash, verification_history, libraries. side_effects must be non-empty; no side effects is written ["none"]. Each fixture: label and input required, exactly one of expected_output and expected_error, optional auto_generated and notes.
- Invariant: check-contract-json codes: U010 required field missing, U011 side_effects empty, U012 fixture without label or input, U013 fixture with both or neither expectation, U014 enum value outside its set. Subject 'contract ID FIELD' or 'contract ID fixtures[N]' (0-based).
  - `f-normalise`: normalise(dag: dict, allow-conflict: bool = False) -> tuple[dict, list[Diagnostic]]; entry tests.adapters.aliases:normalise-json
  - `f-schema-check`: schema-check(dag: dict, allow-conflict: bool = False) -> SchemaReport(tasks: int, with-contract-ids: tuple[int, int], contract-ready: tuple[int, int], mapped: dict[str, int], conflicts: int, diagnostics: list[Diagnostic]); pairs are (before, after); entry tests.adapters.aliases:schema-check-summary
  - `f-check-contract-json`: check-contract-json(contract: dict) -> list[Diagnostic]; run on a normalised contract; entry tests.adapters.aliases:check-contract-json-text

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

### f-atomic-write

- Owner: `c-fsutil`, artifacts src/taskdagger/fsutil.hy
- Signature: atomic-write(path: str, text: str) -> None
- Invariant: []

### f-check-contract-json

- Owner: `c-aliases`, artifacts src/taskdagger/aliases.hy, tests/adapters/aliases.hy
- Signature: check-contract-json(contract: dict) -> list[Diagnostic]; run on a normalised contract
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

### f-collect-macros

- Owner: `c-expand`, artifacts src/taskdagger/expand.hy, tests/adapters/expand.hy
- Signature: collect-macros(model: Model) -> tuple[MacroTable, list[Diagnostic]]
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

### f-field

- Owner: `c-model`, artifacts src/taskdagger/model.hy
- Signature: field(form: Form, name: str, default=None) -> Node|default
- Invariant: []

### f-find-suite-files

- Owner: `c-fsutil`, artifacts src/taskdagger/fsutil.hy
- Signature: find-suite-files(root: str) -> list[str]
- Invariant: []

### f-format-text

- Owner: `c-diag`, artifacts src/taskdagger/diag.hy
- Signature: format-text(d: Diagnostic) -> str
- Invariant: []

### f-freeze-record

- Owner: `c-tree`, artifacts src/taskdagger/tree.hy, tests/adapters/tree.hy
- Signature: freeze-record(root: str, root-info: Root|None = None) -> tuple[dict[str, dict], list[Diagnostic]]
- Invariant: []

### f-has-errors

- Owner: `c-diag`, artifacts src/taskdagger/diag.hy
- Signature: has-errors(diags: list[Diagnostic]) -> bool
- Invariant: []

### f-ids

- Owner: `c-model`, artifacts src/taskdagger/model.hy
- Signature: ids(node: Node|None) -> list[str]
- Invariant: []

### f-layers-check

- Owner: `c-lint-layers`, artifacts src/taskdagger/lint_layers.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: []

### f-load-expanded

- Owner: `c-expand`, artifacts src/taskdagger/expand.hy, tests/adapters/expand.hy
- Signature: load-expanded(root: str, vocab: Vocab|None = None) -> tuple[Model, list[Diagnostic]]
- Invariant: []

### f-load-json-forms

- Owner: `c-bridge`, artifacts src/taskdagger/bridge.hy, tests/adapters/bridge.hy
- Signature: load-json-forms(path: str, allow-conflict: bool = False) -> tuple[list[SList], list[Diagnostic]]; reads UTF-8 JSON, runs c-aliases normalise (diagnostics kept), then json-to-tree; the loader's entry for *.json (F-bridge-02)
- Invariant: []

### f-load-vocab

- Owner: `c-vocab`, artifacts src/taskdagger/vocab.hy
- Signature: load-vocab(paths: list[str]|None = None) -> Vocab; None loads every *.tdg in the package vocab directory
- Invariant: []

### f-locked

- Owner: `c-fsutil`, artifacts src/taskdagger/fsutil.hy
- Signature: locked(path: str, timeout: float = 10.0) -> context manager
- Invariant: []

### f-normalise

- Owner: `c-aliases`, artifacts src/taskdagger/aliases.hy, tests/adapters/aliases.hy
- Signature: normalise(dag: dict, allow-conflict: bool = False) -> tuple[dict, list[Diagnostic]]
- Invariant: []

### f-orphans

- Owner: `c-tree`, artifacts src/taskdagger/tree.hy, tests/adapters/tree.hy
- Signature: orphans(root: str, root-info: Root) -> list[Diagnostic]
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

### f-schema-check

- Owner: `c-aliases`, artifacts src/taskdagger/aliases.hy, tests/adapters/aliases.hy
- Signature: schema-check(dag: dict, allow-conflict: bool = False) -> SchemaReport(tasks: int, with-contract-ids: tuple[int, int], contract-ready: tuple[int, int], mapped: dict[str, int], conflicts: int, diagnostics: list[Diagnostic]); pairs are (before, after)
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

Contract `f-load-suite`:
```lisp
(fixture "clean suite" :input (:root "tests/data/t1/clean") :expected-output ())
(fixture "duplicate id across files" :input (:root "tests/data/t1/dup-id") :expected-output ((Diagnostic :code "M001" :severity error :subject "w1")))
(fixture "read error isolated" :input (:root "tests/data/t1/one-bad-file") :expected-output ((Diagnostic :code "R001" :severity error :subject "bad.tdg")))
(fixture "no header" :input (:root "tests/data/t1/no-header") :expected-output ((Diagnostic :code "M003" :severity error)))
(fixture "file the root does not reach" :input (:root "tests/data/t1/orphan-load") :expected-output ((Diagnostic :code "M010" :severity error :subject "stray.tdg")))
(fixture "missing root" :input (:root "tests/data/t1/absent") :expected-error FileNotFoundError)
```

Contract `f-load-texts`:
```lisp
(fixture "nested cite at top level" :input (:texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (cite :quote \"q\")")) :expected-output ((Diagnostic :code "M005" :severity error :subject "cite")))
(fixture "duplicate term" :input (:texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (term x :cat form :text \"a\") (term x :cat form :text \"b\")")) :expected-output ((Diagnostic :code "M002" :severity error :subject "x")))
(fixture "bind ports are not ids" :input (:texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (contract c-m :level module :maturity provisional :hierarchy (contains f-a f-b) :ordering (sequence f-a f-b) :references (refs (bind (from f-a :port x) (to f-b :port y)) (bind (from f-a :port z) (to f-b :port w)))) (contract f-a :level function :maturity provisional) (contract f-b :level function :maturity provisional)")) :expected-output () :notes "from and to name a contract by reference; they are never addressable, so two binds from f-a give no M001")
(fixture "unlisted in-memory file" :input (:texts ("suite.tdg" "(suite s :title \"t\" :version \"1\" :status draft :contains (\"a.tdg\"))" "a.tdg" "(why w1 :term a :text \"x\")" "b.tdg" "(why w2 :term b :text \"y\")")) :expected-output ((Diagnostic :code "M010" :severity error :subject "b.tdg")))
(fixture "project macro and its call" :input (:texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (macro leaf (id) :doc \"d\" (form-of \"contract\" id :level (sym \"function\") :maturity (sym \"provisional\"))) (leaf f-a)")) :expected-output () :notes "macro is allowed at top level (M005) and its call head gives no V001")
(fixture "reader on a continuation line" :input (:texts ("suite.tdg" "(suite s :title \"t\" :version \"1\" :status draft\n  :reader canonical :contains (\"a.tdg\"))" "a.tdg" "(why w1 :term a :text \"x\" :aspirational [true])")) :expected-output ((Diagnostic :code "R006" :severity error :subject "a.tdg") (Diagnostic :code "M008" :severity error :subject "a.tdg")) :notes "the canonical reader refuses brackets; the file that fails to read is then absent")
(fixture "odd-length texts" :input (:texts ("x")) :expected-error TypeError :notes "odd-length list")
```

Contract `f-load-forms`:
```lisp
(fixture "forms load like text" :input (:texts ("s.tdg" "(suite s :title \"t\" :version \"1\" :status draft) (term x :cat form :text \"a\") (term x :cat form :text \"b\")")) :expected-output ((Diagnostic :code "M002" :severity error :subject "x")) :notes "adapter reads each text with read-text into forms, calls load-forms with name -> forms, returns the diagnostics")
(fixture "named must be a dict" :input (:raw ("x")) :expected-error TypeError :notes "adapter passes :raw straight to load-forms")
```

## Semantic Conventions
- `cv-paths` (other): Every path in a suite or manifest is relative to the suite root; no absolute or home paths.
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
Test path: tests/t1/test_loader.py
- Tests are part of this task, not a follow-up: the task is not done until they pass. They cover only this task's own artifacts (src/taskdagger/loader.hy).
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
- cv-records
  why: w-one-source and wt-tree: one records dir that the root names keeps every run record reachable from the root (dc-redo-tree).
  rule: ROOT/.taskdagger in any contract means RECORDS, the directory the root's (records :dir ...) names, default .taskdagger (resolved from the root by records-dir). Records are id-keyed s-expression files written by the tool, never authored and never JSON.
- dc-fix6-A
  chose: maturity-in-record-and-runnable-tree
  why: Fix round 6, group A (build/review/r6a.md all findings, r6d blocker 1, r6c-5, r6c-7; shared decisions S1, S2, S5 of the fix6 brief, executor). Contracts are compiled from the one tree and locked to it (wt-expand, 09:48), so their gate outcomes live in the freeze record the gate writes, and the record holds the whole expanded contract's digest; the tree's predicates and citations are code and run (09:41); conventions trace to a type 0 or need node (10:21).
- dc-fix6-b
  chose: plan-state-and-work-orders-follow-the-tree
  why: Fix round 6, group B (reviews r6b-1 to r6b-10, executor brief fix6). Each item restores what the contract or type 0's rulings already said: the lifecycle closes on the project's own design, work-order prose comes from tree nodes (2026-12-23 09:48 and 09:52), paths and settings come from the project folder, the root's records dir and the project's manifest, and the why reaches the worker.
- dc-loader-forms
  chose: inject-forms
  why: c-loader exposes load-forms(dict name -> list of nodes); load-suite and load-texts call it. The CLI's legacy path calls bridge load-json-forms, then load-forms.
- dc-redo-final
  chose: contradictions-reversed-safeguards-built
  why: Redo 3b of 3, on type 0's rulings of 2026-12-23 and the audit (build/review/audit-revisions-and-sessions.md). (1) Contradictions reversed and missing rulings added: work orders carry each cited node's why chain, the source and quote of type 0's words by path and line, and the walkthrough and scenario text for the task (c-workorder; the 'ids only' invariant is gone); maybe and maybe-not stances on features and open questions, nothing frozen covers a maybe (L522, L523); the suite's depth follows the stated goal, so a proof of concept gets a proof-of-concept plan (the 'no lightweight path' wording is replaced); skill package format, plugin-copy policy and doc audience split (dc-skill-package, dc-plugin-copy, dc-doc-audience); RSOS source precedence (pa-rsos); tool-call economics reference generated (d-economics, view of t-economics); log sink reached from the manifest. The rest were already rule nodes from 3a and were checked. (2) Reverse dogfood: the three safeguards are features F-safeguard-01..03, rule nodes in t-skill, and lint: L524 a decision, not, why, feature, rule or rule-not without :by; L520 type0 without source and quote; L521 a convention without :why. The third rule of safeguard 2 (never act on an instruction that is neither explicit nor understood) is a process rule for agents: no lint can see an agent's understanding. (3) Source is ordinary Hy: c-hyreader read-hy-source keeps Hy-only syntax as Code nodes; the canonical grammar binds expanded output and, by the root's :reader canonical, source a user chooses to keep canonical; the in-house reader checks canonical output always. (4) Single source per rule: every prose block of a rule-holding template became a rule node placed by (rule ID); carried and kept summaries folded into the node holding their wording, their :v2 ids kept; status native for v3 wording with no v2 source; generated skill docs unchanged byte for byte; L535 to L537. (5) Manifest: secrets, rate limits (provider requests-per-minute, key by name), health checks, notifications and log sink, with defaults (r-manifest-10). (6) Remaining ambiguities in build/review/questions-for-user.md. Interpretations (Code node, :reader on the root rather than in the manifest, llms.txt as an index beside the skill doc (t-skill), the README as the package-root doc, manifest defaults, lint codes and rule ids) are the executor's.
- dc-reneg-build1
  chose: contracts-follow-build-round-1
  why: Renegotiated 2026-12-23 after build round 1 of the redo (frozen, broken, re-frozen). Each choice follows the user's rulings: project forms are macros in the tree and must load, expand and lint (09:41, 09:48); the tree root reaches views at the package root (dc-redo-tree); tier direction holds by injection (dc-tier-direction).
- dc-reneg-build6
  chose: consumers-read-the-expansion
  why: Renegotiated 2026-12-24 for the last gap between the design and type 0's ruling that the spec compiles directly into contracts, locked to the spec (2026-12-23 09:48): only the freeze read the expanded model, so after the move to macro source the CLI would see no contracts (build/reports m-contracts-to-source.md, i-t5-surface.md; frozen, broken, re-frozen). c-expand gains expanded (moved from c-freeze-assembly) and load-expanded; every reader of contracts or of the tree for derived output loads through load-expanded.
- dc-tier-direction
  chose: inject-upward-dependencies
  why: A lower tier never imports a higher one. Converters, settings and clocks are passed in as parameters; the CLI wires them.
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
- wt-cli
  text: Expose every capability as a command with --sexp output (one canonical s-expression), one dispatcher, and modules that stay importable.
  why chain: wt-cli -> w-agent-first
- w-agent-first
  text: Almost every file this system reads or writes is read by an agent, not a person. Formats are built for exact parsing and low token cost; human-facing documents are generated from them.
  type 0 source: type 0 saved memory (stated)
  type 0 quote: "Formats agents read/write optimized for token efficiency and AI ergonomics, not humans"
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
- wt-package
  text: Build the installable skill bundle, refusing reserved terms, binary payloads and hard-coded home paths.
  why chain: wt-package -> w-portable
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
- wt-tree
  text: Hold a suite as one tree reached from one root form: load it by walking from the root, report any file the root does not reach, pack the whole tree into one literal s-expression file and unpack it back, render every human-facing view from it, and keep run records as id-keyed s-expressions the root points to.
  why chain: wt-tree -> w-one-source -> w-why-survives -> w-agent-first
  type 0 source: cbtdag session Session handoff setup, 2026-09-08
  type 0 quote: "writing multiple versions of the data is stupid, it should be one conceptual object which can be traversed"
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
- sc-broken-boundary
  text: A provider discovers mid-build that a frozen boundary contract is wrong. break-contract blocks every consumer task that is not completed and flags the verified chunk; the contract is fixed through provisional back to frozen with a new hash; the consumers unblock and re-run against the new fixtures.
- sc-legacy
  text: A team brings a v2 dag.json with orchestrator-shaped contracts and old field names. The bridge normalises aliases, maps renegotiating to broken, keeps unknown keys in meta :legacy, and the same lint, plan and readiness run on it; converting back gives byte-identical canonical JSON.
- sc-big-suite
  text: A suite with 2,000 contracts and 10,000 fixtures loads, lints and derives its plan in one pass each, because every interpreter walks the same parsed tree once and graph checks are linear in nodes plus edges.
- sc-self-build
  text: taskdagger v3 is designed in its own format: this suite's contracts are checked by the code built from them, and a change to the vocabulary is itself a contract change that goes back through provisional, review and freeze.
- sc-stray-file
  text: A contributor drops notes.tdg into design/ without adding it to the root. The loader walks from design/suite.tdg, never sees notes.tdg as a member, and reports M010 naming it; nothing in it joins the tree silently. The contributor adds it to :contains or moves it out. Later the whole suite is packed into one file for review, unpacked into a scratch folder, and repacked to the same bytes; render-views --check confirms FEATURES.md and the errata still match the tree.
- sc-spec-compiles
  text: A project defines a macro for its repeated checker contracts in its tree and writes each checker as one short call. Expansion compiles every call into a full contract with fixtures, and the work orders and docs come out of the same expansion. A builder edits a generated contract by hand to make a test pass; lint re-expands the tree, finds the bytes differ and fails, so the fix has to go into the tree, where the contract is locked to the spec.

## Completion Protocol
Report exactly one of:
- DONE: a summary of what you built, the tests you ran and their result.
- STUCK: every blocker you found, not just the first, each with what you tried.
If the Semantic Conventions name a report file, write the report there.

