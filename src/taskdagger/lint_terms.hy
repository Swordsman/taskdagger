"Term use: declared terms, one layer per term, no category-crossing compounds, no reserved words."

(import re
        taskdagger.diag [Diagnostic]
        taskdagger.nodes [Str]
        taskdagger.model [Model field of-head id-node? headed?])

(setv NODE-LAYER {"why" "why" "what" "what" "how" "how" "why-not" "why" "what-not" "what" "how-not" "how"}
      NOT-HEADS #("why-not" "what-not" "how-not")
      TOKEN (re.compile r"[A-Za-z0-9]+"))

(defn diag [code severity message subject]
  (Diagnostic code severity message :subject subject))

(defn need-str [x name]
  (when (not (isinstance x str))
    (raise (TypeError f"{name} must be a str, got {(. (type x) __name__)}")))
  x)

;; ---------------------------------------------------------------- pure helpers

(defn term-parts [term]
  "TERM split on hyphens."
  (.split (need-str term "term") "-"))

(defn contains-term? [term other]
  "True when OTHER's parts are a contiguous run of TERM's parts and TERM != OTHER."
  (setv a (term-parts term) b (term-parts other) n (len b))
  (and (!= (str term) (str other))
       (any (gfor i (range (+ (- (len a) n) 1)) (= (cut a i (+ i n)) b)))))

(defn reserved-hits [text reserved]
  "Reserved words found in TEXT as whole tokens, case-insensitively, in RESERVED order."
  (setv tokens (set (gfor t (TOKEN.findall (need-str text "text")) (.lower t))))
  (lfor w reserved :if (in (.lower (str w)) tokens) (str w)))

;; ---------------------------------------------------------------- rules

(defn term-nodes [model]
  "Layer nodes that carry a :term."
  (lfor h NODE-LAYER f (of-head model h) :if (and f.id (is-not (field f "term") None)) f))

(defn undeclared [model]
  "L301 info for each node :term with no (term ...) declaration."
  (setv nodes (sorted (term-nodes model) :key (fn [f] (.index model.forms f))))
  (lfor f nodes :if (not-in (str (field f "term")) model.terms)
        (diag "L301" "info" "node term is not declared" f.id)))

(defn cross-layer [model]
  "L302 for a term used as :term in more than one layer, a not and its reintroduction aside."
  (setv by {} out [])
  (for [f (term-nodes model)]
    (.append (.setdefault by (str (field f "term")) []) f))
  (for [[t fs] (.items by)]
    (setv layers (set (gfor f fs (get NODE-LAYER f.head)))
          plain (set (gfor f fs :if (not-in f.head NOT-HEADS) (get NODE-LAYER f.head))))
    (when (and (> (len layers) 1) (or (> (len plain) 1) (not plain)))
      (.append out (diag "L302" "error" f"term {t} is used in layers {(sorted layers)}" t))))
  out)

(defn compounds [model]
  "L303 for a declared term holding another declared term of a different :cat."
  (setv cats (dfor [t f] (.items model.terms) t (str (field f "cat" ""))) out [])
  (for [a cats b cats]
    (when (and (!= (get cats a) (get cats b)) (contains-term? a b))
      (.append out (diag "L303" "error" f"{a} ({(get cats a)}) holds {b} ({(get cats b)})" a))))
  out)

(defn form-texts [form]
  "(subject, text) pairs of FORM: its id or term symbol, its :term, and every string in its field values at any depth except :fixtures (test data), quoted words removed."
  (setv subject (or form.id (when (and form.args (id-node? (get form.args 0))) (str (get form.args 0))) form.head)
        out [#(subject subject)])
  (when (is-not (field form "term") None) (.append out #(subject (str (field form "term")))))
  (for [[k v] (.items form.fields) :if (!= k "fixtures") x (strings-in v)]
    (.append out #(subject (unquote-mentions (str x)))))
  out)

(defn unquote-mentions [text]
  "TEXT with each single-quoted word ('w', no whitespace) and each double-quoted span removed: a quoted word is a mention, not a use."
  (re.sub r"'[^'\s]+'|\"[^\"]*\"" " " text))

(defn strings-in [v]
  "Every Str in V at any depth (lists and nested forms alike)."
  (cond (isinstance v Str) [v]
        (isinstance v list) (lfor x v s (strings-in x) s)
        True []))

(defn reserved-words [model reserved]
  "L304 once per (subject, word) for reserved tokens in ids, terms and string fields."
  (setv seen (set) out [])
  (for [f model.forms [subject text] (form-texts f) w (reserved-hits text reserved)]
    (when (not-in #(subject w) seen)
      (.add seen #(subject w))
      (.append out (diag "L304" "error" f"reserved word {w} appears in {subject}" subject))))
  out)

(defn check [model [reserved #("chl")]]
  "Every term finding over MODEL."
  (when (not (isinstance model Model))
    (raise (TypeError f"check needs a Model, got {(. (type model) __name__)}")))
  (+ (undeclared model) (cross-layer model) (compounds model) (reserved-words model reserved)))
