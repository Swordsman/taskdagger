"Provenance and the three safeguards: who said it (:by, :source, :quote), no borrowed conventions, nothing freezes on a maybe."

(import re
        taskdagger.diag [Diagnostic]
        taskdagger.model [Model field ids])

(setv BY-REQUIRED (frozenset ["decision" "why" "why-not" "what-not" "how-not" "feature" "inventory-decision" "rule" "rule-not"])
      MAYBE #("maybe" "maybe-not")
      NEED-HEADS #("what" "why")
      ID-RE (re.compile r"[A-Za-z][A-Za-z0-9-]*[A-Za-z0-9]"))

(defn err [code message subject]
  (Diagnostic code "error" message :subject subject))

(defn text-of [form name]
  "Field NAME of FORM as stripped text, '' when absent."
  (setv v (field form name))
  (if (is v None) "" (.strip (str v))))

(defn subject-of [form]
  "The form's id, else its first positional (feature id, inventory-decision number) as text."
  (cond form.id form.id
        form.args (str (get form.args 0))
        True form.head))

(defn has-by? [vocab head]
  "True when HEAD's vocab spec declares a :by field."
  (setv spec (.get vocab.forms head))
  (and spec (in "by" spec.fields)))

(defn safe-ids [node]
  (try (ids node) (except [TypeError] [])))

(defn stance-of [form]
  "maybe, maybe-not or another stance: a feature's :status, an open-question's :stance."
  (text-of form (if (= form.head "feature") "status" "stance")))

;; ---------------------------------------------------------------- rules

(defn missing-by [model]
  "L524 for a required-provenance head without :by."
  (lfor f model.forms :if (and (in f.head BY-REQUIRED) (is (field f "by") None))
        (err "L524" f"({f.head} ...) has no :by" (subject-of f))))

(defn type0-unsourced [model]
  "L520 for :by type0 without a non-blank :source and :quote."
  (lfor f model.forms
        :if (and (has-by? model.vocab f.head) (= (text-of f "by") "type0")
                 (not (and (text-of f "source") (text-of f "quote"))))
        (err "L520" ":by type0 needs :source and :quote" (subject-of f))))

(defn traces? [model form]
  "True when FORM is a node a convention's why may rest on: one type 0 stated (:by type0) or a real need of the
  project (a what or why node)."
  (or (in form.head NEED-HEADS) (= (text-of form "by") "type0")))

(defn cited-ids [model text]
  "Ids of MODEL that TEXT names, in order."
  (lfor t (.findall ID-RE text) :if (in t model.index) t))

(defn borrowed-conventions [model]
  "L521 for a convention whose :why is blank or cites no node it may rest on (traces?): a convention is adopted only when
  its why traces to type 0 or to a real need of the project (ruling 10:21 safeguard 3, dc-fix6-A); the citation must
  resolve, so a why that only reads well passes nothing."
  (setv out [])
  (for [f model.forms :if (= f.head "convention")]
    (setv why (text-of f "why"))
    (cond (not why) (.append out (err "L521" "convention has no :why" (subject-of f)))
          (not (any (gfor i (cited-ids model why) (traces? model (get model.index i)))))
          (.append out (err "L521" "convention's :why cites no type0, what or why node" (subject-of f)))))
  out)

(defn maybe-forms [model]
  (lfor f model.forms :if (and (in f.head #("feature" "open-question")) (in (stance-of f) MAYBE)) f))

(defn undecided-maybes [model]
  "L523 for a maybe or maybe-not without :decide-when."
  (lfor f (maybe-forms model) :if (not (text-of f "decide-when"))
        (err "L523" f"{(stance-of f)} without :decide-when" (subject-of f))))

(defn frozen-refs [model fname]
  "Every id named by FNAME of a frozen contract."
  (set (gfor f model.forms :if (and (= f.head "contract") (= (text-of f "maturity") "frozen"))
             x (if (= fname "covers") (lfor v (or (field f fname) []) (str v)) (safe-ids (field f fname)))
             x)))

(defn frozen-maybes [model]
  "L522 for a maybe feature in a frozen :covers, or a maybe open-question in a frozen :for."
  (setv covers (frozen-refs model "covers") fors (frozen-refs model "for"))
  (lfor f (maybe-forms model)
        :if (in (subject-of f) (if (= f.head "feature") covers fors))
        (err "L522" "a frozen contract rests on a maybe" (subject-of f))))

(defn by-table [model]
  "id or first positional -> :by text, for every form that has one."
  (setv out {})
  (for [f model.forms]
    (setv s (subject-of f))
    (when (not-in s out) (setv (get out s) (text-of f "by"))))
  out)

(defn bad-rests-on [model]
  "L525 for :rests-on naming no node or a non-type0 node, or :rests-on on a type0 node."
  (setv table (by-table model) out [])
  (for [f model.forms]
    (setv rests (safe-ids (field f "rests-on")))
    (when rests
      (cond (= (text-of f "by") "type0")
            (.append out (err "L525" ":rests-on on a :by type0 node" (subject-of f)))
            (any (gfor r rests (!= (.get table r) "type0")))
            (.append out (err "L525" ":rests-on names no type0 node" (subject-of f))))))
  out)

(defn check [model]
  "Provenance and safeguard diagnostics for MODEL."
  (when (not (isinstance model Model))
    (raise (TypeError f"check needs a Model, got {(. (type model) __name__)}")))
  (+ (missing-by model) (type0-unsourced model) (borrowed-conventions model)
     (frozen-maybes model) (undecided-maybes model) (bad-rests-on model)))
