"Builds the one Markdown document a worker sees for one task, and lints it for self-containment."

(import datetime [datetime timezone]
        hashlib
        os
        re
        taskdagger.nodes [Sym Kw Str SList]
        taskdagger.writer [write-canonical write-pretty]
        taskdagger.diag [Diagnostic]
        taskdagger.model [Model field ids children of-head]
        taskdagger.expand [suite-digest]
        taskdagger.hashing [hash-input-from-form hash-v2]
        taskdagger.manifest [defaults get-setting task-settings records-path]
        taskdagger.archive [archive-lookup]
        taskdagger.wash_presets [load-preset preset-text]
        taskdagger.fsutil [resolve-in-root atomic-write utc-now])

(setv ORDER ["Contract Hash" "Task" "Acceptance Criteria" "Mode" "Contract" "Dependency Contracts" "Referenced Contracts"
             "Fixtures" "Semantic Conventions" "How-Nots" "Composability Requirements" "Testing Requirements" "Write Safety"
             "Wash" "Drone Execution" "Chunk Context" "Warm Start" "Source Material" "Files" "Spec Citations"
             "Completion Protocol"]
      REQUIRED ["Task" "Testing Requirements" "Completion Protocol"]
      IMPLEMENTATION-DROP #{"Fixtures" "Testing Requirements"}
      TESTS-KEEP #{"Contract Hash" "Task" "Acceptance Criteria" "Contract" "Fixtures" "Semantic Conventions"
                   "Testing Requirements" "Spec Citations" "Completion Protocol"}
      WARM-VERDICTS #{"hit_convention_mismatch" "warm_start_candidate"}
      INVERSES [["read" "write"] ["encode" "decode"] ["parse" "serialize"] ["load" "save"] ["to" "from"]]
      CARRY-WHOLE #{"Write Safety" "Files" "Fixtures" "Source Material"}
      DATA-RE (re.compile r"tests/data/[^\s\"'`)]*[^\s\"'`).,;:]")
      H1-PREFIX "# Work Order: "
      SKILL-RE (re.compile r"(?:[A-Za-z0-9_.-]+/)*(?:references/[^\s`)\"'\\]*|skills/[^\s`)\"'\\]*|SKILL\.md)")
      ID-RE (re.compile r"`([A-Za-z][A-Za-z0-9_-]*)`")
      WORD-RE (re.compile r"[A-Za-z][A-Za-z0-9_]*(?:-[A-Za-z0-9_]+)*")
      SRC-RE (re.compile r"src/[A-Za-z0-9_./-]*[A-Za-z0-9_]")
      DEF-RES [(re.compile r"^\((?:[a-z][a-z-]*) ([A-Za-z][A-Za-z0-9_-]*)" re.M)
               (re.compile r"^\s*- `([A-Za-z][A-Za-z0-9_-]*)`(?::| \()" re.M)
               (re.compile r"^- (?:Owner|Chunk|Verification task): `([A-Za-z][A-Za-z0-9_-]*)`" re.M)
               (re.compile r"^### ([A-Za-z][A-Za-z0-9_-]*)" re.M)
               (re.compile r"^- ([A-Za-z][A-Za-z0-9_-]*)$" re.M)]
      DATA-ENTRY-RE (re.compile r"^;;\s+(tests/data/\S+?):")
      TEMPLATE-FILE (os.path.join (os.path.dirname (os.path.abspath __file__)) "templates" "work-order.md")
      SLOT-RE (re.compile r"\{([a-z][a-z-]*)\}"))

;; ---------------------------------------------------------------- the work-order template (prose lives in the tree)

(defn read-template [[path None]]
  "Text of the shipped work-order template, the view of taskdagger's own template t-work-order (dc-fix6-b)."
  (with [f (open (or path TEMPLATE-FILE) :encoding "utf-8")] (.read f)))

(defn parse-template [text]
  "{#(SECTION KEY): [block ...]} of a rendered work-order template: '## ' opens a section, '### ' one slot of it,
  empty lines part the slot's blocks."
  (setv out {} sec None key None)
  (for [line (.splitlines text)]
    (cond (.startswith line "## ") (setv sec (cut line 3 None) key None)
          (.startswith line "### ") (setv key (cut line 4 None) (get out #(sec key)) [])
          (is-not key None) (.append (get out #(sec key)) line)))
  (dfor [k lines] (.items out)
        k (lfor b (.split (.strip (.join "\n" lines)) "\n\n") :if (.strip b) (.strip b))))

(defn fill [block values]
  "BLOCK with each {name} that VALUES holds put in; any other brace text stays as written."
  (.sub SLOT-RE (fn [m] (if (in (.group m 1) values) (str (get values (.group m 1))) (.group m 0))) block))

(defn slots [ctx section key [values None]]
  "The blocks of slot SECTION/KEY of the work-order template, {suite}, {task-id} and VALUES put in; KeyError when
  the template has no such slot."
  (setv t (if (in "template" ctx) (get ctx "template") (parse-template (read-template))) k #(section key)
        vs {"suite" (get ctx "suite") "task-id" (get ctx "id") #** (or values {})})
  (when (not-in k t) (raise (KeyError f"work-order template has no slot {section}/{key}")))
  (lfor b (get t k) (fill b vs)))

(defn slot [ctx section key [values None]]
  "Slot SECTION/KEY as one line."
  (.join " " (slots ctx section key values)))

;; ---------------------------------------------------------------- small helpers

(defn text-of [node] (if (is node None) None (str node)))

(defn sub-field [form sub name]
  "Field NAME of FORM's (SUB ...) value, or None."
  (setv i (field form sub))
  (when (and (isinstance i SList) i)
    (for [j (range 1 (- (len i) 1))]
      (when (and (isinstance (get i j) Kw) (= (str (get i j)) name))
        (return (get i (+ j 1)))))))

(defn interface-field [form name]
  "Field NAME of FORM's (interface ...) value, or None."
  (sub-field form "interface" name))

(defn writes-design? [form]
  "True when FORM's (task ...) carries :writes-design true."
  (= (text-of (sub-field form "task" "writes-design")) "true"))

(defn suite-arg [model]
  "The --suite argument for commands run from the project folder: the suite root's folder name."
  (os.path.basename (os.path.abspath (or model.root "."))))

(defn project-dir [model]
  "The project folder: the folder that holds the suite root (artifact paths are relative to it, cv-build-paths)."
  (os.path.normpath (os.path.join (or model.root ".") "..")))

(defn stub-dir [ctx]
  "Project-relative folder of the stubs: the suite folder joined to stubs.output-path read against RECORDS."
  (+ (get ctx "suite") "/" (records-path (or (. (get ctx "model") root) ".") (get-setting (get ctx "manifest") "stubs.output-path"))))

(defn signature-text [form]
  (setv s (interface-field form "signature"))
  (cond (is s None) "(no signature)"
        (isinstance s Str) (str s)
        True (write-canonical s)))

(defn bullets [items] (lfor x items f"- {x}"))

(defn contract-form [model id]
  (setv f (get model.index id))
  (when (!= f.head "contract") (raise (KeyError f"not a contract: {id}")))
  f)

(defn conventions-for [model cid]
  (lfor c (of-head model "convention") :if (in cid (ids (field c "applies-to"))) c))

(defn conventions-in-scope [model scope]
  "Conventions whose :applies-to names any id in SCOPE, in suite order (v2: the task's own ids or '*', here the project)."
  (lfor c (of-head model "convention") :if (& (set scope) (set (ids (field c "applies-to")))) c))

(defn parents-map [model]
  "contract id -> containing contract id."
  (dfor c (of-head model "contract") k (children model c.id) k.id c.id))

(defn ancestors [model cid]
  (setv pm (parents-map model) out [] cur (.get pm cid))
  (while (and cur (not-in cur out))
    (.append out cur)
    (setv cur (.get pm cur)))
  out)

(defn wash-on? [manifest task]
  (or task.wash (bool (get (task-settings manifest task.id) "wash"))))

(defn drone-on? [manifest task]
  (or task.drone (in task.tier (get-setting manifest "drone.eligible-tiers"))))

;; ---------------------------------------------------------------- sections (each returns body lines)

(defn sec-contract-hash [ctx]
  (setv hr (hash-v2 (hash-input-from-form (get ctx "model") (get ctx "form")))
        lk (get ctx "lookup")
        out [f"Full: {hr.full}" f"Short: {hr.short}"])
  (cond (is lk None) (.append out (slot ctx "Contract Hash" "no-archive"))
        (= lk.verdict "hit")
        (.extend out [f"Archive verdict: hit ({lk.short-hash})." (slot ctx "Contract Hash" "hit")])
        True (.append out f"Archive verdict: {lk.verdict}."))
  out)

(defn task-paths [model plan tid]
  "Paths task TID creates: its artifacts, its test path and the test data its own contracts name, each once."
  (setv t (get plan.tasks tid)
        text (.join "\n" (gfor f (own-contracts model plan tid) (write-canonical f.node))))
  (list (dict.fromkeys (+ (lfor a t.artifacts (str a)) (if t.test-path [(str t.test-path)] [])
                          (.findall DATA-RE text)))))

(defn ownership [model plan tid]
  "#(owns shared): TID's paths that no task before it in plan order names, and the paths an earlier task names."
  (setv seen (set))
  (for [i (plan-order plan)]
    (when (= i tid) (break))
    (.update seen (task-paths model plan i)))
  (setv mine (task-paths model plan tid))
  #((lfor p mine :if (not-in p seen) p) (lfor p mine :if (in p seen) p)))

(defn sec-task [ctx]
  (setv t (get ctx "task") desc (interface-field (get ctx "form") "description")
        [owns shared] (get ctx "ownership"))
  [f"- ID: `{t.id}`" f"- Kind: {t.kind}"
   f"- Description: {(if desc (str desc) (slot ctx "Task" "no-description"))}"
   f"- Artifacts: {(.join ", " t.artifacts)}"
   f"- Yours to create or modify: {(or (.join ", " owns) "none")}"
   #* (if shared [(+ "- " (slot ctx "Task" "shared" {"paths" (.join ", " shared)}))] [])
   #* (if t.chunk [f"- Chunk: `{t.chunk}`"] [])
   #* (if t.readiness [f"- Readiness: {t.readiness}"] [])])

(defn sec-acceptance [ctx]
  (setv t (get ctx "task") a "Acceptance Criteria"
        fx (lfor f (get ctx "own") :if (field f "fixtures") f.id))
  [(slot ctx a "run-from")
   (if fx (slot ctx a "fixtures" {"fixture-ids" (.join ", " fx)}) (slot ctx a "no-fixtures"))
   (slot ctx a "tests" {"test-path" t.test-path})
   (slot ctx a (if (get ctx "writes-design") "writes-design" "reads-design"))
   (slot ctx a "contracts-only")
   (slot ctx a "paths-only")])

(defn sec-mode [ctx]
  (setv mode (get ctx "mode"))
  [(if (in #("Mode" mode) (get ctx "template")) (slot ctx "Mode" mode) (slot ctx "Mode" "other" {"mode" mode}))])

(defn own-contracts [model plan cid]
  "CID's contract plus the contracts it contains that are not build units of their own, in tree order."
  (setv out [(contract-form model cid)])
  (for [k (children model cid) :if (not-in k.id plan.tasks)]
    (.extend out (own-contracts model plan k.id)))
  out)

(defn sec-contract [ctx]
  [(slot ctx "Contract" "intro")
   "" "```lisp" #* (lfor f (get ctx "own") (.rstrip (write-pretty [f.node]))) "```"])

(defn function-lines [ctx cid]
  "One line per contract CID's build task holds besides CID itself: its signature and, when it has one, its entry."
  (setv model (get ctx "model") plan (get ctx "plan"))
  (if (in cid plan.tasks)
      (lfor f (cut (own-contracts model plan cid) 1 None)
            :setv e (interface-field f "entry")
            f"  - `{f.id}`: {(signature-text f)}{(if e f"; entry {e}" "")}")
      []))

(defn dep-lines [ctx dep-id]
  (setv model (get ctx "model") f (get model.index dep-id) t (.get (. (get ctx "plan") tasks) dep-id)
        mode (get ctx "chunk-gate") m (get ctx "manifest")
        out [f"- `{dep-id}`: provider task `{dep-id}`, status {(text-of (field f "maturity"))}"
             f"  - artifacts: {(if t (.join ", " t.artifacts) "none")}"
             f"  - signature: {(signature-text f)}"
             #* (function-lines ctx dep-id)])
  (when (= mode "stub")
    (.append out f"  - stub: {(stub-dir ctx)}/{dep-id}.py"))
  (when (= mode "verified")
    (setv a (get ctx "archive"))
    (.append out f"  - evidence: {(if a (. (archive-lookup a model dep-id) verdict) "not checked")}"))
  out)

(defn dep-ids [ctx]
  (setv t (get ctx "task") out [])
  (for [d (+ t.deps t.requires) :if (and (not-in d out) (in d (. (get ctx "model") index)))]
    (.append out d))
  out)

(defn sec-deps [ctx]
  (setv ds (dep-ids ctx))
  (if ds (lfor d ds l (dep-lines ctx d) l) [(slot ctx "Dependency Contracts" "none")]))

(defn words [text] (set (.findall WORD-RE text)))

(defn function-name [form]
  "The leading name of a function contract's signature string, or None."
  (setv s (interface-field form "signature"))
  (when (and (isinstance s Str) (= (text-of (field form "level")) "function"))
    (setv m (re.match r"\s*([A-Za-z][A-Za-z0-9_-]*)\s*\(" (str s)))
    (when m (.group m 1))))

(defn module-short [model pm cid]
  "The containing module contract's id without its kind prefix (c-fsutil -> fsutil), or None."
  (setv p (.get pm cid))
  (when p (get (.split p "-" 1) -1)))

(defn tier-index [plan pm cid]
  "Index in plan.tiers of the tier enclosing CID, or None."
  (setv cur cid seen [])
  (while (and cur (not-in cur seen))
    (when (in cur plan.tiers) (return (.index plan.tiers cur)))
    (.append seen cur)
    (setv cur (.get pm cur)))
  None)

(defn named-ids [model pm text [by-function True]]
  "Contract ids TEXT names: bare or backquoted ids, plus function names called or given with their module."
  (setv ws (words text) out (set))
  (for [f (of-head model "contract") :if f.id]
    (setv fname (when by-function (function-name f)))
    (when (or (in f.id ws)
              (and fname (or (in f"{fname}(" text)
                             (and (in fname ws) (in (module-short model pm f.id) ws)))))
      (.add out f.id)))
  out)

(defn referenced-ids [ctx]
  "The transitive closure of ids named by the task's contract text and emitted dependency signatures, at any tier; own contracts and deps excluded."
  (setv model (get ctx "model") plan (get ctx "plan") pm (get ctx "parents")
        skip (| (sfor f (get ctx "own") f.id) (set (dep-ids ctx)))
        seed (.join "\n" [(get ctx "own-text")
                          #* (gfor d (dep-ids ctx)
                                   l (+ [(signature-text (get model.index d))] (function-lines ctx d)) l)])
        found (sfor i (named-ids model pm seed) :if (not-in i skip) i)
        todo (list found))
  (while todo
    (for [i (named-ids model pm (write-canonical (. (get model.index (.pop todo)) node)) False)
          :if (and (not-in i skip) (not-in i found))]
      (.add found i)
      (.append todo i)))
  (sorted found))

(defn owner-task [plan pm cid]
  "The nearest plan task at or above CID, or None."
  (setv cur cid seen [])
  (while (and cur (not-in cur seen))
    (when (in cur plan.tasks) (return (get plan.tasks cur)))
    (.append seen cur)
    (setv cur (.get pm cur)))
  None)

(defn ref-lines [ctx cid]
  (setv f (get (. (get ctx "model") index) cid) owner (owner-task (get ctx "plan") (get ctx "parents") cid)
        invs (or (interface-field f "invariants") []))
  [f"### {cid}" ""
   f"- Owner: {(if owner f"`{owner.id}`, artifacts {(.join ", " owner.artifacts)}" "no build task")}"
   f"- Signature: {(signature-text f)}"
   #* (lfor x (if (isinstance invs SList) invs [invs]) f"- Invariant: {(str x)}")
   #* (function-lines ctx cid)
   ""])

(defn data-entries [model files]
  "path -> description lines of the shared fixture data described in the header comments of FILES."
  (setv out {})
  (for [rel files]
    (setv full (os.path.join model.root rel) cur None)
    (when (not (os.path.isfile full)) (continue))
    (with [fh (open full :encoding "utf-8")]
      (for [line fh]
        (when (not (.startswith line ";;")) (break))
        (setv m (.match DATA-ENTRY-RE line))
        (cond m (setv cur (.group m 1) (get out cur) [(.strip (cut line 2 None))])
              (and cur (.startswith line ";;     ")) (.append (get out cur) (.strip (cut line 2 None)))
              True (setv cur None)))))
  out)

(defn shared-data-lines [ctx]
  "Quoted descriptions of shared fixture data whose path or last part the task's fixtures name."
  (setv model (get ctx "model") text (get ctx "own-text") ws (words text)
        entries (data-entries model (list (dict.fromkeys (gfor f (get ctx "own") f.file)))))
  (lfor [path lines] (.items entries)
        :if (or (in path text) (in (get (.split (.rstrip path "/") "/") -1) ws))
        l ["### Shared fixture data" "" #* (lfor x lines f"> {x}") ""] l))

(defn sec-referenced [ctx]
  (+ (lfor i (get ctx "referenced") l (ref-lines ctx i) l) (shared-data-lines ctx)))

(defn sec-fixtures [ctx]
  (setv groups (lfor f (get ctx "own") :setv fx (or (field f "fixtures") []) :if fx #(f.id fx)))
  (if groups
      [(slot ctx "Fixtures" "intro")
       #* (lfor [cid fx] groups l ["" f"Contract `{cid}`:" "```lisp" #* (lfor x fx (write-canonical x)) "```"] l)]
      [(slot ctx "Fixtures" "none")]))

(defn sec-conventions [ctx]
  (setv model (get ctx "model")
        cs (conventions-in-scope model (+ (lfor f (get ctx "own") f.id) (ancestors model (get ctx "id")))))
  [#* (if cs
          (lfor c cs f"- `{c.id}` ({(text-of (field c "kind"))}): {(text-of (field c "rule"))}")
          [(slot ctx "Semantic Conventions" "none")])
   #* (slots ctx "Semantic Conventions" "disagree")])

(defn sec-how-nots [ctx]
  (setv model (get ctx "model") cid (get ctx "id")
        targets (set (+ [cid] (ids (field (get ctx "form") "for")) (ancestors model cid)))
        hs (lfor h (of-head model "how-not") :if (& (set (ids (field h "of"))) targets) h))
  (if hs
      (lfor h hs f"- `{h.id}`: {(text-of (field h "reason"))}")
      [(slot ctx "How-Nots" "none")]))

(defn sec-composability [ctx] (bullets (slots ctx "Composability Requirements" "lines")))

(defn sec-testing [ctx]
  (setv t (get ctx "task"))
  [f"Test path: {t.test-path}"
   #* (bullets (slots ctx "Testing Requirements" "lines" {"artifacts" (.join ", " t.artifacts)}))])

(defn sec-write-safety [ctx]
  [#* (if (get ctx "existing")
          [(slot ctx "Write Safety" "existing") #* (bullets (get ctx "existing"))]
          [])
   #* (if (get ctx "writes-design") [(slot ctx "Write Safety" "writes-design")] [])
   #* (bullets (slots ctx "Write Safety" "rules"))])

(defn wash-slot [manifest]
  "The manifest's wash slot as words, for example 'preset v2-wash'."
  (setv slot (get-setting manifest "wash.slot"))
  (if (isinstance slot #(list tuple)) (.join " " (gfor x slot (str x))) (str slot)))

(defn block-quote [text]
  "TEXT as a markdown block quote, one quoted line per line."
  (lfor line (.splitlines (.strip text)) (if (.strip line) f"> {line}" ">")))

(defn slot-prompt [ctx slot-spec]
  "The text the worker runs for SLOT-SPEC, embedded so a worker with no skill and no CLI can wash."
  (setv kind (str (get slot-spec 0)) target (if (> (len slot-spec) 1) (str (get slot-spec 1)) None))
  (cond (and (= kind "preset") (= target "v2-wash"))
        [(slot ctx "Wash" "preset") ""
         #* (block-quote (preset-text (load-preset "v2-wash"))) ""]
        (= kind "prompt")
        (do (setv path (resolve-in-root (. (get ctx "model") root) target))
            (if (os.path.isfile path)
                [(slot ctx "Wash" "prompt") ""
                 #* (block-quote (with [f (open path :encoding "utf-8")] (.read f))) ""]
                [(slot ctx "Wash" "prompt-missing" {"path" target})]))
        (= kind "skill") [(slot ctx "Wash" "skill" {"name" target})]
        True [(slot ctx "Wash" "program" {"entry" target})]))

(defn sec-wash [ctx]
  (setv slot-spec (get-setting (get ctx "manifest") "wash.slot")
        slot-spec (if (isinstance slot-spec #(list tuple)) (list slot-spec) [slot-spec]))
  [#* (slots ctx "Wash" "intro")
   (slot ctx "Wash" "slot" {"slot" (wash-slot (get ctx "manifest"))})
   #* (slot-prompt ctx slot-spec)
   (slot ctx "Wash" "groups-intro")
   #* (bullets (slots ctx "Wash" "groups"))
   (slot ctx "Wash" "own-patch")])

(defn sec-drone [ctx]
  (setv s (task-settings (get ctx "manifest") (get ctx "id")))
  [f"Provider: {(or (get s "drone-provider") (slot ctx "Drone Execution" "default-provider"))}"
   f"Max rounds: {(or (get s "drone-max-rounds") (slot ctx "Drone Execution" "default-rounds"))}"
   f"Timeout: {(get-setting (get ctx "manifest") "fixture-runner.timeout-seconds")} seconds per fixture run"])

(defn cross-chunk-stubs [ctx chunk]
  "Dependencies outside CHUNK, each with the stub this task builds against; empty unless the chunk gate is stub."
  (setv plan (get ctx "plan") out (stub-dir ctx))
  (if (= (get ctx "chunk-gate") "stub")
      (lfor d (dep-ids ctx) :if (and (in d plan.tasks) (!= (. (get plan.tasks d) chunk) chunk.id))
            f"`{d}` at {out}/{d}.py")
      []))

(defn sec-chunk [ctx]
  (setv c (get (. (get ctx "plan") chunks) (. (get ctx "task") chunk)))
  [f"- Chunk: `{c.id}`"
   f"- Members: {(.join ", " (gfor m c.members f"`{m}`"))}"
   f"- Boundary contracts: {(or (.join ", " (gfor b c.boundary-contracts f"`{b}`")) "none")}"
   f"- Cross-chunk stubs consumed: {(or (.join ", " (cross-chunk-stubs ctx c)) "none")}"
   f"- Verification task: {(if c.verification-task f"`{c.verification-task}`" "none")}"])

(defn sec-warm [ctx]
  (setv lk (get ctx "lookup"))
  [(slot ctx "Warm Start" "verdict" {"verdict" lk.verdict "entry" (or lk.short-hash "(see matched)")})
   #* (if lk.matched [f"Matched entries: {(.join ", " lk.matched)}"] [])
   (slot ctx "Warm Start" "patch")])

(defn sec-source [ctx]
  "Docs tasks describe the whole tool: the suite's files and the sibling documents other docs tasks write."
  (setv model (get ctx "model") plan (get ctx "plan") s (get ctx "suite")
        sibs (lfor [i t] (.items plan.tasks) :if (and (= t.kind "docs") (!= i (get ctx "id"))) a t.artifacts (str a)))
  [(slot ctx "Source Material" "intro")
   #* (bullets (lfor f model.files f"{s}/{f}"))
   #* (if sibs [(slot ctx "Source Material" "siblings" {"paths" (.join ", " sibs)})] [])])

(defn file-row [root rel]
  (setv full (os.path.join root rel))
  (with [f (open full "rb")] (setv data (.read f)))
  (setv sha (.hexdigest (hashlib.sha256 data))
        n (max 1 (len (.splitlines data)))
        mtime (.strftime (datetime.fromtimestamp (os.path.getmtime full) timezone.utc) "%Y-%m-%dT%H:%M:%SZ"))
  f"| {rel} | 1-{n} | start | {sha} | {(cut sha 0 16)} | {mtime} |")

(defn sec-files [ctx]
  (setv rows (lfor p (get ctx "file-paths") (file-row (get ctx "project") p)))
  (cond rows ["| path | lines | anchor | sha256 | short | modified (UTC) |" "|---|---|---|---|---|---|" #* rows]
        (get ctx "read-files") [(slot ctx "Files" "none")]
        True [(slot ctx "Files" "tree-alone")]))

(defn carried-text [ctx]
  "The contract text the order carries: the task's own, its dependency contracts' and its referenced contracts'."
  (setv model (get ctx "model"))
  (.join "\n" [(get ctx "own-text")
               #* (gfor i (+ (list (dep-ids ctx)) (list (get ctx "referenced"))) :if (in i model.index)
                        (write-canonical (. (get model.index i) node)))]))

(defn named-spec-ids [ctx]
  "Non-contract spec node ids the carried contract text names, sorted, so each is cited."
  (setv model (get ctx "model"))
  (sorted (gfor i (words (carried-text ctx)) :if (in i model.index)
                :if (!= (. (get model.index i) head) "contract") i)))

(setv CHAIN-HEADS ["what" "how" "why"])

(defn why-chain [model i]
  "I and the whats and whys its :for links reach (how -> what -> why), each once; other nodes have no chain."
  (setv out [] todo [i])
  (while todo
    (setv cur (.pop todo 0))
    (when (and (not-in cur out) (in cur model.index))
      (.append out cur)
      (when (in (. (get model.index cur) head) CHAIN-HEADS)
        (setv todo (+ todo (list (ids (field (get model.index cur) "for"))))))))
  out)

(defn quoted [text]
  "TEXT for a citation line: backquotes become plain quotes so quoted prose never reads as an id reference."
  (.replace (str text) "`" "'"))

(defn cite-forms [node]
  "Every (cite ...) form anywhere inside NODE."
  (if (isinstance node SList)
      (+ (if (and node (isinstance (get node 0) Sym) (= (get node 0) "cite")) [node] [])
         (lfor x node c (cite-forms x) c))
      []))

(defn plist-get [form key]
  (for [k (range 1 (- (len form) 1))]
    (when (and (isinstance (get form k) Kw) (= (str (get form k)) key)) (return (get form (+ k 1)))))
  None)

(defn quote-line [root path quote]
  "1-based line of QUOTE's first line in ROOT/PATH, or None."
  (try (with [f (open (os.path.join root path) :encoding "utf-8")] (setv lines (.splitlines (.read f))))
       (except [OSError] (return None)))
  (setv first (get (+ (.splitlines (str quote)) [""]) 0))
  (for [[n l] (enumerate lines 1)] (when (and first (in first l)) (return n)))
  None)

(defn cite-line [root c]
  (setv url (plist-get c "url") file (plist-get c "file") q (plist-get c "quote")
        where (cond url (str url)
                    file (do (setv n (quote-line root (str file) q)) (if n f"{file}:{n}" (str file)))
                    True "?"))
  (+ "  cite: " where " quote: \"" (quoted q) "\""))

(setv PROSE-FIELDS ["text" "chose" "why" "rule" "doc"])

(defn node-lines [model root i]
  "Detail lines of cited node I: each prose field it has (:text, a decision's :chose and :why, a convention's :rule,
  a template's :doc), why chain, type 0 source and quote, cites, so the why reaches the worker."
  (setv f (get model.index i) chain (why-chain model i) out [f"- {i}"])
  (for [k PROSE-FIELDS]
    (setv v (field f k))
    (when (isinstance v #(Str Sym)) (.append out (+ f"  {k}: " (quoted v)))))
  (when (> (len chain) 1) (.append out (+ "  why chain: " (.join " -> " chain))))
  (when (= (text-of (field f "by")) "type0")
    (.append out (+ "  type 0 source: " (str (field f "source"))))
    (.append out (+ "  type 0 quote: \"" (quoted (field f "quote")) "\"")))
  (+ out (lfor c (cite-forms f.node) (cite-line root c))))

(defn cited-words [model i]
  "Non-contract node ids named in I's text, with their chains, so every id a citation names is cited too."
  (setv text (field (get model.index i) "text"))
  (if (isinstance text Str)
      (lfor w (sorted (words (str text))) :if (and (in w model.index) (!= (. (get model.index w) head) "contract"))
            c (why-chain model w) c)
      []))

(defn exercising-ids [model whats]
  "Walkthrough steps that validate and scenarios that exercise any of WHATS, in suite order."
  (setv ws (set whats))
  (+ (lfor f (sorted (of-head model "walk") :key (fn [f] (int (or (field f "step") 0))))
           :if (& ws (set (ids (field f "validates")))) f.id)
     (lfor f (of-head model "scenario") :if (& ws (set (ids (field f "exercises")))) f.id)))

(defn sec-citations [ctx]
  (setv model (get ctx "model") root (or model.root ".") fors (ids (field (get ctx "form") "for")) out [])
  (for [i fors w (why-chain model i) :if (not-in w out)] (.append out w))
  (for [i (named-spec-ids ctx) w (why-chain model i) :if (not-in w out)] (.append out w))
  (setv whats (lfor i out :if (= (. (get model.index i) head) "what") i))
  (for [i (exercising-ids model whats) :if (not-in i out)] (.append out i))
  (for [i (list out) w (cited-words model i) :if (not-in w out)] (.append out w))
  (if out (lfor i out l (node-lines model root i) l) [(slot ctx "Spec Citations" "none")]))

(defn sec-protocol [ctx]
  (setv c "Completion Protocol")
  [(slot ctx c "intro") (slot ctx c "done") (slot ctx c "stuck")
   #* (if (= (get ctx "mode") "enforced") [(slot ctx c "enforced")] [])
   #* (if (wash-on? (get ctx "manifest") (get ctx "task")) [(slot ctx c "wash")] [])
   #* (if (get ctx "drone") [(slot ctx c "drone")] [])
   (slot ctx c "report-file")])

(setv SECTIONS
  [["Contract Hash" sec-contract-hash] ["Task" sec-task] ["Acceptance Criteria" sec-acceptance] ["Mode" sec-mode]
   ["Contract" sec-contract]
   ["Dependency Contracts" sec-deps] ["Referenced Contracts" sec-referenced] ["Fixtures" sec-fixtures] ["Semantic Conventions" sec-conventions]
   ["How-Nots" sec-how-nots] ["Composability Requirements" sec-composability]
   ["Testing Requirements" sec-testing] ["Write Safety" sec-write-safety] ["Wash" sec-wash]
   ["Drone Execution" sec-drone] ["Chunk Context" sec-chunk] ["Warm Start" sec-warm]
   ["Source Material" sec-source] ["Files" sec-files] ["Spec Citations" sec-citations] ["Completion Protocol" sec-protocol]])

;; ---------------------------------------------------------------- generation

(defn existing [root paths]
  (lfor p paths :if (os.path.isfile (os.path.join root p)) p))

(defn warm? [lookup]
  (and lookup (or (in lookup.verdict WARM-VERDICTS) (.startswith lookup.verdict "partial_warm_start:"))))

(defn build-context [model plan task-id manifest archive now [read-files True] [template None]]
  (setv task (get plan.tasks task-id) form (contract-form model task-id) m (or manifest (defaults))
        root model.root project (project-dir model)
        lookup (when archive (archive-lookup archive model task-id
                                             (lfor c (conventions-for model task-id) c.id)))
        dep-arts (lfor d (+ task.deps task.requires) :if (in d plan.tasks) a (. (get plan.tasks d) artifacts) a))
  (setv own (own-contracts model plan task-id))
  (setv ctx
  {"model" model "plan" plan "id" task-id "task" task "form" form "own" own "manifest" m "archive" archive
   "parents" (parents-map model) "own-text" (.join "\n" (gfor f own (write-canonical f.node)))
   "root" root "lookup" lookup "now" now "chunk-gate" (get-setting m "enforcement.chunk-gate")
   "read-files" read-files "template" (parse-template (or template (read-template)))
   "existing" (if read-files (existing project task.artifacts) [])
   "file-paths" (if read-files (existing project (list (dict.fromkeys (+ (list task.artifacts) dep-arts)))) [])
   "project" project
   "drone" (drone-on? m task) "suite" (suite-arg model) "writes-design" (writes-design? form)
   "mode" (get (task-settings m task-id) "mode") "ownership" (ownership model plan task-id)})
  (setv (get ctx "referenced") (referenced-ids ctx))
  ctx)

(defn included? [ctx name]
  (cond (= name "Write Safety") (or (bool (get ctx "existing")) (get ctx "writes-design") (not (get ctx "read-files")))
        (= name "Source Material") (= (. (get ctx "task") kind) "docs")
        (= name "Wash") (wash-on? (get ctx "manifest") (get ctx "task"))
        (= name "Drone Execution") (get ctx "drone")
        (= name "Chunk Context") (is-not (. (get ctx "task") chunk) None)
        (= name "Warm Start") (warm? (get ctx "lookup"))
        (= name "Referenced Contracts") (bool (sec-referenced ctx))
        True True))

(defn render [task-id now sections]
  (setv out [f"{H1-PREFIX}{task-id}" "" f"Generated: {now}" ""])
  (for [[name body] sections]
    (.extend out [f"## {name}" #* body ""]))
  (+ (.join "\n" out) "\n"))

(defn generate-work-order [model plan task-id manifest [archive None] [now None] [read-files True] [template None]]
  "Markdown work order for TASK-ID. READ-FILES false generates from the tree alone (expansion output): no file is read,
  so Files lists none and Write Safety is always carried, since the same order serves a first build and a rebuild.
  TEMPLATE is the rendered work-order template (the root's own t-work-order); default the shipped one."
  (setv now (cond (is now None) (utc-now) (callable now) (now) True (str now))
        ctx (build-context model plan task-id manifest archive now read-files template))
  (render task-id now (lfor [name f] SECTIONS :if (included? ctx name) #(name (f ctx)))))

;; ---------------------------------------------------------------- the generator (every order of a plan, as expansion output)

(defn tier-of [task]
  "The folder of TASK's order: its tier, else 'unplaced'."
  (if (is task.tier None) "unplaced" (str task.tier)))

(defn plan-order [plan]
  "Task ids grouped by tier in plan.tiers order, each tier's tasks in plan order; untiered tasks last."
  (setv tiers (lfor t plan.tiers (str t)))
  (+ (lfor t tiers i plan.tasks :if (= (tier-of (get plan.tasks i)) t) i)
     (lfor i plan.tasks :if (not-in (tier-of (get plan.tasks i)) tiers) i)))

(defn short-sha [text]
  (cut (.hexdigest (hashlib.sha256 (.encode text "utf-8"))) 0 16))

(defn index-text [plan ids texts digest]
  "index.md: the generated-by header, then one table row per order in plan order with its short sha256."
  (setv out [f"<!-- generated by taskdagger from suite {digest}; do not edit -->" "" "# Work order index" ""
             "Orders run tier by tier in the plan's order. Sha256 is the order file's short hash (dc-short-hash)." ""
             "| Tier | Unit | Kind | Sha256 | Owns |" "|---|---|---|---|---|"])
  (for [i ids]
    (setv t (get plan.tasks i) rel f"{(tier-of t)}/{i}.md")
    (.append out f"| {(tier-of t)} | [{i}]({rel}) | {t.kind} | `{(short-sha (get texts rel))}` | {(.join ", " (gfor a t.artifacts (str a)))} |"))
  (+ (.join "\n" out) "\n"))

(defn work-orders [model plan manifest [template None]]
  "{TIER/TASK-ID.md: order, index.md: index} for every task of PLAN, stamped with the suite digest (never the clock), so
  the same tree gives the same bytes; TypeError when MODEL is not a Model."
  (when (not (isinstance model Model))
    (raise (TypeError f"work-orders needs a Model, got {(. (type model) __name__)}")))
  (setv digest (suite-digest model) ids (plan-order plan) template (or template (read-template))
        texts (dfor i ids f"{(tier-of (get plan.tasks i))}/{i}.md"
                    (generate-work-order model plan i manifest :now f"suite {digest}" :read-files False :template template)))
  (setv (get texts "index.md") (index-text plan ids texts digest))
  texts)

;; ---------------------------------------------------------------- parsing and splitting

(defn split-sections [text]
  "#(preamble-lines [(heading, lines)]); ValueError without the work-order H1."
  (setv lines (.splitlines text))
  (when (not (and lines (.startswith (get lines 0) H1-PREFIX)))
    (raise (ValueError "not a work order: first line must be '# Work Order: TASK-ID'")))
  (setv pre [] secs [])
  (for [l lines]
    (if (.startswith l "## ")
        (.append secs #((.strip (cut l 3 None)) []))
        (.append (if secs (get (get secs -1) 1) pre) l)))
  #(pre secs))

(defn join-sections [pre secs]
  (+ (.join "\n" (+ pre (lfor [h body] secs l [f"## {h}" #* body] l))) "\n"))

(defn split-adversarial [text]
  "#(implementation brief, test-authoring brief)."
  (when (not (isinstance text str))
    (raise (TypeError f"text must be a str, got {(. (type text) __name__)}")))
  (setv [pre secs] (split-sections text))
  #((join-sections pre (lfor s secs :if (not-in (get s 0) IMPLEMENTATION-DROP) s))
    (join-sections pre (lfor s secs :if (in (get s 0) TESTS-KEEP) s))))

;; ---------------------------------------------------------------- self-containment lint

(defn err [code message subject] (Diagnostic code "error" message :subject subject))

(defn check-required [names]
  (lfor r REQUIRED :if (not-in r names) (err "O003" f"required section {r} is missing" r)))

(defn check-order [names]
  (setv last -1)
  (for [n names :if (in n ORDER)]
    (setv i (.index ORDER n))
    (when (< i last) (return [(err "O004" f"section {n} is out of order" n)]))
    (setv last i))
  [])

(defn check-test-path [secs]
  (lfor [h body] secs
        :if (and (= h "Testing Requirements") (not (any (gfor l body (.startswith l "Test path: ")))))
        (err "O005" "Testing Requirements has no 'Test path: ' line" h)))

(defn path-tokens [line]
  "Skill and src/ path tokens in LINE, trailing punctuation dropped."
  (lfor tok (+ (.findall SKILL-RE line) (.findall SRC-RE line)) (.rstrip tok ".,;:")))

(defn shared-data-quotes [body]
  "The quoted lines of every Shared fixture data block in a Referenced Contracts BODY."
  (setv out [] on False)
  (for [l body]
    (cond (.startswith l "### ") (setv on (= l "### Shared fixture data"))
          (and on (.startswith l "> ")) (.append out l)))
  out)

(defn carried-lines [secs]
  "Lines through which the order carries a path: own and dependency artifacts, owners, write safety, files, test data."
  (lfor [h body] secs
        l (cond (in h CARRY-WHOLE) body
                (= h "Task") (lfor x body :if (or (.startswith x "- Artifacts:") (.startswith x "- Yours to create or modify:")
                                                (.startswith x "- Shared, read only")) x)
                (= h "Dependency Contracts") (lfor x body :if (.startswith x "  - artifacts:") x)
                (= h "Referenced Contracts")
                (+ (lfor x body :if (.startswith x "- Owner:") x) (shared-data-quotes body))
                True [])
        l))

(defn carried-paths [secs own-outputs]
  "Every path the order itself carries, plus the task's OWN-OUTPUTS."
  (| (set own-outputs) (sfor l (carried-lines secs) t (path-tokens l) t)))

(defn check-skill-paths [text carried]
  "O001 per skill path token in TEXT that the order does not carry."
  (lfor tok (list (dict.fromkeys (.findall SKILL-RE text)))
        :setv t (.rstrip tok ".,;:")
        :if (not-in t carried)
        (err "O001" f"skill reference path {t} in a work order" t)))

(defn citation-ids [secs]
  (lfor [h body] secs :if (= h "Spec Citations") l body
        :if (.startswith l "- ") :setv tok (.strip (get (.split (cut l 2 None)) 0) "`") tok))

(defn defined-ids [text]
  "Ids the order defines: a form head in a code block, a dependency line, a referenced heading or a citation."
  (| (set (gfor r DEF-RES i (.findall r text) i))
     (sfor [h body] (get (split-sections text) 1) :if (= h "Chunk Context") l body i (.findall ID-RE l) i)))

(setv QUOTED-FIELD-RE (re.compile r"^  (?:chose|why|rule|doc): .*$" re.M)
      QUOTED-PATH-RE (re.compile r"^(?:  (?:chose|why|rule|doc):|- Invariant:) .*$" re.M))

(defn check-ids [text secs known-ids carried [contract-ids None]]
  "O002: unresolved citations and unnamed definition sections. Quoted tree prose is context, not a reference;
  only CONTRACT-IDS (default KNOWN-IDS) need definition sections (dc-fix6-b, dc-fix6-D)."
  (when (not known-ids) (return []))
  (setv defined (defined-ids text) named (.sub QUOTED-FIELD-RE "" text)
        contract-ids (if (is contract-ids None) known-ids (frozenset contract-ids)))
  (+ (lfor i (list (dict.fromkeys (+ (.findall ID-RE text) (citation-ids secs))))
           :if (not-in i known-ids)
           (err "O002" f"id {i} does not resolve" i))
     (lfor i (sorted (& (words named) contract-ids)) :if (not-in i defined)
           (err "O002" f"id {i} is named but has no definition section" i))
     (lfor p (list (dict.fromkeys (.findall SRC-RE named))) :if (not-in p carried)
           (err "O002" f"path {p} is named but no section defines it" p))))

(defn self-contained-check [text [known-ids (frozenset)] [own-outputs (frozenset)] [contract-ids None]]
  "O001-O005 diagnostics for a work-order TEXT; CONTRACT-IDS (default KNOWN-IDS) are the ids that need a definition section."
  (when (not (isinstance text str))
    (raise (TypeError f"text must be a str, got {(. (type text) __name__)}")))
  (setv secs (get (split-sections text) 1) names (lfor s secs (get s 0))
        carried (carried-paths secs own-outputs))
  (+ (check-skill-paths (.sub QUOTED-PATH-RE "" text) carried) (check-ids text secs (frozenset known-ids) carried contract-ids) (check-required names)
     (check-order names) (check-test-path secs)))

;; ---------------------------------------------------------------- gate questions S7 S8 S9

(defn warn [code message subject] (Diagnostic code "warning" message :subject subject))

(defn fixture-fields [fx]
  (dfor i (range 2 (- (len fx) 1) 2) :if (isinstance (get fx i) Kw) (str (get fx i)) (get fx (+ i 1))))

(defn nil-like? [node]
  (or (and (isinstance node Sym) (= node "nil")) (and (isinstance node SList) (not node))))

(defn gate-s7 [form]
  (setv fxs (lfor x (or (field form "fixtures") []) :if (and (isinstance x SList) (= (get x 0) "fixture"))
                  (fixture-fields x)))
  (if (and (or fxs (= (text-of (field form "level")) "function"))
           (not (any (gfor f fxs (in "expected-error" f))))
           (all (gfor f fxs (nil-like? (.get f "expected-output" (Sym "nil"))))))
      [(warn "O010" "no fixture can fail a stub that returns nil" form.id)]
      []))

(defn gate-s8 [form]
  (if (and (= (text-of (field form "level")) "function") (is (interface-field form "entry") None))
      [(warn "O011" "function contract without :entry: nothing can run it" form.id)]
      []))

(defn inverse-ids [model cid]
  (setv parts (.split cid "-") out [])
  (for [[a b] INVERSES [x y] [[a b] [b a]] [i p] (enumerate parts) :if (= p x)]
    (setv other (.join "-" (+ (cut parts 0 i) [y] (cut parts (+ i 1) None))))
    (when (and (in other model.index) (= (. (get model.index other) head) "contract"))
      (.append out other)))
  out)

(defn contains-all [model cid]
  (setv out (set) stack [cid])
  (while stack
    (for [k (children model (.pop stack)) :if (not-in k.id out)]
      (.add out k.id)
      (.append stack k.id)))
  out)

(defn integration? [form]
  (setv t (field form "task"))
  (and (isinstance t SList) (in (Sym "integration") (list t))))

(defn gate-s9 [model form]
  (setv covered (lfor c (of-head model "contract") :if (integration? c) (contains-all model c.id)))
  (lfor o (inverse-ids model form.id)
        :if (not (any (gfor s covered (and (in form.id s) (in o s)))))
        (warn "O012" f"inverse pair {form.id} / {o} has no integration contract containing both" form.id)))

(defn gate-questions [model contract-id]
  "O010 O011 O012 warnings for CONTRACT-ID."
  (setv form (contract-form model contract-id))
  (+ (gate-s7 form) (gate-s8 form) (gate-s9 model form)))

;; ---------------------------------------------------------------- writing

(defn write-work-order [root task-id text]
  "Write TEXT to ROOT/RECORDS/work-orders/TASK-ID.md (RECORDS the root's records dir, cv-records); root-relative path."
  (when (or (not task-id) (in "/" task-id) (in "\\" task-id) (.startswith task-id "."))
    (raise (ValueError f"task id {task-id !r} is not a plain file name")))
  (setv rel f"{(records-path root ".taskdagger/work-orders")}/{task-id}.md" full (resolve-in-root root rel))
  (os.makedirs (os.path.dirname full) :exist-ok True)
  (atomic-write full text)
  rel)
