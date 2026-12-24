"Seeds a new suite from an intent brief, so design starts from stated intent."

(import os
        taskdagger.reader [read-text ReadError]
        taskdagger.nodes [Sym Kw Str Int SList]
        taskdagger.writer [write-canonical]
        taskdagger.fsutil [atomic-write])

(setv REQUIRED ["thesis" "problem" "solution-shape" "success-criteria"]
      OPTIONAL-LISTS ["non-goals" "open-questions"]
      PHASES [["design" 1 "Design."] ["build" 2 "Build."] ["verify" 3 "Verify."]]
      SUITE-DIR "design"
      SCENARIO-KINDS ["common" "failure" "novel" "performance" "self-modification" "unanticipated"])

(defclass ScaffoldError [ValueError]
  "Z001 root not empty, Z002 brief incomplete, Z003 not exactly one intent-brief form."
  (defn __init__ [self code message]
    (.__init__ (super) f"{code}: {message}")
    (setv self.code code)))

;; ---------------------------------------------------------------- brief parsing

(defn plain [node]
  "Python value of a parsed node: lists to lists of str, atoms to str."
  (if (isinstance node SList) (lfor x node (str x)) (str node)))

(defn brief-from-node [node]
  "{id, fields...} of an (intent-brief ID :k v ...) node."
  (setv out {"id" (str (get node 1))} items (cut node 2 None))
  (for [i (range 0 (- (len items) 1) 2) :if (isinstance (get items i) Kw)]
    (setv (get out (str (get items i))) (plain (get items (+ i 1)))))
  out)

(defn parse-brief-text [text]
  (try (setv nodes (read-text text "<brief>"))
       (except [e ReadError] (raise (ScaffoldError "Z003" f"brief does not read: {e.message}"))))
  (when (not (and (= (len nodes) 1) (isinstance (get nodes 0) SList) (>= (len (get nodes 0)) 2)
                  (= (get (get nodes 0) 0) "intent-brief") (not (isinstance (get (get nodes 0) 1) Kw))))
    (raise (ScaffoldError "Z003" "text is not exactly one intent-brief form")))
  (brief-from-node (get nodes 0)))

(defn check-brief [brief]
  "BRIEF unchanged, or ScaffoldError Z002."
  (for [k REQUIRED :if (not-in k brief)]
    (raise (ScaffoldError "Z002" f"brief lacks required field {k}")))
  (when (not (and (isinstance (get brief "success-criteria") list) (get brief "success-criteria")))
    (raise (ScaffoldError "Z002" "brief has no success criteria")))
  brief)

(defn normalise-brief [brief]
  (cond (isinstance brief str) (check-brief (parse-brief-text brief))
        (isinstance brief dict) (check-brief (| {"id" "ib-1"} brief))
        True (raise (TypeError f"brief must be str or dict, got {(. (type brief) __name__)}"))))

;; ---------------------------------------------------------------- node building

(defn str-list [xs] (SList (lfor x xs (Str (str x)))))

(defn brief-node [b]
  (setv items [(Sym "intent-brief") (Sym (get b "id"))])
  (for [k (+ REQUIRED OPTIONAL-LISTS) :if (in k b)]
    (.extend items [(Kw k) (if (isinstance (get b k) list) (str-list (get b k)) (Str (str (get b k))))]))
  (SList items))

(defn form [head id #* pairs]
  (SList [(Sym head) (Sym id) #* (lfor [k v] pairs x [(Kw k) v] x)]))

(defn by-brief [brief-id field n quote]
  "Provenance for a node copied from the brief: type 0 wrote the brief, so its words carry :by type0 with the brief as source."
  [["by" (Sym "type0")] ["source" (Str f"intent brief {brief-id}, {field} {n}")] ["quote" (Str quote)]])

(defn why-text [n criterion [brief-id "brief"]]
  (write-canonical (form "why" f"w-{n}" ["term" (Sym f"criterion-{n}")] ["text" (Str criterion)]
                         #* (by-brief brief-id "success criterion" n criterion))))

(defn why-not-text [n goal [brief-id "brief"] [stated True]]
  (write-canonical (form "why-not" f"wn-{n}" ["term" (Sym f"non-goal-{n}")] ["reason" (Str goal)]
                         ["revisit-when" (Sym "never")]
                         #* (if stated (by-brief brief-id "non-goal" n goal) [["by" (Sym "inferred")]]))))

(setv CONTAINED ["mission.tdg" "spec.tdg" "scenarios.tdg"]
      DOCS-VIEW "docs")

(defn views-node []
  "The one declared view: the reading docs of the suite, generated from the tree and checked by lint (L601-L603)."
  (SList [(SList [(Sym "view") (Str DOCS-VIEW) (Kw "render") (Sym "docs")
                  (Kw "doc") (Str "Reading docs of this suite, generated from the tree by taskdagger expand; never edited by hand.")])]))

(defn outputs-node []
  "The :outputs table: the views row, so lint fails on a hand edit of a generated doc."
  (SList [(SList [(Sym "output") (Sym "views") (Kw "path") (Str ":views") (Kw "generator") (Sym "c-derive")
                  (Kw "check") (Str "lint L601-L603") (Kw "doc") (Str "Every file the root's :views declares.")])]))

(defn suite-text [b]
  "The suite header; :contains reaches every other scaffolded file from the root (dc-redo-tree)."
  (+ (write-canonical (form "suite" f"{(get b "id")}-suite" ["title" (Str (cut (str (get b "thesis")) 0 80))]
                            ["version" (Str "0.1.0")] ["status" (Sym "draft")]
                            ["contains" (SList (lfor f CONTAINED (Str f)))]
                            ["views" (views-node)] ["outputs" (outputs-node)]))
     "\n"))

(defn mission-text [b]
  (+ (.join "\n" [(write-canonical (brief-node b))
                  #* (lfor [i c] (enumerate (get b "success-criteria") 1) (why-text i c (get b "id")))
                  #* (if (.get b "non-goals")
                         (lfor [i g] (enumerate (get b "non-goals") 1) (why-not-text i g (get b "id")))
                         [(why-not-text 1 "none stated yet" (get b "id") False)])])
     "\n"))

(defn open-question-text [b]
  "The one open question a fresh spec carries: the first decision not yet written."
  (write-canonical (form "open-question" "oq-1"
                         ["text" (Str f"Which contract first serves criterion 1: {(get (get b "success-criteria") 0)}?")]
                         ["owner" (Str "type 0")])))

(defn drafts-text [b]
  "The draft marker as tree data, not a comment: every generated node to rewrite or remove before freezing."
  (setv n (len (get b "success-criteria"))
        whys (.join ", " (gfor i (range 1 (+ n 1)) f"w-{i}"))
        scs (.join ", " (gfor i (range 1 (+ (len SCENARIO-KINDS) 1)) f"sc-{i}")))
  (write-canonical (form "open-question" "oq-drafts"
                         ["text" (Str (+ f"Drafts to rewrite or remove before freezing: {whys} (generated from the success criteria); "
                                         f"suite-root, pa-1 and dc-1 (stubs in spec.tdg); {scs} (stub scenarios)."))]
                         ["owner" (Str "type 0")])))

(defn carry-texts []
  "Draft stubs of the carry kinds a spec tree must hold (term, prior-art, decision). No convention stub: a convention is
  adopted only with a why traced to type 0 or a need of the project (L521, dc-fix6-A), which a scaffold cannot know."
  [(write-canonical (SList [(Sym "term") (Sym "suite-root") (Kw "cat") (Sym "notation")
                            (Kw "text") (Str "The design/ directory that holds this suite.")]))
   (write-canonical (form "prior-art" "pa-1" ["name" (Str "none surveyed yet")]
                          ["use" (Str "Survey prior art before freezing.")]))
   (write-canonical
     (form "decision" "dc-1" ["chose" (Sym "contracts-first")]
           ["over" (SList [(SList [(Sym "option") (Sym "code-first") (Kw "reason")
                                   (Str "Contracts frozen before code keep parts parallel.")])])]
           ["why" (Str "Design before build.")] ["by" (Sym "inferred")]))])

(defn spec-text [b]
  (+ (.join "\n" [#* (lfor [id order text] PHASES
                          (write-canonical (SList [(Sym "phase") (Sym id) (Kw "order") (Int order)
                                                   (Kw "text") (Str text)])))
                  #* (carry-texts)
                  (open-question-text b)
                  (drafts-text b)])
     "\n"))

(defn scenario-text [n kind]
  (write-canonical (form "scenario" f"sc-{n}" ["kind" (Sym kind)]
                         ["text" (Str f"Stub {kind} scenario for w-1.")]
                         ["exercises" (SList [(Sym "w-1")])])))

(defn scenarios-text []
  (+ (.join "\n" (lfor [i k] (enumerate SCENARIO-KINDS 1) (scenario-text i k))) "\n"))

;; ---------------------------------------------------------------- writing

(defn check-root [root]
  (when (and (os.path.exists root) (or (not (os.path.isdir root)) (os.listdir root)))
    (raise (ScaffoldError "Z001" f"root exists and is not empty: {root}"))))

(defn scaffold-suite [brief root]
  "Write design/{suite,mission,spec,scenarios}.tdg under ROOT from BRIEF; return those ROOT-relative paths."
  (setv b (normalise-brief brief))
  (check-root root)
  (os.makedirs (os.path.join root SUITE-DIR) :exist-ok True)
  (setv files [["suite.tdg" (suite-text b)] ["mission.tdg" (mission-text b)]
               ["spec.tdg" (spec-text b)] ["scenarios.tdg" (scenarios-text)]])
  (for [[name text] files]
    (atomic-write (os.path.join root SUITE-DIR name) text))
  (lfor [name _] files f"{SUITE-DIR}/{name}"))
