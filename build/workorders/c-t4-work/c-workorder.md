# Work Order: c-workorder

Generated: suite 63a295f467619c3b

## Contract Hash
Full: 6ee5350e8764ffbb78c131ca1d9bd2570c9659eb40fa894928128a3b7be789a4
Short: 6ee5350e8764ffbb
Archive: not consulted; build from scratch.

## Task
- ID: `c-workorder`
- Kind: build
- Description: Builds the one Markdown document a worker sees for one task, and lints it for self-containment.
- Artifacts: src/taskdagger/workorder.hy, tests/adapters/workorder.hy
- Yours to create or modify: src/taskdagger/workorder.hy, tests/adapters/workorder.hy, tests/t4/test_workorder.py, tests/data/t4/wo-kinds, tests/data/t4/wo-built/design, tests/data/t4/wo-cite, tests/data/t4/gate-suite
- Shared, read only (an earlier task creates them; if one is absent when you need it, report STUCK): tests/data/t4/wo-suite, tests/data/t1/macro-contracts, tests/data/t5/mini-built
- Chunk: `c-t4-work`

## Acceptance Criteria
Run every command from the project folder, the folder that holds design/.
1. Every fixture passes: `taskdagger --suite design contract-validate ID` reports every fixture ok for each of f-generate-work-order, f-split-adversarial, f-self-contained-check, f-gate-questions, f-write-work-order, f-work-orders.
2. The tests at tests/t4/test_workorder.py pass, run with the test command the Semantic Conventions give; they include every fixture above plus tests of your own.
3. You do not edit design/: `taskdagger --suite design expand --check` and `taskdagger --suite design lint` still report no errors.
4. Your code uses only the contracts listed under Dependency Contracts and Referenced Contracts, the standard library and what the Semantic Conventions allow.
5. You create or modify only the paths listed as yours under Task.

## Mode
validated: every fixture of the contracts above must pass before you report done.

## Contract
Frozen. Implement exactly these; they are the whole specification.

```lisp
(contract c-workorder
  :level module
  :maturity frozen
  :for (wt-workorder)
  :covers ("F-workorder-01" "F-workorder-02"
            "F-workorder-03"
            "F-workorder-04"
            "F-workorder-05"
            "F-workorder-06"
            "F-workorder-07"
            "F-workorder-08"
            "F-workorder-09"
            "F-workorder-10"
            "F-workorder-11"
            "F-workorder-12"
            "F-workorder-13"
            "F-workorder-14"
            "F-workorder-15"
            "F-wash-17")
  :interface (interface
               :description "Builds the one Markdown document a worker sees for one task, and lints it for self-containment."
               :signature (-> (bundle :model Model :plan Plan :task Str :manifest Manifest)
                            (bundle :text Str))
               :invariants ("Spec Citations carries, for each cited node, its id, each prose field it has (:text, a decision's :chose and :why, a convention's :rule, a template's :doc), its why chain (what -> why, how -> what -> why) and its cite urls, then the generated text of the walkthrough steps and scenarios that validate or exercise the task's whats; all of it is generated from the tree (F-workorder-11); no new H2 section. c-expand calls the section renderers as generators, so work-order sections are expansion outputs." "Self-containment: for every contract or function id that the task's contract text and emitted dependency signatures name (backquoted or bare, matched against the model's contract ids), and transitively for ids those contracts name, at any tier, the order carries that contract's signature and invariants under Referenced Contracts (a new H2 after Dependency Contracts, omitted when empty). Shared fixture data that the contract's fixtures name is described in the owning module contract's invariants and quoted there."
                             "self-contained-check (O002) flags any known contract id (contract-ids, default known-ids; the CLI passes the model's contract ids) in the order text whose definition section is absent, and any src/ path the order does not carry, quoted or not; a backquoted id or citation must resolve among known-ids."
                             "A path is carried when the order itself carries it: the task's own outputs (own-outputs and the Task section's Artifacts, Yours to create or modify and Shared, read only lines), the Write Safety, Files and Source Material sections, the artifacts lines of Dependency Contracts (deps and requires), the Owner lines of Referenced Contracts, and its test data (every path in the Fixtures section and in quoted Shared fixture data). O001 and O002 exempt exactly the carried paths, matched as whole tokens, so a worker never meets a path it cannot see; every other path is flagged."
                             "One work-order format (dc-reneg-build7): this generator is the only writer of work orders, taskdagger's own build included, and every order carries every section v2's work-order template requires for a task (contract hash, task, acceptance criteria with how to verify, mode, provided and required contracts, semantic conventions, testing requirements, write safety, wash, chunk context, warm start, worker protocol) plus the redo's spec citations, why chain and how-nots."
                             "H1 is '# Work Order: TASK-ID'. H2 sections appear in exactly this order, conditional ones omitted when their condition is false: Contract Hash, Task, Acceptance Criteria, Mode, Contract, Dependency Contracts, Referenced Contracts [non-empty], Fixtures, Semantic Conventions, How-Nots, Composability Requirements, Testing Requirements, Write Safety [an artifact path already exists under the project folder, or the task :writes-design, or the order is generated from the tree alone], Wash [task :wash true and get-setting(manifest, 'wash.worker') or the task override true], Drone Execution [task :drone true or the task's tier is in get-setting(manifest, 'drone.eligible-tiers')], Chunk Context [task in a chunk], Warm Start [c-archive archive-lookup verdict is hit_convention_mismatch, partial_warm_start:n/m or warm_start_candidate], Source Material [task kind docs], Files, Spec Citations, Completion Protocol."
                             "Task lists ID, kind, description, the Artifacts line (the task's :artifacts), the line 'Yours to create or modify:' with the task's paths (its artifacts, its test path and every tests/data/ path its own contracts name, each once) that no task before it in plan order names, a 'Shared, read only' line with the paths an earlier task names (when any), then chunk and readiness when set."
                             "Acceptance Criteria opens with 'Run every command from the project folder, the folder that holds SUITE/' (SUITE = the suite root's folder name) and lists, numbered: every fixture passes, with the command `taskdagger --suite SUITE contract-validate ID` and every own contract that has fixtures; the tests at the test path pass with the test command the Semantic Conventions give; for a task without :writes-design, SUITE/ is not edited and expand --check and lint report no errors, for a :writes-design task, writes under SUITE/ only to its own paths, then expand regenerates every :outputs row and expand --check and lint report no errors; code uses only the contracts listed under Dependency and Referenced Contracts, the standard library and what the conventions allow; only the paths listed as yours are created or modified."
                             "Mode is one line, 'MODE: EXPLANATION', MODE = task-settings(manifest, task-id) mode: spec-only (the contracts are the specification; report which fixtures ran), validated (every fixture must pass before done), enforced (every fixture and test must pass, chunk verification gates on them, the report carries the acceptance commands' output)."
                             "Contract Hash gives hash-v2(hash-input-from-form(model, the contract Form)) -> HashResult, showing full and short; c-archive archive-lookup(archive, model, contract-id, conventions) -> Lookup(verdict, short-hash, matched) decides the archive sections; on verdict hit the section says to replay the archived implementation and the rest of the order is still generated."
                             "Dependency Contracts lists only contracts of the task's direct deps: id, provider task, status, artifact paths, signature, then one line per other contract that dependency's build task holds (the id in backquotes, then its signature, then '; entry E' when it has an :entry). Referenced Contracts adds the same function lines to each referenced build-task contract, and the ids those dependency lines name join the referenced ids. Nothing else of the DAG appears."
                             "Semantic Conventions lists every convention whose :applies-to names the task's contract, one of its own contracts or an ancestor contract (a convention on the project contract applies to every task, v2's applies_to '*'), or the sentence 'No semantic conventions apply to this contract.', followed by 'Where a convention and the contract disagree, the contract governs; the disagreement is a defect in one of them, so report STUCK rather than resolving it yourself.'"
                             "How-Nots lists every how-not whose :of is the contract, one of its :for whats or hows, or an ancestor contract, with reason; or 'No recorded how-nots apply.'"
                             "Composability Requirements is slot Composability Requirements/lines of the work-order template as bullets: type 0's composability rule (t0-composability)."
                             "Testing Requirements names the task's :test-path ('Test path: P') then slot Testing Requirements/lines as bullets: tests are part of the task and cover only its own artifacts ({artifacts}), then v2's testing rules from the tree (r-work-order-template-9, -10, -11)."
                             "Write Safety lists the artifacts that already exist (slot existing), the writes-design slot for a :writes-design task, and slot rules as bullets: v2's write-safety rules from the tree (r-work-order-template-12, -13, -14)."
                             "Wash carries tree-template slots throughout: intro (r-work-order-template-16), slot with get-setting(manifest, 'wash.slot'), then what the worker runs, so a worker with no skill and no taskdagger CLI can wash (v2 work-order template step 11): for (preset v2-wash) the preset's prompt text as a block quote, run as written for one generation; for (prompt PATH) that file's text under the suite root as a block quote (a missing file says so); for (skill NAME) the skill to load; for (program ENTRY) that the program runs it. It names no taskdagger command. groups-intro, groups (the wash doc's own A found, B ruled out and C not settled rules r-wash-6, r-wash-7 and t0-unsure-c) and own-patch follow, never a code copy."
                             "Chunk Context lists chunk, members, boundary contracts, cross-chunk stubs consumed (each dependency outside the chunk with its stub path when enforcement.chunk-gate is stub, else none) and the verification task. Warm Start ends 'Patch the previous implementation to satisfy the current contract rather than rebuilding from scratch.' Source Material lists every file the suite reaches as SUITE/FILE, read whole, the .tdg files winning over any rendered view, and the artifacts of the plan's other docs tasks as read-only siblings."
                             "Files is a table: path, line range, anchor, sha256 (full 64 hex of the file bytes) with its short hash (first 16 hex, dc-short-hash) shown alongside, UTC modification time; one row per artifact and per dependency artifact that exists. Artifact paths are relative to the project folder, the folder that holds the suite root (the folder the Acceptance Criteria run from, cv-build-paths), so existence and the Files rows resolve there, never under the suite root."
                             "generate-work-order(..., read-files=True): with read-files false the order is generated from the tree alone and reads no file: Files says so in one line and Write Safety is always carried, because the same order serves a first build and a rebuild (v2 carries write safety whenever a task may modify existing files)."
                             "Spec Citations also carries, for every node in a why chain tagged :by type0, its :source and :quote, and for every (cite ...) form its URL or PATH:LINE and its quote, so the worker gets type 0's words and where they were said (type 0, chat 94999792 t44.2). The worker gets this order and nothing else, so the order holds everything task-specific."
                             "Completion Protocol asks for exactly one of: DONE with a summary and the tests run and their result, or STUCK with every blocker found, not just the first; mode enforced adds pasting the acceptance commands' output; a Wash section adds washing before reporting, DONE or STUCK alike; drone orders also ask for mode and round trips; it ends 'If the Semantic Conventions name a report file, write the report there.'"
                             "Work-order prose lives in the tree (type 0, 2026-12-23 09:48 and 09:52; dc-fix6-b): every sentence an order carries is a block of the work-order template, the rendered text of template t-work-order (design/skill/work-order.tdg), whose '## ' headings are the order's sections and whose '### KEY' headings are slots; the code adds only data (ids, paths, signatures, hashes, field labels). {name} in a block marks a value the generator puts in (suite, task-id, test-path, fixture-ids, artifacts, paths, slot, verdict, entry, mode); other brace text stays as written. generate-work-order(..., template) takes that text: callers pass c-derive template-text(model, 't-work-order') when the root holds the template, else the shipped copy, templates/work-order.md beside the module (a view of taskdagger's own t-work-order, package data), is read. A section renderer called directly with no template in its context uses the shipped parsed template; a supplied template without a slot the order needs raises KeyError."
                             "Prompt context follows get-setting(manifest, 'enforcement.chunk-gate'): contract quotes the signature only, stub mode adds the stub path, verified mode adds dependency evidence status."
                             "Callers pass the expanded model (c-expand load-expanded, dc-reneg-build6), so a contract written as a project macro call gets an order like any other."
                             "Uses c-plan's Plan as defined there: Plan.tasks id->Task (deps, requires, chunk, wash, drone, tier), Plan.chunks id->Chunk; settings only through c-manifest get-setting."
                             "Generation is pure apart from reading artifact files for the Files table and Write Safety (none with read-files false); the clock is injected."
                             "split-adversarial returns (implementation, tests): implementation keeps every section of the full order (Chunk Context included when the task has a chunk) except Fixtures and Testing Requirements; tests keeps Contract Hash, Task, Acceptance Criteria, Contract, Fixtures, Semantic Conventions, Testing Requirements, Spec Citations, Completion Protocol; both keep the H1."
                             "write-work-order writes RECORDS/work-orders/TASK-ID.md with atomic-write and returns the root-relative path. The c-workorder generator (registered by the caller with the other generators) emits every order as expansion output under the path the root's :outputs row work-orders names, so a hand edit to an order is L601 (c-lint-expansion) and every order is in the expansion digest."
                             "work-orders(model, plan, manifest) -> dict[str, str] is that generator's content (dc-reneg-build6): one order per plan task at TIER/TASK-ID.md (TIER = the task's tier, 'unplaced' when it has none) plus index.md, which starts with c-expand's generated-by line for .md outputs and has one table row per order (tier, the unit linked to its order, kind, the order's short sha256, owned artifacts), tiers in plan order and each tier's tasks in plan order. Each order is generate-work-order stamped 'suite DIGEST' (c-expand suite-digest), never the clock, with read-files false, so the same tree gives the same bytes whatever the checkout holds; the caller joins each path to the row's path. This is the layout of build/workorders, so retiring the interim writer leaves no stray file (L603). TypeError when MODEL is not a Model."
                             "Diagnostic codes: O001 skill reference path in the text (references/, SKILL.md, skills/ or a path into the skill bundle), O002 unresolved id in a backquoted id or Spec Citations entry, O003 required section missing, O004 sections out of order, O005 Testing Requirements without a test path (malformed order), O010 gate S7: no fixture can fail a stub that returns nil (every expected output is nil or the empty list and there is no error fixture), O011 gate S8: inert mechanism (function contract without :entry, so nothing can run it), O012 gate S9: an inverse pair (read/write, encode/decode, parse/serialize, load/save, to/from) exists with no integration contract containing both."
                             "self-contained-check requires Task, Testing Requirements and Completion Protocol (O003, subject = section name); O005 (subject Testing Requirements) when that section has no line starting 'Test path: '; O001 subject = the matched path token, which is the whole path as written (its leading folders included, so skill/references/wash.md is one token), except a carried path (a docs or package task is meant to write skill files; its :artifacts are passed as own-outputs); O002 subject = the unresolved id; a cited node's quoted :chose, :why, :rule or :doc line is a quotation of the tree, so ids, src/ paths and skill paths inside it are neither O001 nor O002 (dc-fix6-b); an Invariant line is also quoted tree text, whose skill-path-shaped examples are not O001 file references, although contract ids in it still join the referenced ids; O004 subject = the first out-of-order section."
                             "O001-O005 are errors; O010-O012 are warnings.")
               :side-effects (reads-files writes-files))
  :hierarchy (contains f-generate-work-order
               f-split-adversarial
               f-self-contained-check
               f-gate-questions
               f-write-work-order
               f-work-orders)
  :task (task
          :kind build
          :test-path "tests/t4/test_workorder.py"
          :artifacts ("src/taskdagger/workorder.hy" "tests/adapters/workorder.hy")))
(contract f-generate-work-order
  :level function
  :maturity frozen
  :interface (interface
               :signature "generate-work-order(model: Model, plan: Plan, task-id: str, manifest: Manifest, archive: str|None = None, now=utc-now, read-files: bool = True, template: str|None = None) -> str"
               :side-effects (reads-files)
               :entry "tests.adapters.workorder:work-order-headings")
  :fixtures ((fixture "plain build task" :input (:suite "tests/data/t4/wo-suite" :task "c-leaf") :expected-output ("Contract Hash" "Task" "Acceptance Criteria" "Mode" "Contract" "Dependency Contracts" "Fixtures" "Semantic Conventions" "How-Nots" "Composability Requirements" "Testing Requirements" "Chunk Context" "Files" "Spec Citations" "Completion Protocol") :notes "adapter loads the suite, derives the plan, uses default manifest and returns the H2 headings in order. wo-suite: suite header, why w1, what t1 :for (w1); c-m module :hierarchy (contains c-dep c-leaf c-washed) :ordering (sequence c-dep (par c-leaf c-washed)); project c-p :ordering (sequence c-m); c-dep, c-leaf, c-washed have :task build with distinct artifacts; c-washed task has :wash true :drone true; c-leaf :for (t1); no conventions, no how-nots, no existing artifacts.") (fixture "wash and drone enabled"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                 :input (:suite "tests/data/t4/wo-suite"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                          :task "c-washed")
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                 :expected-output ("Contract Hash" "Task"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    "Acceptance Criteria"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    "Mode"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    "Contract"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    "Dependency Contracts"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    "Fixtures"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    "Semantic Conventions"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    "How-Nots"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    "Composability Requirements"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    "Testing Requirements"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    "Wash"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    "Drone Execution"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    "Chunk Context"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    "Files"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    "Spec Citations"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    "Completion Protocol")
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                 :notes "c-washed has :task (task ... :wash true :drone true); manifest default with worker wash allowed by the task override.")
              (fixture "convention none sentence"
                :input (:suite "tests/data/t4/wo-suite"
                         :task "c-leaf"
                         :section "Semantic Conventions")
                :expected-output ("No semantic conventions apply to this contract." "Where a convention and a contract in the work order disagree, the contract governs, and the disagreement is a defect in one of them: report stuck rather than resolving it yourself, because a silent resolution hides the defect until integration.")
                :notes "with :section the adapter returns that section's non-empty body lines; the second sentence is r-work-order-template-6's own text (dc-fix6-b)")
              (fixture "contracts written as macro calls"
                :input (:suite "tests/data/t1/macro-contracts" :task "f-a")
                :expected-output ("Contract Hash" "Task"
                                   "Acceptance Criteria"
                                   "Mode"
                                   "Contract"
                                   "Dependency Contracts"
                                   "Referenced Contracts"
                                   "Fixtures"
                                   "Semantic Conventions"
                                   "How-Nots"
                                   "Composability Requirements"
                                   "Testing Requirements"
                                   "Chunk Context"
                                   "Files"
                                   "Spec Citations"
                                   "Completion Protocol")
                :notes "the adapter loads with c-expand load-expanded; f-a exists only as a project macro call (dc-reneg-build6)")
              (fixture "how to verify a writes-design task"
                :input (:suite "tests/data/t4/wo-kinds"
                         :task "k-mig"
                         :section "Acceptance Criteria")
                :expected-output ("Run every command from the project folder, the folder that holds wo-kinds/." "1. Every fixture passes: `taskdagger --suite wo-kinds contract-validate ID` reports every fixture ok for each of k-mig."
                                   "2. The tests at tests/test_mig.py pass, run with the test command the Semantic Conventions give; they include every fixture above plus tests of your own."
                                   "3. You may write under wo-kinds/, only the paths listed as yours; afterwards `taskdagger --suite wo-kinds expand` regenerates every output the root's :outputs rows list, and `taskdagger --suite wo-kinds expand --check` and `taskdagger --suite wo-kinds lint` report no errors."
                                   "4. Your code uses only the contracts listed under Dependency Contracts and Referenced Contracts, the standard library and what the Semantic Conventions allow."
                                   "5. You create or modify only the paths listed as yours under Task.")
                :notes "wo-kinds: suite.tdg (suite wk :contains (\"s.tdg\")); s.tdg: why w1, project k-p, module k-m :ordering (sequence k-doc k-mig); k-doc function contract with :task (task :kind docs ... :artifacts (\"docs/guide.md\")); k-mig function contract with :task (task :kind build :writes-design true ... :artifacts (\"wo-kinds/extra.tdg\")); each has an :entry and one fixture")
              (fixture "docs task carries its sources"
                :input (:suite "tests/data/t4/wo-kinds" :task "k-doc")
                :expected-output ("Contract Hash" "Task"
                                   "Acceptance Criteria"
                                   "Mode"
                                   "Contract"
                                   "Dependency Contracts"
                                   "Fixtures"
                                   "Semantic Conventions"
                                   "How-Nots"
                                   "Composability Requirements"
                                   "Testing Requirements"
                                   "Chunk Context"
                                   "Source Material"
                                   "Files"
                                   "Spec Citations"
                                   "Completion Protocol"))
              (fixture "writes-design task gets write safety"
                :input (:suite "tests/data/t4/wo-kinds" :task "k-mig")
                :expected-output ("Contract Hash" "Task"
                                   "Acceptance Criteria"
                                   "Mode"
                                   "Contract"
                                   "Dependency Contracts"
                                   "Fixtures"
                                   "Semantic Conventions"
                                   "How-Nots"
                                   "Composability Requirements"
                                   "Testing Requirements"
                                   "Write Safety"
                                   "Chunk Context"
                                   "Files"
                                   "Spec Citations"
                                   "Completion Protocol"))
              (fixture "existing artifact under the project folder"
                :input (:suite "tests/data/t4/wo-built/design" :task "c-leaf")
                :expected-output ("Contract Hash" "Task"
                                   "Acceptance Criteria"
                                   "Mode"
                                   "Contract"
                                   "Dependency Contracts"
                                   "Fixtures"
                                   "Semantic Conventions"
                                   "How-Nots"
                                   "Composability Requirements"
                                   "Testing Requirements"
                                   "Write Safety"
                                   "Chunk Context"
                                   "Files"
                                   "Spec Citations"
                                   "Completion Protocol")
                :notes "wo-built: wo-suite's files under design/, plus src/leaf.hy in the project folder wo-built/; the artifact exists, so Write Safety is carried (dc-fix6-b)")
              (fixture "a cited decision carries its why"
                :input (:suite "tests/data/t4/wo-cite" :task "c-leaf" :section "Spec Citations")
                :expected-output ("- t1" "  text: A leaf unit."
                                   "  why chain: t1 -> w1"
                                   "- w1"
                                   "  text: Work should be quick."
                                   "- d-fast"
                                   "  chose: one-pass"
                                   "  why: Speed matters more than reuse here.")
                :notes "wo-cite: wo-suite plus decision d-fast, named in c-leaf's invariant (dc-fix6-b)")
              (fixture "template without a slot"
                :input (:suite "tests/data/t4/wo-suite" :task "c-leaf" :template "## Task\n")
                :expected-error KeyError
                :notes "adapter passes :template as the work-order template text; the order needs slots this one lacks (dc-fix6-b)")
              (fixture "unknown task"
                :input (:suite "tests/data/t4/wo-suite" :task "nope")
                :expected-error KeyError)))
(contract f-split-adversarial
  :level function
  :maturity frozen
  :interface (interface
               :signature "split-adversarial(text: str) -> tuple[str, str] (implementation brief, test-authoring brief)"
               :entry "tests.adapters.workorder:split-headings")
  :fixtures ((fixture "sections divided" :input (:suite "tests/data/t4/wo-suite" :task "c-leaf") :expected-output ((:implementation ("Contract Hash" "Task" "Acceptance Criteria" "Mode" "Contract" "Dependency Contracts" "Semantic Conventions" "How-Nots" "Composability Requirements" "Chunk Context" "Files" "Spec Citations" "Completion Protocol")) (:tests ("Contract Hash" "Task" "Acceptance Criteria" "Contract" "Fixtures" "Semantic Conventions" "Testing Requirements" "Spec Citations" "Completion Protocol"))) :notes "adapter generates the order, splits it and returns the headings of each half as two plists") (fixture "not a work order"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      :input (:text "hello")
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      :expected-error ValueError
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      :notes "adapter passes text straight in; text without the H1 raises")))
(contract f-self-contained-check
  :level function
  :maturity frozen
  :interface (interface
               :signature "self-contained-check(text: str, known-ids: frozenset[str] = frozenset(), own-outputs: frozenset[str] = frozenset(), contract-ids: frozenset[str]|None = None) -> list[Diagnostic]"
               :entry "taskdagger.workorder:self-contained-check")
  :fixtures ((fixture "clean minimal order" :input (:text "# Work Order: t\n## Task\nx\n## Testing Requirements\nTest path: tests/x.py\n## Completion Protocol\nDONE or STUCK\n") :expected-output ()) (fixture "skill path leaks"
                                                                                                                                                                                                         :input (:text "# Work Order: t\n## Task\nsee references/wash.md\n## Testing Requirements\nTest path: tests/x.py\n## Completion Protocol\nDONE or STUCK\n")
                                                                                                                                                                                                         :expected-output ((Diagnostic :code "O001" :severity error :subject "references/wash.md")))
              (fixture "own skill output exempt"
                :input (:text "# Work Order: t\n## Task\nwrite references/wash.md\n## Testing Requirements\nTest path: tests/x.py\n## Completion Protocol\nDONE or STUCK\n"
                         :own-outputs ("references/wash.md"))
                :expected-output ())
              (fixture "own output with folders exempt"
                :input (:text "# Work Order: t\n## Task\nwrite skill/references/wash.md\n## Testing Requirements\nTest path: tests/x.py\n## Completion Protocol\nDONE or STUCK\n"
                         :own-outputs ("skill/references/wash.md"))
                :expected-output ()
                :notes "the token is the whole path, so it matches the task's artifact exactly")
              (fixture "skill path forms flagged"
                :input (:text "# Work Order: t\n## Task\nsee references/ and skills/ and SKILL.md\n## Testing Requirements\nTest path: tests/x.py\n## Completion Protocol\nDONE or STUCK\n")
                :expected-output ((Diagnostic :code "O001" :severity error :subject "references/") (Diagnostic
                                                                                                     :code "O001"
                                                                                                     :severity error
                                                                                                     :subject "skills/")
                                   (Diagnostic :code "O001" :severity error :subject "SKILL.md")))
              (fixture "carried dependency artifact exempt"
                :input (:text "# Work Order: t\n## Task\nread skill/references/a.md\n## Dependency Contracts\n- c-d: provider task c-d, status frozen\n  - artifacts: skill/references/a.md\n## Testing Requirements\nTest path: tests/x.py\n## Completion Protocol\nDONE or STUCK\n")
                :expected-output ()
                :notes "the path is listed as a dependency artifact, so the order carries it")
              (fixture "carried test data exempt"
                :input (:text "# Work Order: t\n## Task\nlist src/a.py\n## Fixtures\n(fixture \"f\" :input (:files (\"src/a.py\")) :expected-output ())\n## Testing Requirements\nTest path: tests/x.py\n## Completion Protocol\nDONE or STUCK\n"
                         :known-ids ("w1"))
                :expected-output ()
                :notes "a path in the order's own fixtures is test data the order carries")
              (fixture "uncarried path still flagged"
                :input (:text "# Work Order: t\n## Task\nread skill/references/a.md and skill/references/b.md\n## Dependency Contracts\n- c-d: provider task c-d, status frozen\n  - artifacts: skill/references/a.md\n## Testing Requirements\nTest path: tests/x.py\n## Completion Protocol\nDONE or STUCK\n")
                :expected-output ((Diagnostic :code "O001" :severity error :subject "skill/references/b.md"))
                :notes "only the listed artifact is carried; the other path stays flagged")
              (fixture "missing protocol"
                :input (:text "# Work Order: t\n## Task\nx\n## Testing Requirements\nTest path: tests/x.py\n")
                :expected-output ((Diagnostic :code "O003" :severity error :subject "Completion Protocol")))
              (fixture "unresolved citation"
                :input (:text "# Work Order: t\n## Task\nx\n## Testing Requirements\nTest path: tests/x.py\n## Spec Citations\n- w9\n## Completion Protocol\nDONE or STUCK\n"
                         :known-ids ("w1"))
                :expected-output ((Diagnostic :code "O002" :severity error :subject "w9")))
              (fixture "only contract ids need a definition section"
                :input (:text "# Work Order: t\n## Task\nrun from design/ as brief ib1 says\n## Testing Requirements\nTest path: tests/x.py\n## Completion Protocol\nDONE or STUCK\n"
                         :known-ids ("design" "ib1" "c-x")
                         :contract-ids ("c-x"))
                :expected-output ()
                :notes "a phase id in fixed text and a brief id in a quoted :source are words of the order, not contracts it names (dc-fix6-D, r6d-8)")
              (fixture "no test path"
                :input (:text "# Work Order: t\n## Task\nx\n## Testing Requirements\nnone\n## Completion Protocol\nDONE or STUCK\n")
                :expected-output ((Diagnostic :code "O005" :severity error :subject "Testing Requirements")))
              (fixture "text must be str" :input (:text 5) :expected-error TypeError)))
(contract f-gate-questions
  :level function
  :maturity frozen
  :interface (interface
               :signature "gate-questions(model: Model, contract-id: str) -> list[Diagnostic] for S7, S8, S9"
               :entry "tests.adapters.workorder:gate-question-codes")
  :fixtures ((fixture "healthy contract" :input (:suite "tests/data/t4/gate-suite" :id "f-good") :expected-output ()) (fixture "test cannot fail"
                                                                                                                        :input (:suite "tests/data/t4/gate-suite"
                                                                                                                                 :id "f-nil-only")
                                                                                                                        :expected-output ((Diagnostic :code "O010" :severity warning :subject "f-nil-only"))
                                                                                                                        :notes "f-nil-only has an :entry and one fixture with :expected-output nil and no error fixture")
              (fixture "inert mechanism"
                :input (:suite "tests/data/t4/gate-suite" :id "f-no-entry")
                :expected-output ((Diagnostic :code "O011" :severity warning :subject "f-no-entry")))
              (fixture "uncontracted inverse"
                :input (:suite "tests/data/t4/gate-suite" :id "f-encode")
                :expected-output ((Diagnostic :code "O012" :severity warning :subject "f-encode"))
                :notes "f-encode and f-decode exist, both healthy otherwise, and no integration contract contains both")
              (fixture "unknown contract"
                :input (:suite "tests/data/t4/gate-suite" :id "nope")
                :expected-error KeyError)))
(contract f-write-work-order
  :level function
  :maturity frozen
  :interface (interface
               :signature "write-work-order(root: str, task-id: str, text: str) -> str root-relative path"
               :side-effects (writes-files)
               :entry "tests.adapters.workorder:write-work-order-tmp")
  :fixtures ((fixture "written under taskdagger dir" :input (:task "c-leaf" :text "# Work Order: c-leaf\n") :expected-output (:path ".taskdagger/work-orders/c-leaf.md" :same-text true) :notes "adapter writes into a fresh temporary root and reads the file back") (fixture "written under the root's records dir"
                                                                                                                                                                                                                                                                        :input (:task "c-a"
                                                                                                                                                                                                                                                                                 :text "# Work Order: c-a\n"
                                                                                                                                                                                                                                                                                 :root "tests/data/t5/mini-built")
                                                                                                                                                                                                                                                                        :expected-output (:path "records/work-orders/c-a.md"
                                                                                                                                                                                                                                                                                           :same-text true)
                                                                                                                                                                                                                                                                        :notes "adapter copies :root into the temporary root first (dc-fix6-b)")
              (fixture "path escape refused"
                :input (:task "../x" :text "# Work Order: x\n")
                :expected-error ValueError)))
(contract f-work-orders
  :level function
  :maturity frozen
  :interface (interface
               :signature "work-orders(model: Model, plan: Plan, manifest: Manifest) -> dict[str, str]"
               :side-effects (reads-files)
               :entry "tests.adapters.workorder:work-order-paths"
               :description "adapter loads :suite with c-expand load-expanded, derives the plan, calls work-orders with the default manifest and returns (:index-rows N :paths SORTED :stamped BOOL): the index's table rows, every path, and whether every order carries 'Generated: suite DIGEST'")
  :fixtures ((fixture "tier folders and an index" :input (:suite "tests/data/t1/macro-contracts") :expected-output (:index-rows 2 :paths ("c-m/f-a.md" "c-m/f-b.md" "index.md") :stamped true) :notes "every contract of the suite exists only as a project macro call; tier c-m holds f-a and f-b") (fixture "generated from the tree alone"
                                                                                                                                                                                                                                                                                                       :input (:suite "tests/data/t4/wo-suite"
                                                                                                                                                                                                                                                                                                                :task "c-leaf"
                                                                                                                                                                                                                                                                                                                :section "Files")
                                                                                                                                                                                                                                                                                                       :expected-output ("This order is generated from the tree alone, so it lists no file: read each artifact before you change it.")
                                                                                                                                                                                                                                                                                                       :notes "with :task and :section the adapter returns that section's non-empty lines of the task's order instead (dc-fix6-b)")
              (fixture "not a Model"
                :input (:raw 5)
                :expected-error TypeError
                :notes "adapter passes :raw straight to work-orders")))
```

## Dependency Contracts
- `c-archive`: provider task `c-archive`, status frozen
  - artifacts: src/taskdagger/archive.hy, tests/adapters/archive.hy
  - signature: (-> (bundle :archive Str :contract Form) (bundle :lookup Lookup))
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
- `c-manifest`: provider task `c-manifest`, status frozen
  - artifacts: src/taskdagger/manifest.hy, tests/adapters/manifest.hy
  - signature: (-> (bundle :root Str :profile StrOrNil :cli Dict) (bundle :manifest Dict :diagnostics DiagList))
  - `f-defaults`: defaults() -> Manifest (a fresh dict each call); entry tests.adapters.manifest:manifest-defaults-pick
  - `f-get-setting`: get-setting(manifest: dict, key: str) -> value at the dotted key path; KeyError for an unknown key; entry tests.adapters.manifest:manifest-get-setting
  - `f-records-path`: records-path(root: str, value: str) -> str, ROOT-relative; entry taskdagger.manifest:records-path
  - `f-merge-layers`: merge-layers(layers: list[dict]) -> dict; never mutates its inputs; entry taskdagger.manifest:merge-layers
  - `f-load-manifest`: load-manifest(root: str, profile: str|None = None, cli: dict|None = None) -> tuple[Manifest, list[Diagnostic]]; entry tests.adapters.manifest:manifest-load-retry
  - `f-validate-manifest`: validate-manifest(manifest: dict) -> list[Diagnostic]; entry tests.adapters.manifest:manifest-validate-over-defaults
  - `f-task-settings`: task-settings(manifest: dict, task-id: str, cli: dict|None = None) -> dict, after matching task-overrides in order and then cli. Keys: readiness <- readiness, retry-max <- retry.max, wash <- wash.worker, drone <- false unless overridden, drone-provider <- drone.default-provider, drone-max-rounds <- that provider's max-rounds or nil, mode <- enforcement.per-contract[id] else enforcement.mode; task-overrides :settings use these same flat keys.; entry tests.adapters.manifest:manifest-task-settings
  - `f-human-gates`: human-gates(manifest: dict, task-ids: list[str]) -> list[str], sorted ids matching any gate pattern; entry tests.adapters.manifest:manifest-human-gates
  - `f-check-file-index`: check-file-index(manifest: dict, root: str) -> list[Diagnostic]; () when file-index is disabled; entry tests.adapters.manifest:manifest-file-index
- `c-state`: provider task `c-state`, status frozen
  - artifacts: src/taskdagger/state.hy, tests/adapters/state.hy
  - signature: (-> (bundle :state Dict :event Dict :plan Plan :now Str) (bundle :state Dict :diagnostics DiagList))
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
- `c-store`: provider task `c-store`, status frozen
  - artifacts: src/taskdagger/store.hy, tests/adapters/store.hy
  - signature: (-> (bundle :root Str :state Dict :expected-revision IntOrNil) (bundle :revision Int))
  - `f-init-layout`: init-layout(root: str) -> dict[str, str] of name -> root-relative path; creates missing directories, idempotent; entry tests.adapters.store:store-init-dirs
  - `f-save-state`: save-state(root: str, state: dict, expected-revision: int|None) -> int; entry tests.adapters.store:store-save-sequence
  - `f-load-state`: load-state(root: str) -> dict; entry tests.adapters.store:store-load
  - `f-append-checkpoint`: append-checkpoint(root: str, revision: int, event: dict, now: str = utc-now()) -> int, the line count after appending; entry tests.adapters.store:store-checkpoints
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
- `i-t3-exec`: provider task `i-t3-exec`, status frozen
  - artifacts: tests/t3/test_exec_integration.py, tests/adapters/t3_exec.hy
  - signature: (no signature)

## Referenced Contracts
### c-derive

- Owner: `c-derive`, artifacts src/taskdagger/derive.hy, tests/adapters/derive.hy
- Signature: (-> (bundle :root Str) (bundle :views StrMap :diagnostics DiagList))
- Invariant: kind template renders the template form the view names, as the vocab template doc states: (md STR) a literal block; (rule ID) the rule's :text verbatim as one block (dc-redo-final); (use-rule ID) the :text of a rule of any template verbatim as one block, which is no placement, so one rule's wording serves two documents without a copy (dc-fix6-b); template-text(model, tid) is render-template of TID when the model holds template TID, else None; (section STR BLOCK ...) a '## STR' line and its blocks; (rules) one '- TEXT' line per rule whose :in is the template and :section the enclosing heading, :status restored, told or type0 and not placed by a (rule ID), in tree order; empty blocks are dropped, the rest joined by one empty line, ending in one newline. A template view has no generated-by header line (a skill doc must start with its front matter); check-views compares it byte for byte like any view. A view path may climb to the package root (../skill/...). The skill docs and the v2-wash prompt are template views declared on taskdagger's root.
- Invariant: Human-facing docs are generated only: README, walkthrough, scenarios, status and summary docs are template views, and no view kind takes hand-written prose. Kind template is rendered by its block language as the first invariant states (md, rule, section, rules); rendering evaluates nothing. The c-derive generator (registered by the caller with the other generators) renders every :views entry, so views are expansion outputs. check-views has one spec, check-views(root) below: each declared view compared directly with its rendering; it takes no generators.
- Invariant: render-view(model, kind, checks=(), template=None) returns a str for kinds features, errata, plan-summary, gate-sweep and template, and render-docs(model, "human") (a dict of relative path -> text) for kind docs; template is the view's :template id and kind template without one raises ValueError; any other kind raises ValueError. Output depends only on the model, checks and template: no clock, no paths.
- Invariant: Every str view has the c-render line 1 ('<!-- generated by taskdagger from suite DIGEST; do not edit -->') and an empty line 2, uses \n line ends, no trailing spaces, and ends with one newline.
- Invariant: features: '# Feature inventory', a blank line; then for each :bucket in first-seen tree order '## BUCKET', a blank line, '| fid | feature | status | change | sources | note | by |', '|---|---|---|---|---|---|---|', one row per feature of that bucket in tree order (sources joined by ', '; note = :reason when status is out, else :note, else empty; a | inside a cell is written \|), and a blank line; then '## Decisions on conflicts and vague items', a blank line, and 'N. TEXT' per inventory-decision in tree order.
- Invariant: errata: '# Build errata', a blank line, then for each decision with :errata in tree order each str entry as '- TEXT' and each list entry as one '  - TEXT' line per str.
- Invariant: plan-summary: '# Plan summary', a blank line, 'Project: ID: DESCRIPTION' from the project contract's :interface, a blank line, 'Tiers in wave order:' and one '- WAVE. TIER: MEMBER ...' line per tier (WAVE = 1-based index of its top-level ordering step, members in the tier's ordering), a blank line, 'Build units: N' (the derive-plan task count), a blank line, 'Conventions:' and one '- ID: RULE' line per convention in tree order; then, when the root has :outputs, a blank line, 'Generated outputs:', a blank line, '| output | path | generator | drift check | interim tool | until |', '|---|---|---|---|---|---|' and one row per output in tree order (empty cell for an absent field).
- Invariant: gate-sweep: '# Gate sweep', a blank line, '| item | count |', '|---|---|', rows files reached, addressable ids, contracts, fixtures, features in, features out, build units, tiers; a blank line; '## Check results', a blank line, then '- CODE SEVERITY: N' per distinct code in checks sorted by code, or 'No diagnostics.' when checks is empty.
- Invariant: rendered(root) -> (views, docs-dirs) is every declared view's root-relative path -> text plus the docs view directories; write-views writes it, check-views compares it and the c-derive generator returns it. It loads the suite with c-expand load-expanded (dc-reneg-build6), so contracts written as project macro calls are seen like any other.
- Invariant: write-views(root) loads the suite with c-expand load-expanded, runs c-lint lint with the load diagnostics to get gate-sweep's checks (load diagnostics plus lint diagnostics), renders every :views entry of the root and writes it with atomic-write under ROOT (a docs view writes each render-docs file under its directory); it returns the written root-relative paths sorted.
- Invariant: check-views(root) diagnostics, subject = root-relative path: D010 view file missing, D011 view stale (bytes differ from its rendering), D012 an .md file under a docs view directory that the rendering does not produce. A root without :views gives ().
- Invariant: Test suite tests/data/t4/views: suite.tdg (header :contains ("f.tdg") :views ((view "F.md" :render features) (view "E.md" :render errata))); f.tdg holds two features in buckets a and b, one inventory-decision and one decision with :errata ("x" ("y")); F.md and E.md are created by write-views in the adapters' temp copies only.
  - `f-render-view`: render-view(model: Model, kind: str, checks: list[Diagnostic] = (), template: str|None = None) -> str|dict[str, str]; entry tests.adapters.derive:view-body
  - `f-write-views`: write-views(root: str) -> list[str]; entry tests.adapters.derive:write-views-tmp
  - `f-check-views`: check-views(root: str) -> list[Diagnostic]; entry tests.adapters.derive:check-views-tmp
  - `f-rendered`: rendered(root: str) -> tuple[dict[str, str], list[str]]; entry tests.adapters.derive:rendered-units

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

### c-render

- Owner: `c-render`, artifacts src/taskdagger/render.hy, tests/adapters/render.hy
- Signature: (-> (bundle :model Model :audience Sym) (bundle :docs StrMap :diagnostics DiagList))
- Invariant: render-docs returns relative path -> text for exactly: mission.md, spec.md, contracts/TIER.md per tier chunk (TIER = the chunk id), plan.md, scenarios.md, walkthrough.md, glossary.md, decisions.md; a kind with no forms still gets its file with a 'None.' line.
- Invariant: Line 1 of every file is '<!-- generated by taskdagger from suite DIGEST; do not edit -->' where DIGEST is digest-forms of all suite forms sorted by canonical text; line 2 is empty.
- Invariant: Text uses \n line ends, no trailing spaces and ends with one newline; output depends only on the model and audience (no clock, no paths).
- Invariant: audience human renders every :gloss with render-gloss; audience agent prints the gloss canonical form instead; any other audience raises ValueError.
- Invariant: glossary.md body is '# Glossary', a blank line, then one line per term sorted by symbol: '- **SYM** (CAT): TEXT'.
- Invariant: decisions.md lists each decision with its chosen option and reason, then every rejected option with its reason.
- Invariant: Form mapping, each section titled by its head in the order listed, forms in source order: mission.md: suite, intent-brief, why, why-not, principle; spec.md: phase, term, what, what-not, how, how-not, decision, claim, convention, open-question, prior-art; scenarios.md: scenario; walkthrough.md: walk, sorted by :step.
- Invariant: plan.md uses derive-plan(model)[0]; plan diagnostics are not rendered; with no project contract the plan.md body is 'None.'. contracts/TIER.md lists each contract's signature, invariants and fixture labels.
- Invariant: write-docs writes each file with atomic-write under OUT-DIR and returns the sorted paths relative to OUT-DIR; the default OUT-DIR is ROOT/docs. write-docs and check-docs load the suite with c-expand load-expanded (dc-reneg-build6), so contracts written as project macro calls are rendered like any other.
- Invariant: check-docs diagnostics, subject = relative path: D001 missing generated file, D002 stale file (bytes differ), D003 extra .md file under OUT-DIR not in the rendered set; a missing OUT-DIR gives D001 for every file.
- Invariant: pack-suite returns one aimpack text (dc-aimpack, munpack-readable MIME): headers MIME-Version: 1.0 and Content-Type: multipart/mixed; boundary="B"; then one part per path of c-tree reached-files, in that order (the root walk, never a folder glob).
- Invariant: Boundary rule (deterministic): B = 'taskdagger-' + the first 16 hex of SHA-256 of all part contents joined in part order; while B occurs in any part, append '-N' with N = 1, 2, ... to the base until it does not.
- Invariant: Part body = the file bytes, then '\n' when they do not end in one, then the delimiter line '--B'; the last part is followed by '--B--'; X-Sha256 hashes the original file bytes.
- Invariant: Each part has Content-Type: text/plain; charset=utf-8, Content-Disposition: attachment; filename="RELATIVE-PATH", X-Sha256: hex sha256 of the file bytes, X-Timestamp: the injected now (UTC ISO 8601 Z), X-Author: the author argument; then a blank line and the file text unchanged.
  - `f-render-docs`: render-docs(model: Model, audience: str = "human") -> dict[str, str]; entry tests.adapters.render:render-docs-of-text
  - `f-write-docs`: write-docs(root: str, out-dir: str, audience: str = "human") -> list[str]; loads the suite at root, renders, writes; entry tests.adapters.render:write-docs-tmp
  - `f-check-docs`: check-docs(root: str, out-dir: str, audience: str = "human") -> list[Diagnostic]; entry tests.adapters.render:check-docs-tmp
  - `f-pack-suite`: pack-suite(root: str, author: str = 'taskdagger', now: str|None = None) -> str; None means utc-now(); entry tests.adapters.render:pack-part-paths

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

### f-check-docs

- Owner: `c-render`, artifacts src/taskdagger/render.hy, tests/adapters/render.hy
- Signature: check-docs(root: str, out-dir: str, audience: str = "human") -> list[Diagnostic]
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

### f-check-plan

- Owner: `c-plan-check`, artifacts src/taskdagger/plan_check.hy, tests/adapters/plan_check.hy
- Signature: check-plan(model: Model, plan: Plan, manifest: Manifest|None = None) -> list[Diagnostic]
- Invariant: []

### f-check-preset

- Owner: `c-wash-presets`, artifacts src/taskdagger/wash_presets/__init__.hy, src/taskdagger/wash_presets/v2_wash.hy, tests/adapters/wash_presets.hy
- Signature: check-preset(preset: Preset) -> list[Diagnostic]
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

### f-comments-of

- Owner: `c-lint-expansion`, artifacts src/taskdagger/lint_expansion.hy, tests/adapters/lint_expansion.hy, src/taskdagger/lint_comments.hy, tests/t2/test_lint_comments.py
- Signature: comments-of(text: str) -> list[tuple[int, str, bool]]
- Invariant: []

### f-comments-text

- Owner: `c-lint-expansion`, artifacts src/taskdagger/lint_expansion.hy, tests/adapters/lint_expansion.hy, src/taskdagger/lint_comments.hy, tests/t2/test_lint_comments.py
- Signature: check-text(name: str, text: str) -> list[Diagnostic]
- Invariant: []

### f-communities

- Owner: `c-graph`, artifacts src/taskdagger/graph.hy
- Signature: communities(nodes, edges) -> list[list[str]]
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

### f-critical-path

- Owner: `c-graph`, artifacts src/taskdagger/graph.hy
- Signature: critical-path(nodes, edges, weights=None) -> dict(path: list[str], length: int)
- Invariant: []

### f-defaults

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: defaults() -> Manifest (a fresh dict each call)
- Invariant: []

### f-derive-plan

- Owner: `c-plan`, artifacts src/taskdagger/plan.hy, tests/adapters/plan.hy
- Signature: derive-plan(model: Model, project-id: str|None = None, manifest: dict|None = None) -> tuple[Plan, list[Diagnostic]]
- Invariant: []

### f-digest

- Owner: `c-writer`, artifacts src/taskdagger/writer.hy
- Signature: digest(node: Node) -> str  (64 hex chars)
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

### f-find-cycle

- Owner: `c-graph`, artifacts src/taskdagger/graph.hy
- Signature: find-cycle(nodes, edges) -> list[str]|None
- Invariant: []

### f-freeze-record

- Owner: `c-tree`, artifacts src/taskdagger/tree.hy, tests/adapters/tree.hy
- Signature: freeze-record(root: str, root-info: Root|None = None) -> tuple[dict[str, dict], list[Diagnostic]]
- Invariant: []

### f-get-setting

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: get-setting(manifest: dict, key: str) -> value at the dotted key path; KeyError for an unknown key
- Invariant: []

### f-hash-input-from-form

- Owner: `c-hashing`, artifacts src/taskdagger/hashing.hy
- Signature: hash-input-from-form(model: Model, contract: Form) -> HashSubset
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

### f-layers-check

- Owner: `c-lint-layers`, artifacts src/taskdagger/lint_layers.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: []

### f-levels

- Owner: `c-graph`, artifacts src/taskdagger/graph.hy
- Signature: levels(nodes, edges) -> dict(levels: dict[str, int], unplaced: list[str])
- Invariant: []

### f-lint

- Owner: `c-lint`, artifacts src/taskdagger/lint.hy
- Signature: lint(model, rules=None, reserved=('chl',), load-diagnostics=(), root=None, generators=(), effects=None) -> tuple[LintReport, list[Diagnostic]]
- Invariant: []

### f-load-expanded

- Owner: `c-expand`, artifacts src/taskdagger/expand.hy, tests/adapters/expand.hy
- Signature: load-expanded(root: str, vocab: Vocab|None = None) -> tuple[Model, list[Diagnostic]]
- Invariant: []

### f-load-forms

- Owner: `c-loader`, artifacts src/taskdagger/loader.hy
- Signature: load-forms(named: dict[str, list[Node]], root: str = '.', vocab: Vocab|None = None) -> tuple[Model, list[Diagnostic]]
- Invariant: []

### f-load-manifest

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: load-manifest(root: str, profile: str|None = None, cli: dict|None = None) -> tuple[Manifest, list[Diagnostic]]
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

### f-merge-layers

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: merge-layers(layers: list[dict]) -> dict; never mutates its inputs
- Invariant: []

### f-new-state

- Owner: `c-state`, artifacts src/taskdagger/state.hy, tests/adapters/state.hy
- Signature: new-state(plan: Plan, model: Model, manifest: dict|None = None, now: str = utc-now(), ready-fn = ready-tasks (called as ready-fn(plan, state))) -> dict
- Invariant: []

### f-newly-ready

- Owner: `c-state`, artifacts src/taskdagger/state.hy, tests/adapters/state.hy
- Signature: newly-ready(before: dict, after: dict) -> list[str], sorted ids ready in after and not ready in before (BG-003)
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

### f-refs-check

- Owner: `c-lint-refs`, artifacts src/taskdagger/lint_refs.hy
- Signature: check(model: Model) -> list[Diagnostic]
- Invariant: []

### f-render-docs

- Owner: `c-render`, artifacts src/taskdagger/render.hy, tests/adapters/render.hy
- Signature: render-docs(model: Model, audience: str = "human") -> dict[str, str]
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

### f-rules-check

- Owner: `c-lint-rules`, artifacts src/taskdagger/lint_rules.hy
- Signature: check(model: Model) -> list[Diagnostic]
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

### f-validate-manifest

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: validate-manifest(manifest: dict) -> list[Diagnostic]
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

### f-worker-counts

- Owner: `c-wash`, artifacts src/taskdagger/wash.hy, tests/adapters/wash.hy
- Signature: worker-counts(root: str) -> list[tuple[str, int, int, bool]]
- Invariant: []

### f-write-docs

- Owner: `c-render`, artifacts src/taskdagger/render.hy, tests/adapters/render.hy
- Signature: write-docs(root: str, out-dir: str, audience: str = "human") -> list[str]; loads the suite at root, renders, writes
- Invariant: []

### f-write-views

- Owner: `c-derive`, artifacts src/taskdagger/derive.hy, tests/adapters/derive.hy
- Signature: write-views(root: str) -> list[str]
- Invariant: []


## Fixtures
Every fixture must pass.

Contract `f-generate-work-order`:
```lisp
(fixture "plain build task" :input (:suite "tests/data/t4/wo-suite" :task "c-leaf") :expected-output ("Contract Hash" "Task" "Acceptance Criteria" "Mode" "Contract" "Dependency Contracts" "Fixtures" "Semantic Conventions" "How-Nots" "Composability Requirements" "Testing Requirements" "Chunk Context" "Files" "Spec Citations" "Completion Protocol") :notes "adapter loads the suite, derives the plan, uses default manifest and returns the H2 headings in order. wo-suite: suite header, why w1, what t1 :for (w1); c-m module :hierarchy (contains c-dep c-leaf c-washed) :ordering (sequence c-dep (par c-leaf c-washed)); project c-p :ordering (sequence c-m); c-dep, c-leaf, c-washed have :task build with distinct artifacts; c-washed task has :wash true :drone true; c-leaf :for (t1); no conventions, no how-nots, no existing artifacts.")
(fixture "wash and drone enabled" :input (:suite "tests/data/t4/wo-suite" :task "c-washed") :expected-output ("Contract Hash" "Task" "Acceptance Criteria" "Mode" "Contract" "Dependency Contracts" "Fixtures" "Semantic Conventions" "How-Nots" "Composability Requirements" "Testing Requirements" "Wash" "Drone Execution" "Chunk Context" "Files" "Spec Citations" "Completion Protocol") :notes "c-washed has :task (task ... :wash true :drone true); manifest default with worker wash allowed by the task override.")
(fixture "convention none sentence" :input (:suite "tests/data/t4/wo-suite" :task "c-leaf" :section "Semantic Conventions") :expected-output ("No semantic conventions apply to this contract." "Where a convention and a contract in the work order disagree, the contract governs, and the disagreement is a defect in one of them: report stuck rather than resolving it yourself, because a silent resolution hides the defect until integration.") :notes "with :section the adapter returns that section's non-empty body lines; the second sentence is r-work-order-template-6's own text (dc-fix6-b)")
(fixture "contracts written as macro calls" :input (:suite "tests/data/t1/macro-contracts" :task "f-a") :expected-output ("Contract Hash" "Task" "Acceptance Criteria" "Mode" "Contract" "Dependency Contracts" "Referenced Contracts" "Fixtures" "Semantic Conventions" "How-Nots" "Composability Requirements" "Testing Requirements" "Chunk Context" "Files" "Spec Citations" "Completion Protocol") :notes "the adapter loads with c-expand load-expanded; f-a exists only as a project macro call (dc-reneg-build6)")
(fixture "how to verify a writes-design task" :input (:suite "tests/data/t4/wo-kinds" :task "k-mig" :section "Acceptance Criteria") :expected-output ("Run every command from the project folder, the folder that holds wo-kinds/." "1. Every fixture passes: `taskdagger --suite wo-kinds contract-validate ID` reports every fixture ok for each of k-mig." "2. The tests at tests/test_mig.py pass, run with the test command the Semantic Conventions give; they include every fixture above plus tests of your own." "3. You may write under wo-kinds/, only the paths listed as yours; afterwards `taskdagger --suite wo-kinds expand` regenerates every output the root's :outputs rows list, and `taskdagger --suite wo-kinds expand --check` and `taskdagger --suite wo-kinds lint` report no errors." "4. Your code uses only the contracts listed under Dependency Contracts and Referenced Contracts, the standard library and what the Semantic Conventions allow." "5. You create or modify only the paths listed as yours under Task.") :notes "wo-kinds: suite.tdg (suite wk :contains (\"s.tdg\")); s.tdg: why w1, project k-p, module k-m :ordering (sequence k-doc k-mig); k-doc function contract with :task (task :kind docs ... :artifacts (\"docs/guide.md\")); k-mig function contract with :task (task :kind build :writes-design true ... :artifacts (\"wo-kinds/extra.tdg\")); each has an :entry and one fixture")
(fixture "docs task carries its sources" :input (:suite "tests/data/t4/wo-kinds" :task "k-doc") :expected-output ("Contract Hash" "Task" "Acceptance Criteria" "Mode" "Contract" "Dependency Contracts" "Fixtures" "Semantic Conventions" "How-Nots" "Composability Requirements" "Testing Requirements" "Chunk Context" "Source Material" "Files" "Spec Citations" "Completion Protocol"))
(fixture "writes-design task gets write safety" :input (:suite "tests/data/t4/wo-kinds" :task "k-mig") :expected-output ("Contract Hash" "Task" "Acceptance Criteria" "Mode" "Contract" "Dependency Contracts" "Fixtures" "Semantic Conventions" "How-Nots" "Composability Requirements" "Testing Requirements" "Write Safety" "Chunk Context" "Files" "Spec Citations" "Completion Protocol"))
(fixture "existing artifact under the project folder" :input (:suite "tests/data/t4/wo-built/design" :task "c-leaf") :expected-output ("Contract Hash" "Task" "Acceptance Criteria" "Mode" "Contract" "Dependency Contracts" "Fixtures" "Semantic Conventions" "How-Nots" "Composability Requirements" "Testing Requirements" "Write Safety" "Chunk Context" "Files" "Spec Citations" "Completion Protocol") :notes "wo-built: wo-suite's files under design/, plus src/leaf.hy in the project folder wo-built/; the artifact exists, so Write Safety is carried (dc-fix6-b)")
(fixture "a cited decision carries its why" :input (:suite "tests/data/t4/wo-cite" :task "c-leaf" :section "Spec Citations") :expected-output ("- t1" "  text: A leaf unit." "  why chain: t1 -> w1" "- w1" "  text: Work should be quick." "- d-fast" "  chose: one-pass" "  why: Speed matters more than reuse here.") :notes "wo-cite: wo-suite plus decision d-fast, named in c-leaf's invariant (dc-fix6-b)")
(fixture "template without a slot" :input (:suite "tests/data/t4/wo-suite" :task "c-leaf" :template "## Task\n") :expected-error KeyError :notes "adapter passes :template as the work-order template text; the order needs slots this one lacks (dc-fix6-b)")
(fixture "unknown task" :input (:suite "tests/data/t4/wo-suite" :task "nope") :expected-error KeyError)
```

Contract `f-split-adversarial`:
```lisp
(fixture "sections divided" :input (:suite "tests/data/t4/wo-suite" :task "c-leaf") :expected-output ((:implementation ("Contract Hash" "Task" "Acceptance Criteria" "Mode" "Contract" "Dependency Contracts" "Semantic Conventions" "How-Nots" "Composability Requirements" "Chunk Context" "Files" "Spec Citations" "Completion Protocol")) (:tests ("Contract Hash" "Task" "Acceptance Criteria" "Contract" "Fixtures" "Semantic Conventions" "Testing Requirements" "Spec Citations" "Completion Protocol"))) :notes "adapter generates the order, splits it and returns the headings of each half as two plists")
(fixture "not a work order" :input (:text "hello") :expected-error ValueError :notes "adapter passes text straight in; text without the H1 raises")
```

Contract `f-self-contained-check`:
```lisp
(fixture "clean minimal order" :input (:text "# Work Order: t\n## Task\nx\n## Testing Requirements\nTest path: tests/x.py\n## Completion Protocol\nDONE or STUCK\n") :expected-output ())
(fixture "skill path leaks" :input (:text "# Work Order: t\n## Task\nsee references/wash.md\n## Testing Requirements\nTest path: tests/x.py\n## Completion Protocol\nDONE or STUCK\n") :expected-output ((Diagnostic :code "O001" :severity error :subject "references/wash.md")))
(fixture "own skill output exempt" :input (:text "# Work Order: t\n## Task\nwrite references/wash.md\n## Testing Requirements\nTest path: tests/x.py\n## Completion Protocol\nDONE or STUCK\n" :own-outputs ("references/wash.md")) :expected-output ())
(fixture "own output with folders exempt" :input (:text "# Work Order: t\n## Task\nwrite skill/references/wash.md\n## Testing Requirements\nTest path: tests/x.py\n## Completion Protocol\nDONE or STUCK\n" :own-outputs ("skill/references/wash.md")) :expected-output () :notes "the token is the whole path, so it matches the task's artifact exactly")
(fixture "skill path forms flagged" :input (:text "# Work Order: t\n## Task\nsee references/ and skills/ and SKILL.md\n## Testing Requirements\nTest path: tests/x.py\n## Completion Protocol\nDONE or STUCK\n") :expected-output ((Diagnostic :code "O001" :severity error :subject "references/") (Diagnostic :code "O001" :severity error :subject "skills/") (Diagnostic :code "O001" :severity error :subject "SKILL.md")))
(fixture "carried dependency artifact exempt" :input (:text "# Work Order: t\n## Task\nread skill/references/a.md\n## Dependency Contracts\n- c-d: provider task c-d, status frozen\n  - artifacts: skill/references/a.md\n## Testing Requirements\nTest path: tests/x.py\n## Completion Protocol\nDONE or STUCK\n") :expected-output () :notes "the path is listed as a dependency artifact, so the order carries it")
(fixture "carried test data exempt" :input (:text "# Work Order: t\n## Task\nlist src/a.py\n## Fixtures\n(fixture \"f\" :input (:files (\"src/a.py\")) :expected-output ())\n## Testing Requirements\nTest path: tests/x.py\n## Completion Protocol\nDONE or STUCK\n" :known-ids ("w1")) :expected-output () :notes "a path in the order's own fixtures is test data the order carries")
(fixture "uncarried path still flagged" :input (:text "# Work Order: t\n## Task\nread skill/references/a.md and skill/references/b.md\n## Dependency Contracts\n- c-d: provider task c-d, status frozen\n  - artifacts: skill/references/a.md\n## Testing Requirements\nTest path: tests/x.py\n## Completion Protocol\nDONE or STUCK\n") :expected-output ((Diagnostic :code "O001" :severity error :subject "skill/references/b.md")) :notes "only the listed artifact is carried; the other path stays flagged")
(fixture "missing protocol" :input (:text "# Work Order: t\n## Task\nx\n## Testing Requirements\nTest path: tests/x.py\n") :expected-output ((Diagnostic :code "O003" :severity error :subject "Completion Protocol")))
(fixture "unresolved citation" :input (:text "# Work Order: t\n## Task\nx\n## Testing Requirements\nTest path: tests/x.py\n## Spec Citations\n- w9\n## Completion Protocol\nDONE or STUCK\n" :known-ids ("w1")) :expected-output ((Diagnostic :code "O002" :severity error :subject "w9")))
(fixture "only contract ids need a definition section" :input (:text "# Work Order: t\n## Task\nrun from design/ as brief ib1 says\n## Testing Requirements\nTest path: tests/x.py\n## Completion Protocol\nDONE or STUCK\n" :known-ids ("design" "ib1" "c-x") :contract-ids ("c-x")) :expected-output () :notes "a phase id in fixed text and a brief id in a quoted :source are words of the order, not contracts it names (dc-fix6-D, r6d-8)")
(fixture "no test path" :input (:text "# Work Order: t\n## Task\nx\n## Testing Requirements\nnone\n## Completion Protocol\nDONE or STUCK\n") :expected-output ((Diagnostic :code "O005" :severity error :subject "Testing Requirements")))
(fixture "text must be str" :input (:text 5) :expected-error TypeError)
```

Contract `f-gate-questions`:
```lisp
(fixture "healthy contract" :input (:suite "tests/data/t4/gate-suite" :id "f-good") :expected-output ())
(fixture "test cannot fail" :input (:suite "tests/data/t4/gate-suite" :id "f-nil-only") :expected-output ((Diagnostic :code "O010" :severity warning :subject "f-nil-only")) :notes "f-nil-only has an :entry and one fixture with :expected-output nil and no error fixture")
(fixture "inert mechanism" :input (:suite "tests/data/t4/gate-suite" :id "f-no-entry") :expected-output ((Diagnostic :code "O011" :severity warning :subject "f-no-entry")))
(fixture "uncontracted inverse" :input (:suite "tests/data/t4/gate-suite" :id "f-encode") :expected-output ((Diagnostic :code "O012" :severity warning :subject "f-encode")) :notes "f-encode and f-decode exist, both healthy otherwise, and no integration contract contains both")
(fixture "unknown contract" :input (:suite "tests/data/t4/gate-suite" :id "nope") :expected-error KeyError)
```

Contract `f-write-work-order`:
```lisp
(fixture "written under taskdagger dir" :input (:task "c-leaf" :text "# Work Order: c-leaf\n") :expected-output (:path ".taskdagger/work-orders/c-leaf.md" :same-text true) :notes "adapter writes into a fresh temporary root and reads the file back")
(fixture "written under the root's records dir" :input (:task "c-a" :text "# Work Order: c-a\n" :root "tests/data/t5/mini-built") :expected-output (:path "records/work-orders/c-a.md" :same-text true) :notes "adapter copies :root into the temporary root first (dc-fix6-b)")
(fixture "path escape refused" :input (:task "../x" :text "# Work Order: x\n") :expected-error ValueError)
```

Contract `f-work-orders`:
```lisp
(fixture "tier folders and an index" :input (:suite "tests/data/t1/macro-contracts") :expected-output (:index-rows 2 :paths ("c-m/f-a.md" "c-m/f-b.md" "index.md") :stamped true) :notes "every contract of the suite exists only as a project macro call; tier c-m holds f-a and f-b")
(fixture "generated from the tree alone" :input (:suite "tests/data/t4/wo-suite" :task "c-leaf" :section "Files") :expected-output ("This order is generated from the tree alone, so it lists no file: read each artifact before you change it.") :notes "with :task and :section the adapter returns that section's non-empty lines of the task's order instead (dc-fix6-b)")
(fixture "not a Model" :input (:raw 5) :expected-error TypeError :notes "adapter passes :raw straight to work-orders")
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
Test path: tests/t4/test_workorder.py
- Tests are part of this task, not a follow-up: the task is not done until they pass. They cover only this task's own artifacts (src/taskdagger/workorder.hy, tests/adapters/workorder.hy).
- Test scope: assert over your own artifacts only. Do not scan directories other tasks will write into: a test that asserts the exact contents of a shared directory fails the moment a later task adds a file. Where you own a repo-wide invariant (a layout contract), assert the invariant (superset, boundary), not a snapshot of current contents.
- The contract fixtures are the floor of your test suite, not the ceiling: beyond them, write unit tests for internal correctness, meaning state transitions, side effects, sub-component interactions and semantic alignment with the conventions.
- Prefer tests that set up a realistic condition with exactly one provably correct outcome, so any deviation, from any failure mode anticipated or not, registers as a failure: one correct alignment state, infinitely many detectable wrongs. Avoid tests that only check whether one specific thing went wrong one specific way.

## Write Safety
- Write existing files atomically: write a temporary file, then rename it.
- If write, swap and cleanup fit in one tool call, write atomically everywhere. If the swap needs a separate call, use atomic writes strategically: every tool call re-sends your whole context, so a separate swap roughly doubles the write's token cost; weigh your token, quota and context situation first.
- For a very large write that quota or tokens could cut off midway, split it into several smaller appends or parts, so an interruption loses one part, not the whole operation.

## Chunk Context
- Chunk: `c-t4-work`
- Members: `c-aar`, `c-scaffold`, `c-stubs`, `c-wash`, `c-wash-presets`, `c-workorder`
- Boundary contracts: none
- Cross-chunk stubs consumed: none
- Verification task: `i-t4-work`

## Files
This order is generated from the tree alone, so it lists no file: read each artifact before you change it.

## Spec Citations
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
- dc-fix6-A
  chose: maturity-in-record-and-runnable-tree
  why: Fix round 6, group A (build/review/r6a.md all findings, r6d blocker 1, r6c-5, r6c-7; shared decisions S1, S2, S5 of the fix6 brief, executor). Contracts are compiled from the one tree and locked to it (wt-expand, 09:48), so their gate outcomes live in the freeze record the gate writes, and the record holds the whole expanded contract's digest; the tree's predicates and citations are code and run (09:41); conventions trace to a type 0 or need node (10:21).
- dc-fix6-D
  chose: cli-runs-from-the-project-folder
  why: Fix round 6, group D (reviews r6d; brief shared decision S3): the CLI runs from the project directory, finds the root at ./design/suite.tdg else ./suite.tdg, and resolves path arguments against the working directory; only tree-internal defaults are root-relative (dc-suite-root keeps the design folder as the root). The rest closes the end-to-end journey r6d walked: a legacy dag.json reaches a build, lint refuses what every command refuses, evidence is checked against its subject, and pack carries the run records.
- dc-fix6-b
  chose: plan-state-and-work-orders-follow-the-tree
  why: Fix round 6, group B (reviews r6b-1 to r6b-10, executor brief fix6). Each item restores what the contract or type 0's rulings already said: the lifecycle closes on the project's own design, work-order prose comes from tree nodes (2026-12-23 09:48 and 09:52), paths and settings come from the project folder, the root's records dir and the project's manifest, and the why reaches the worker.
- dc-loader-forms
  chose: inject-forms
  why: c-loader exposes load-forms(dict name -> list of nodes); load-suite and load-texts call it. The CLI's legacy path calls bridge load-json-forms, then load-forms.
- dc-migrate-source
  chose: contracts-compiled-from-macro-calls
  why: m-contracts-to-source, 2026-12-24 (executor): contract source moves from design/contracts/*.tdg to design/modules/*.tdg as calls of the project macros in design/macros.tdg (fn-contract, tier, build-module, integration, doc-unit); the root reaches macros.tdg and modules/*.tdg and declares (expansion :dir "contracts"); design/contracts/ is deleted and regenerated by taskdagger expand, never edited. Re-expansion reproduces the recorded recipe v2 hash of every contract that existed before the move: 0 hashes changed by the move. Two hashes changed in this decision for another reason: c-lint-expansion and f-check-expansion gained the record-row rule (renegotiated frozen, broken, re-frozen, below). 16 build modules (and c-lint-expansion) list :covers after :for in their expanded text now, because build-module emits one field order; field order is not hash-bearing (recipe v2 hashes signature, invariants, side effects and fixtures). The freeze record is re-recorded over expanded output, which ends the bootstrap freeze (dc-redo-r5).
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
- dc-settings
  chose: dotted-settings-from-c-manifest
  why: Settings are read only through c-manifest get-setting(manifest, 'a.b'); keys: readiness, enforcement.mode (spec-only|validated|enforced, default validated), enforcement.chunk-gate (default contract), enforcement.start-on-observed (default false), quality.threshold (int 0..100, default 50, from v2's 0.5).
- dc-short-hash
  chose: sixteen-hex-everywhere
  why: Displayed and recorded short hashes are the first 16 hex of SHA-256; comparisons against a short hash compare that prefix.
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
- wt-archive
  text: Store fulfilled contracts by hash with their evidence and look them up with exact, convention-mismatch, partial and near-miss verdicts.
  why chain: wt-archive -> w-durable
- w-durable
  text: A contract outlives every implementation written for it. Fulfilled contracts are the durable unit of value: they can be cached, replayed and reused across projects, while implementations are disposable proofs that the contract can be met.
  type 0 source: claude.ai chat aad05add (Python LSP integration), 2026-10-26 t42, Taskdagger Revisions artifact section 1
  type 0 quote: "rock solid clean code which is endlessly reusable and easily debuggable would more than offset the contract size"
- wt-docs
  text: Generate every human-facing document (README, walkthrough, scenarios, prose view, plan summary, status and summary docs) and diagram view by expanding gloss and template nodes of the tree; readable prose comes from nowhere else; detect stale or hand-edited output byte for byte.
  why chain: wt-docs -> w-agent-first -> w-one-source
- w-agent-first
  text: Almost every file this system reads or writes is read by an agent, not a person. Formats are built for exact parsing and low token cost; human-facing documents are generated from them.
  type 0 source: type 0 saved memory (stated)
  type 0 quote: "Formats agents read/write optimized for token efficiency and AI ergonomics, not humans"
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
- w-checkable
  text: Specs fail quietly when their statements cannot be checked: undefined terms, dangling references, claims with no source, prose that names fields the schema lacks. Every statement in the tree is addressable and every reference is checked by code.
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
- w-portable
  text: Work must be movable and reusable anywhere: no hard-coded home paths, every unit self-contained, every dependency declared.
  type 0 source: type 0 saved memory (stated)
  type 0 quote: "Portability always: no hardcoded home paths, self-contained units"
- w-proof
  text: A part is done when evidence shows it does what its contract says, not when its author says so. Every part is proven against its fixtures in isolation, and composition is proven again at each chunk and tier boundary.
- wt-model
  text: Load a suite into one typed tree with a single id namespace, collecting every error with its file, line and column instead of stopping at the first.
  why chain: wt-model -> w-checkable -> w-one-source
- wt-plan
  text: Derive tasks, dependency edges, chunks and tiers from the project contract's ordering and bindings, and validate the plan: no cycles, every task has a test path and unique artifacts, every tier has an integration task, chunk invariants hold, phases never depend on later phases.
  why chain: wt-plan -> w-one-source -> w-parallel
- w-parallel
  text: Work that depends on other work should still start as soon as the interface between them is agreed. Freezing the contract, not finishing the upstream code, is what makes a task ready, so chains of dependent work become pools of parallel work.
- wt-read
  text: Read .tdg files into position-tagged nodes under one grammar both an in-house reader and Hy's reader accept, and write any node back in canonical form whose SHA-256 is its identity. Reading never decides whether a form may be evaluated: every form is code that Hy can evaluate and macro-expand.
  why chain: wt-read -> w-one-source -> w-agent-first -> w-checkable
- wt-ready
  text: Compute which tasks may start under parallel, sequential or hybrid readiness and the contract, stub or verified chunk gate.
  why chain: wt-ready -> w-parallel
- wt-state
  text: Track task and chunk status through legal transitions only, with roll-up, contract break cascades, retries, evidence-backed verification, locked persistence and a consistency check.
  why chain: wt-state -> w-proof -> w-parallel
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
- w-surface
  text: Items that were noticed once and never written down are the ones that break a build late. At each gate the working context is swept for anything not yet surfaced, and the sweep stops when it runs dry.
  type 0 source: type 0 saved memory (stated)
  type 0 quote: "Context wash stops when it runs dry"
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

