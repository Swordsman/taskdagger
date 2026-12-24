"No behavioural rule lost silently: trace ids covered once, rules rendered from one source in the template they name."

(import taskdagger.diag [Diagnostic]
        taskdagger.nodes [SList Kw Sym]
        taskdagger.model [Model field of-head])

(import re)

(setv PLACED-STATUS #("carried" "kept" "native"))

(defn holds-text? [rt txt]
  "True when txt states the whole rule text rt as a word-bounded span (L535, dc-reneg-build2)."
  (and (bool rt) (is-not (re.search (+ "(?<!\\w)" (re.escape rt) "(?!\\w)") txt) None)))

(defn err [code message subject]
  (Diagnostic code "error" message :subject subject))

(defn strs [node]
  "The items of a list node as strs; [] for anything else."
  (if (isinstance node SList) (lfor x node (str x)) []))

(defn text-of [form name]
  (setv v (field form name))
  (if (is v None) "" (str v)))

(defn headed? [node head]
  (and (isinstance node SList) node (isinstance (get node 0) Sym) (= (str (get node 0)) head)))

(defn body-blocks [node start]
  "List blocks of NODE from index START, skipping keyword fields and their values."
  (setv out [] i start)
  (while (< i (len node))
    (setv x (get node i))
    (cond (isinstance x Kw) (+= i 2)
          True (do (when (isinstance x SList) (.append out x)) (+= i 1))))
  out)

(defn flat-blocks [blocks]
  "BLOCKS with each section replaced by its own blocks, in order."
  (lfor b blocks x (if (headed? b "section") (flat-blocks (body-blocks b 2)) [b]) x))

(defn section-names [template]
  "Headings of TEMPLATE's top-level sections, plus top."
  (| #{"top"} (sfor b (body-blocks template.node 2) :if (and (headed? b "section") (> (len b) 1)) (str (get b 1)))))

(defn prose-md? [text]
  "True unless TEXT is a heading, a code fence, front matter or a one-line label."
  (setv t (.strip text))
  (not (or (.startswith t #("#" "```" "---"))
           (and (not-in "\n" t) (.endswith t ":")))))

;; ---------------------------------------------------------------- coverage

(defn coverage [model]
  "L530, L531, L532 over trace ids and rule :v2 lists; a suite with no trace form gives none of them."
  (setv traces (of-head model "trace")
        traced (lfor f traces x (strs (field f "ids")) x)
        cover {} out [])
  (for [f (+ (of-head model "rule") (of-head model "rule-not"))]
    (for [v (strs (field f "v2"))]
      (.append (.setdefault cover v []) f.id)
      (when (and traces (not-in v traced))
        (.append out (err "L531" f":v2 {v} is in no trace" f.id)))))
  (for [t traced]
    (cond (not-in t cover) (.append out (err "L530" "trace id covered by no rule or rule-not" t))
          (> (len (get cover t)) 1) (.append out (err "L532" f"trace id covered by {(get cover t)}" t))))
  out)

(defn rule-fields [model]
  "L533 section not in the :in template, L534 kept without :decision."
  (setv templates (dfor t (of-head model "template") t.id t) out [])
  (for [r (of-head model "rule")]
    (setv t (.get templates (text-of r "in")))
    (when (not-in (text-of r "section") (if t (section-names t) #{}))
      (.append out (err "L533" f":section {(text-of r "section")!r} is not a section of {(text-of r "in")}" r.id)))
    (when (and (= (text-of r "status") "kept") (is (field r "decision") None))
      (.append out (err "L534" "kept rule without :decision" r.id))))
  out)

;; ---------------------------------------------------------------- single source

(defn template-blocks [model rules held]
  "L535, L536 and L537 (bad placement) per template, and rule id -> templates placing it."
  (setv out [] placed {})
  (for [t (of-head model "template")]
    (setv k 0)
    (for [b (flat-blocks (body-blocks t.node 2))]
      (cond (and (headed? b "md") (> (len b) 1))
            (do (+= k 1)
                (setv txt (str (get b 1)))
                (for [[rid r] (.items rules)]
                  (setv rt (text-of r "text"))
                  (when (holds-text? rt txt)
                    (.append out (err "L535" f"md block {t.id}:{k} holds the text of the rule" rid))))
                (when (and (in t.id held) (prose-md? txt))
                  (.append out (err "L536" "prose md block in a rule template" f"{t.id}:{k}"))))
            (and (headed? b "rule") (> (len b) 1))
            (do (setv rid (str (get b 1)))
                (when (or (not-in rid rules) (!= (text-of (get rules rid) "in") t.id))
                  (.append out (err "L537" f"(rule {rid}) in {t.id} names no rule of that template" rid)))
                (.append (.setdefault placed rid []) t.id))
            (and (headed? b "use-rule") (> (len b) 1))
            (when (not-in (str (get b 1)) rules)
              (.append out (err "L537" f"(use-rule {(get b 1)}) in {t.id} names no rule" (str (get b 1))))))))
  #(out placed))

(defn single-source [model]
  "L535 to L537: rule wording lives only in rule nodes and each placed rule renders once."
  (setv rules (dfor r (of-head model "rule") r.id r)
        held (sfor r (.values rules) (text-of r "in"))
        [out placed] (template-blocks model rules held))
  (for [[rid r] (.items rules)]
    (cond (> (len (.get placed rid [])) 1)
          (.append out (err "L537" "rule placed more than once" rid))
          (and (in (text-of r "status") PLACED-STATUS) (not-in rid placed))
          (.append out (err "L537" f"status {(text-of r "status")} rule is placed by no (rule ID) block" rid))))
  out)

(defn check [model]
  "Rule coverage and single-source diagnostics for MODEL."
  (when (not (isinstance model Model))
    (raise (TypeError f"check needs a Model, got {(. (type model) __name__)}")))
  (+ (coverage model) (rule-fields model) (single-source model)))
