"i-t5-surface: the documented lifecycle with the installed CLI, the real CLI on taskdagger's own suite, a legacy dag.json, the bundle check, multiedit's tests, the tools table and expansion drift. Every CLI run uses --sexp; no JSON is parsed (dc-json-ban)."

(import contextlib
        io
        os
        re
        shutil
        subprocess
        sys
        tempfile
        taskdagger.reader [read-text read-file]
        taskdagger.fixtures [from-data]
        taskdagger.nodes [SList]
        taskdagger.cli [main COMMANDS GENERATORS])

(setv DESIGN "design"
      LEGACY "tests/data/t5/legacy/dag.json"
      LEGACY-CONFLICT (os.path.abspath "tests/data/t5/legacy/dag-conflict.json")
      TOOLS-MD "skill/references/tools.md"
      MULTIEDIT-TESTS ["tests/t5/test_multiedit.py" "tests/t5/test_multiedit_v2.py"]
      FREEZE-EXPECTED #{"C206" "C280"}
      PACKAGE-PARTS ["design" "build" "skill" "README.md"]
      CLOCK "2026-12-22T00:00:00Z"
      REVIEW ":review (review :by \"type 2 reviewer\" :at \"2026-12-22\")")

;; ---------------------------------------------------------------- results

(defn parse-result [text]
  "dict data, diagnostics (list of dicts), exit of one --sexp result form."
  (setv node (get (read-text text "<stdout>") 0))
  (from-data (SList (cut node 1 None))))

(defn errors [r] (lfor d (get r "diagnostics") :if (= (get d "severity") "error") (get d "code")))
(defn codes [r] (lfor d (get r "diagnostics") (get d "code")))
(defn clean? [r] (and (= (get r "exit") 0) (not (errors r))))
(defn data [r] (get r "data"))

(defn failures [steps]
  "Names of the (name ok) STEPS that failed."
  (lfor [name ok] steps :if (not ok) name))

;; ---------------------------------------------------------------- the CLI in process (own suite, legacy, bundle)

(defn cli [argv]
  "Parsed result of one in-process CLI run with --sexp."
  (setv out (io.StringIO))
  (main (+ (list argv) ["--sexp"]) (dict os.environ) out)
  (parse-result (.getvalue out)))

(defn ok-run? [argv] (clean? (cli argv)))

;; ---------------------------------------------------------------- the installed CLI (lifecycle)

(defn cli-argv []
  "The installed package run as `python -m taskdagger`, which the tools doc names as the same command; the console
  script differs in one way that matters here: it does not put the working directory on the import path, so
  fixture entries of the project under test (tests.adapters.MODULE) would not import."
  [sys.executable "-m" "taskdagger"])

(defn run [cwd argv]
  "CompletedProcess of one installed-CLI run in CWD with the fixed clock."
  (subprocess.run (+ (cli-argv) (list argv)) :cwd cwd :capture-output True :text True
                  :env (| (dict os.environ) {"TASKDAGGER_NOW" CLOCK})))

(defn sx [cwd #* argv]
  "Parsed --sexp result of one installed-CLI run in CWD."
  (parse-result (. (run cwd [#* argv "--sexp"]) stdout)))

(defn td [cwd #* argv]
  "Parsed --sexp result of one run in CWD on the suite root design/ (dc-suite-root)."
  (sx cwd "--suite" "design" #* argv))

(defn td-text [cwd #* argv]
  "stdout and exit of one text run in CWD on design/."
  (setv r (run cwd ["--suite" "design" #* argv]))
  {"out" r.stdout "exit" r.returncode})

;; ---------------------------------------------------------------- files

(defn write [root rel text]
  (setv path (os.path.join root rel))
  (os.makedirs (os.path.dirname path) :exist-ok True)
  (with [f (open path "w" :encoding "utf-8")] (.write f text))
  path)

(defn read [root rel]
  (with [f (open (os.path.join root rel) :encoding "utf-8")] (.read f)))

(defn append [root rel text]
  (with [f (open (os.path.join root rel) "a" :encoding "utf-8")] (.write f text)))

(defn edit [root rel old new]
  "Replace OLD by NEW once in REL; AssertionError when OLD is absent."
  (setv text (read root rel))
  (assert (in old text) f"{old !r} not in {rel}")
  (write root rel (.replace text old new 1)))

(defn records [root rel head]
  "id -> keyword fields of every (HEAD ID :k v ...) form in ROOT/REL."
  (dfor n (read-file (os.path.join root rel))
        :if (and (isinstance n SList) (> (len n) 1) (= (str (get n 0)) head))
        (str (get n 1)) (from-data (SList (cut n 2 None)))))

;; ---------------------------------------------------------------- the worked project (references/orchestrator.md Freezing)

(defn evidence [contract ok]
  (setv flag (if ok "true" "false") detail (if ok "2 passed" "1 failed"))
  (+ f"(evidence :contract \"{contract}\" :label \"fixtures\" :ok {flag} "
     f":detail \"{detail}\" :actual \"nil\" :at \"{CLOCK}\")\n"))

(defn ev [p id [ok True]]
  "Write the Evidence record of ID (a task or chunk) under the records dir and return its path from the project
  folder, the path argument the commands take (dc-fix6-D S3); evidence names its own subject (CE008 otherwise)."
  (setv rel f"design/.taskdagger/evidence/{id}-{(if ok "ok" "fail")}.sexp")
  (write p rel (evidence id ok))
  rel)

(defn function-contract [id entry signature fixtures kind test-path artifacts]
  (+ f"(contract {id} :level function :maturity provisional :for (wt-add) {REVIEW}\n"
     f"  :interface (interface :description \"{id}.\" :signature \"{signature}\" :side-effects (none) :entry \"{entry}\")\n"
     f"  :fixtures ({fixtures})\n"
     f"  :task (task :kind {kind} :test-path \"{test-path}\" :artifacts ({artifacts})))\n"))

(setv BRIEF "(intent-brief ib1 :thesis \"A tiny calculator library.\" :problem \"People need to add numbers.\" :solution-shape \"One module that adds.\" :success-criteria (\"add of 1 and 2 is 3\") :non-goals (\"Multiplication\"))\n"
      SPEC "(term adder :cat component :text \"The function that adds two integers.\")\n(what wt-add :term adding :for (w-1) :text \"Add two integers and return the sum.\")\n(how hw-add :term plain-plus :for (wt-add) :text \"Use the plus operator.\")\n"
      ADD-FX "(fixture \"happy\" :input (:a 1 :b 2) :expected-output 3) (fixture \"bad type\" :input (:a \"x\" :b 2) :expected-error TypeError)"
      INT-FX "(fixture \"double\" :input (:n 2) :expected-output 4) (fixture \"bad type\" :input (:n \"q\") :expected-error TypeError)"
      SUB-FX "(fixture \"happy\" :input (:a 3 :b 2) :expected-output 1) (fixture \"bad type\" :input (:a \"x\" :b 2) :expected-error TypeError)"
      ADAPTER "from src.calc.ops import add as _add, sub as _sub\n\ndef add(a, b):\n    return _add(a, b)\n\ndef sub(a, b):\n    return _sub(a, b)\n\ndef integ(n):\n    return _add(n, n)\n"
      OPS "def _ints(*xs):\n    if not all(isinstance(x, int) for x in xs):\n        raise TypeError(\"ints only\")\n\ndef add(a, b):\n    _ints(a, b)\n    return a + b\n\ndef sub(a, b):\n    _ints(a, b)\n    return a - b\n"
      TDAG "{\"tasks\": [{\"id\": \"a\", \"description\": \"First\", \"dependencies\": []}, {\"id\": \"b\", \"description\": \"Second\", \"dependencies\": [\"a\"]}]}\n"
      CONTRACTS "design/contracts/calc.tdg"
      LEDGER "design/.taskdagger/freezes.tdg"
      STATE "design/.taskdagger/state.tdg")

(defn contracts-text [members]
  "The calculator project with module c-core containing MEMBERS."
  (+ f"(contract c-calc :level project :maturity provisional :for (wt-add) {REVIEW}\n"
     "  :interface (interface :description \"The calculator project.\")\n"
     "  :hierarchy (contains c-core) :ordering (sequence c-core))\n"
     f"(contract c-core :level module :maturity provisional :for (wt-add) {REVIEW}\n"
     "  :interface (interface :description \"Core tier.\")\n"
     f"  :hierarchy (contains {members}) :ordering (sequence {members}))\n"
     (function-contract "c-add" "tests.adapters.calc:add" "add(a: int, b: int) -> int" ADD-FX "build"
                        "tests/test_add.py" "\"src/calc/ops.py\" \"tests/adapters/calc.py\"")
     (function-contract "i-calc" "tests.adapters.calc:integ" "integ(n: int) -> int" INT-FX "integration"
                        "tests/test_integ.py" "\"tests/test_integ.py\"")))

(setv SUB (function-contract "c-sub" "tests.adapters.calc:sub" "sub(a: int, b: int) -> int" SUB-FX "build"
                             "tests/test_sub.py" "\"src/calc/sub_notes.txt\""))

(defn state-of [p]
  "The saved run state: the keyword fields of its one top-level form."
  (from-data (SList (cut (get (read-file (os.path.join p STATE)) 0) 1 None))))

;; ---------------------------------------------------------------- lifecycle steps (each True on its documented outcome)

(defn s-scaffold [w]
  (write (get w "tmp") "brief.tdg" BRIEF)
  (and (clean? (sx (get w "tmp") "scaffold" "brief.tdg" "proj"))
       (clean? (td (get w "p") "lint"))))

(defn s-author [w]
  (setv p (get w "p"))
  (append p "design/spec.tdg" SPEC)
  (edit p "design/suite.tdg" "\"scenarios.tdg\")" "\"scenarios.tdg\" \"contracts/calc.tdg\" \"walkthrough.tdg\")")
  (write p CONTRACTS (contracts-text "c-add i-calc"))
  (write p "design/walkthrough.tdg" "(walk wk-1 :step 1 :validates (wt-add) :text \"Call add(1, 2), get 3.\")\n")
  (for [rel ["src/__init__.py" "src/calc/__init__.py" "tests/__init__.py" "tests/adapters/__init__.py"]]
    (write p rel ""))
  (write p "src/calc/ops.py" OPS)
  (write p "tests/adapters/calc.py" ADAPTER)
  (and (clean? (td p "expand")) (clean? (td p "expand" "--check")) (clean? (td p "lint"))
       (clean? (td p "contract-validate" "c-add")) (clean? (td p "contract-validate" "i-calc"))))

(defn frozen-everywhere? [p ids]
  "The freeze record holds each of IDS, the source states no :maturity (it lives in the record: dc-fix6-A, S1), and
  contract-status counts one frozen contract per record entry."
  (setv ledger (records p LEDGER "freeze")
        tree (read p CONTRACTS)
        status (data (td p "contract-status")))
  (and (all (gfor i ids (in i ledger)))
       (not (re.search r":maturity (frozen|broken)" tree))
       (= (.get status "frozen") (len ledger))))

(defn s-freeze [w]
  (setv p (get w "p") ids ["c-add" "i-calc"])
  (and (all (lfor i ids (clean? (td p "freeze-contract" i))))
       (frozen-everywhere? p ids)
       (not (os.path.exists (os.path.join p STATE)))))

(defn s-plan [w]
  (setv r (td (get w "p") "plan"))
  (and (clean? r) (= (get (get (data r) "chunks") "c-core") ["c-add" "i-calc"])))

(defn s-sync-after-edit [w]
  (setv p (get w "p"))
  (assert (clean? (td p "init")) "init")
  (edit p CONTRACTS "(contains c-add i-calc) :ordering (sequence c-add i-calc)"
        "(contains c-add c-sub i-calc) :ordering (sequence c-add c-sub i-calc)")
  (append p CONTRACTS SUB)
  (and (clean? (td p "ready")) (clean? (td p "task" "c-sub"))
       (clean? (td p "sync"))
       (in "c-sub" (get (state-of p) "tasks"))
       (clean? (td p "freeze-contract" "c-sub"))))

(defn s-init-force [w]
  (setv p (get w "p"))
  (and (clean? (td p "init" "--force"))
       (all (gfor i ["c-add" "c-sub" "i-calc"]
                  (= (get (get (get (state-of p) "contracts") i) "maturity") "frozen")))))

(defn s-work-order [w]
  (setv text (get (td-text (get w "p") "work-order" "c-add") "out")
        header (re.search r"## Contract\n(\w+)\." text) tree (re.search r":maturity (\w+)" text))
  (and header tree (= (.lower (.group header 1)) (.group tree 1) "frozen")))

(defn run-task [p id]
  (and (clean? (td p "start" id))
       (clean? (td p "report-done" id "--evidence" (ev p id)))
       (clean? (td p "complete" id))))

(defn s-tasks [w]
  (setv p (get w "p"))
  (assert (clean? (td p "start" "c-add")) "start")
  (setv refused (td p "report-done" "c-add" "--evidence" (ev p "c-add" False)))
  (and (= (get refused "exit") 1) (= (codes refused) ["CE007"])
       (clean? (td p "report-done" "c-add" "--evidence" (ev p "c-add")))
       (clean? (td p "complete" "c-add"))
       (run-task p "c-sub")))

(defn s-chunk [w]
  "Finish every ready task; completion-report is incomplete until record-evidence 1..7 and chunk-verify; then complete."
  (setv p (get w "p"))
  (for [_ (range 5)]
    (setv ready (data (td p "ready")))
    (when (not ready) (break))
    (for [t ready] (assert (run-task p t) t)))
  (setv before (td p "completion-report"))
  (assert (and (= (get before "exit") 1) (not (get (data before) "complete"))) "complete before chunk-verify")
  (assert (clean? (td p "chunk-start" "c-core")) "chunk-start")
  (for [n (range 1 8)]
    (assert (clean? (td p "record-evidence" "--chunk" "c-core" "--check" (str n) "--evidence" (ev p "c-core"))) f"check {n}"))
  (assert (clean? (td p "chunk-verify" "c-core")) "chunk-verify")
  (for [t (or (data (td p "ready")) [])] (assert (run-task p t) t))
  (setv after (td p "completion-report"))
  (and (= (get after "exit") 0) (get (data after) "complete")))

(defn s-archive [w]
  (setv p (get w "p") p2 (os.path.join (get w "tmp") "second")
        archive (os.path.join p "design/.taskdagger/contract-archive"))
  (assert (clean? (td p "archive-save" "c-add")) "archive-save")
  (setv hit (data (td p "archive-lookup" "c-add")))
  (shutil.copytree p p2 :ignore (shutil.ignore-patterns ".taskdagger"))
  (setv replay (td p2 "replay-report" "--archive" archive))
  (and hit (= (get (get hit 0) "verdict") "hit") (clean? replay)
       (in "c-add" (str (data replay)))))

(defn s-aar [w]
  (setv p (get w "p") rel (.strip (get (td-text p "aar-scaffold" "milestone" "m1" "--file") "out"))
        draft (td p "aar-validate" rel))
  (assert (and (.startswith rel "design/.taskdagger/aar/") (in "E006" (codes draft))) f"draft {rel} {(codes draft)}")
  (write p rel
         (+ "(aar-milestone m1 :milestone \"calc core\" :generated-at \"2026-12-22T00:00:00Z\" :harness \"cli\" :total-tasks 3 :completed 3 :chunks-total 1 :chunks-verified 1 :findings (f1))\n"
            "(finding f1 :text \"A marker line slipped into the spec.\" :shape \"stray marker\" :detector \"QQQ-MARK\")\n"))
  (append p "design/spec.tdg" ";; QQQ-MARK left here\n")
  (setv compiled (td p "aar-compile") pre (td p "wash-prewash"))
  (and (clean? (td p "aar-validate" rel))
       (in "f1" (str (data compiled)))
       (= (get (data pre) "findings") 1)
       (not (any (gfor d (get pre "diagnostics") (in ".taskdagger/aar" (str (.get d "subject" ""))))))))

(defn s-wash [w]
  (setv p (get w "p") rec (data (td p "wash-start" "--phase" "blueprint" "--about" "plan")) id (get rec "id"))
  (write p "pass1.txt" "No findings.\n")
  (and (clean? (td p "wash-prompt" id))
       (clean? (td p "wash-collect" id "pass1.txt" "--tokens" "10"))
       (= (get (data (td p "wash-load" id)) "passes") 1)
       (= (.strip (get (td-text p "wash-status") "out")) "no worker-phase washes")
       (clean? (td p "wash-start" "--phase" "worker" "--about" "c-add"))
       (= (len (data (td p "wash-status"))) 1)))

(defn s-docs [w]
  (setv p (get w "p"))
  (and (clean? (td p "render-docs")) (clean? (td p "render-docs" "--check"))))

(defn plan-shape [r]
  (setv d (data r))
  {"tasks" (dfor [i t] (.items (get d "tasks")) i (sorted (get t "deps"))) "chunks" (get d "chunks")})

(defn contract-shape [r]
  "id -> maturity for every module and function contract (a dag.json has no project contract: its epic stands in)."
  (dfor row (data r) :if (!= (get row "level") "project") (get row "id") (get row "maturity")))

(defn fixture-labels [text]
  (sorted (re.findall r"\(fixture \"([^\"]+)\"" text)))

(defn s-round-trip [w]
  "from-sexpr on the multi-file root to a dag.json outside the root, then to-sexpr back: the same plan, record-backed contracts and fixtures."
  (setv p (get w "p") tmp (get w "tmp") rt (os.path.join tmp "rt"))
  (setv out (sx p "from-sexpr" "design/suite.tdg" "--out" "../out/d.json"))
  (assert (clean? out) "from-sexpr")
  (os.makedirs rt)
  (assert (clean? (sx rt "to-sexpr" "../out/d.json" "--out" "back/suite.tdg")) "to-sexpr")
  (setv back (os.path.join rt "back"))
  (and (= (plan-shape (td p "plan")) (plan-shape (sx back "plan")))
       (= (fixture-labels (read p CONTRACTS)) (fixture-labels (read back "suite-forms.tdg")))
       (= (contract-shape (td p "contracts")) (contract-shape (sx back "contracts")))))

(defn s-migrate [w]
  (setv p (get w "p"))
  (write p "tdag.json" TDAG)
  (setv r (td-text p "migrate" "tdag.json"))
  (and (= (get r "exit") 0) (.startswith (get r "out") "(")
       (not (os.path.exists (os.path.join p "tdag.tdg"))) (not (os.path.exists (os.path.join p "design/tdag.tdg")))))

(defn s-legacy [w]
  (setv r (sx (get w "tmp") "--dag" LEGACY-CONFLICT "ready"))
  (and (= (get r "exit") 0) (data r) (in "U001" (codes r)) (not (errors r))))

(defn s-frozen-edit [w]
  "Editing a frozen contract: verify-hashes and verify-state report CC008 and the contract reads broken. Every task is
  complete by now, so 'its task blocked' shows as the broken contract its task provides (nothing is left to start)."
  (setv p (get w "p"))
  (edit p CONTRACTS "\"add(a: int, b: int) -> int\"" "\"add(a: int, b: int, c: int) -> int\"")
  (setv vh (td p "verify-hashes") vs (td p "verify-state"))
  (and (= (get vh "exit") 1) (in "CC008" (codes vh)) (in "CC008" (codes vs))
       (in "c-add" (data (td p "broken")))))

(setv STEPS [#("scaffold" s-scaffold) #("author" s-author) #("freeze" s-freeze) #("plan" s-plan)
             #("sync after plan edit" s-sync-after-edit) #("init --force keeps freezes" s-init-force)
             #("work-order header" s-work-order) #("tasks and evidence" s-tasks) #("chunk verify and completion" s-chunk)
             #("archive" s-archive) #("aar" s-aar) #("wash" s-wash) #("render-docs" s-docs)
             #("sexpr round trip" s-round-trip) #("migrate" s-migrate) #("legacy U001" s-legacy)
             #("frozen edit detected" s-frozen-edit)])

(defn run-step [f w]
  "None when step F holds, else the reason."
  (try (if (f w) None "outcome not as documented")
       (except [e Exception] f"{(. (type e) __name__)}: {e}")))

(defn lifecycle-detail []
  "[(step reason)] for every lifecycle step whose documented outcome did not hold."
  (with [tmp (tempfile.TemporaryDirectory)]
    (setv w {"tmp" tmp "p" (os.path.join tmp "proj")})
    (lfor [name f] STEPS :setv why (run-step f w) :if why #(name why))))

(defn lifecycle []
  "Names of the lifecycle steps whose documented outcome did not hold."
  (lfor [name _] (lifecycle-detail) name))

;; ---------------------------------------------------------------- own suite

(defn tree-bytes [root]
  "path -> bytes of every file under ROOT, to prove nothing was written there."
  (dfor [d _ names] (os.walk root) n names
        :setv full (os.path.join d n)
        (os.path.relpath full root) (with [h (open full "rb")] (.read h))))

(defn freeze-gate-only? []
  "freeze-check f-main reports only C206 and C280."
  (setv diags (get (cli ["--suite" DESIGN "freeze-check" "f-main"]) "diagnostics"))
  (and diags (<= (sfor d diags (get d "code")) FREEZE-EXPECTED)))

(defn pack-round-trip? [tmp]
  "pack design/ to a temp file, unpack it into a temp dir, pack that again: the same bytes."
  (setv one (os.path.join tmp "one.pack") two (os.path.join tmp "two.pack") out (os.path.join tmp "unpacked"))
  (and (ok-run? ["--suite" DESIGN "pack" "--out" one])
       (ok-run? ["--suite" DESIGN "unpack" one "--out" out])
       (ok-run? ["--suite" out "pack" "--out" two])
       (= (read tmp "one.pack") (read tmp "two.pack"))))

(defn own-suite []
  (setv before (tree-bytes DESIGN))
  (with [tmp (tempfile.TemporaryDirectory)]
    (setv copy (os.path.join tmp "design"))
    (shutil.copytree DESIGN copy)
    (setv steps [#("lint" (ok-run? ["--suite" DESIGN "lint"]))
                 #("plan" (ok-run? ["--suite" DESIGN "plan"]))
                 #("ready" (ok-run? ["--suite" DESIGN "ready"]))
                 #("work-order c-cli" (ok-run? ["--suite" DESIGN "work-order" "c-cli"]))
                 #("schema-export" (with [_ (contextlib.chdir tmp)] (ok-run? ["--suite" copy "schema-export" "--out" "gen/schema.tdg"])))
                 #("freeze-check f-main" (freeze-gate-only?))
                 #("render-docs" (ok-run? ["--suite" copy "render-docs"]))
                 #("render-docs --check" (ok-run? ["--suite" copy "render-docs" "--check"]))
                 #("render-views --check" (ok-run? ["--suite" DESIGN "render-views" "--check"]))
                 #("pack round trip" (pack-round-trip? tmp))]))
  (failures (+ steps [#("design untouched" (= (tree-bytes DESIGN) before))])))

;; ---------------------------------------------------------------- legacy, bundle, multiedit, tools table

(defn legacy []
  (failures (lfor c ["status" "ready" "schema-check"] #(c (ok-run? ["--dag" LEGACY c])))))

(defn bundle []
  (setv r (cli ["--suite" "." "package" "--check"]))
  (failures [#("package --check" (and (= (get r "exit") 0) (not (get r "diagnostics"))))]))

(defn multiedit []
  (setv r (subprocess.run [sys.executable "-m" "pytest" "-q" "-p" "no:cacheprovider" #* MULTIEDIT-TESTS]
                          :capture-output True))
  (failures [#("multiedit tests" (= r.returncode 0))]))

(defn table-commands [text]
  "Command names in the first column of every table of the Commands section of TEXT."
  (setv section (next (gfor s (re.split r"(?m)^## " text) :if (.startswith s "Commands") s) ""))
  (set (re.findall r"(?m)^\| `([^`]+)` \|" section)))

(defn tools-table []
  (failures [#("tools table" (= (table-commands (read "." TOOLS-MD)) (set COMMANDS)))]))

;; ---------------------------------------------------------------- expansion drift

(defn copy-package [tmp]
  "A temp copy of the package parts the expansion reads and writes; the copy's root."
  (setv dst (os.path.join tmp "pkg"))
  (for [part PACKAGE-PARTS]
    (if (os.path.isdir part)
        (shutil.copytree part (os.path.join dst part))
        (do (os.makedirs dst :exist-ok True) (shutil.copy part (os.path.join dst part)))))
  dst)

(defn write-expansion [design]
  "Write every output of a fresh expansion of DESIGN with the real GENERATORS; path -> text."
  (import taskdagger.loader [load-suite] taskdagger.expand [collect-macros expand-tree root-record])
  (setv [model _] (load-suite design)
        [record _] (root-record design)
        outs (. (expand-tree model (get (collect-macros model) 0) GENERATORS record) outputs))
  (for [[p t] (.items outs)] (write design p t))
  outs)

(defn first-under [outs prefix suffix]
  (next (gfor p (sorted outs) :if (and (.startswith (os.path.normpath p) prefix) (.endswith p suffix)) p)))

(defn l6-codes [design]
  "(code subject) of every L6xx diagnostic of the CLI lint on DESIGN."
  (sorted (gfor d (get (cli ["--suite" design "lint"]) "diagnostics") :if (.startswith (get d "code") "L6")
                #((get d "code") (get d "subject")))))

(defn expansion-drift []
  (with [tmp (tempfile.TemporaryDirectory)]
    (setv design (os.path.join (copy-package tmp) "design")
          outs (write-expansion design)
          order (first-under outs (os.path.normpath "../build/workorders") ".md")
          stub (first-under outs "records/stubs" ".py"))
    (for [p [order stub]] (append design p " "))
    (setv found (l6-codes design)))
  (failures [#("edited order and stub give L601 each, nothing else from L6xx"
               (= found (sorted [#("L601" (os.path.normpath order)) #("L601" (os.path.normpath stub))])))]))

(setv CASES {"lifecycle" lifecycle "own-suite" own-suite "legacy" legacy "bundle" bundle
             "multiedit" multiedit "tools-table" tools-table "expansion-drift" expansion-drift})

(defn integration [case]
  "(:failed F): the names of CASE's steps that failed; KeyError for an unknown case."
  {"failed" ((get CASES case))})
