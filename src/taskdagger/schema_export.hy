"S-expression schema export of the vocabulary and the legacy dag.json shape, plus validators. No JSON (dc-json-ban)."

(import taskdagger.nodes [Sym Kw Str SList]
        taskdagger.writer [write-canonical]
        taskdagger.vocab [Vocab FormSpec FieldSpec parse-type check-value])

(setv SCHEMA-VERSION "1"
      ;; legacy dag.json keys, with c-bridge's names: shape -> [(key type required)]
      LEGACY-SHAPES
      [["dag-json" [["epic" "dict" False] ["tasks" "(list dag-task)" True]
                    ["chunks" "(list dag-chunk)" False] ["contracts" "(list dag-contract)" False]]]
       ["dag-task" [["id" "str" True] ["description" "str" False] ["name" "str" False]
                    ["test_path" "str" False] ["dependencies" "(list str)" False]
                    ["output_artifacts" "(list str)" False]]]
       ["dag-chunk" [["id" "str" True] ["name" "str" False] ["members" "(list str)" False]]]
       ["dag-contract" [["id" "str" True] ["type" "str" False] ["contract_maturity" "str" False]
                        ["name" "str" False] ["scope" "str" False] ["contract_hash" "str" False]
                        ["verification_strategy" "str" False] ["blocking" "bool" False]
                        ["parties" "dict" False] ["definition" "dict" False] ["stub" "dict" False]
                        ["provenance" "dict" False] ["fixtures" "list" False]]]])

;; ---------------------------------------------------------------- export

(defn sym [x] (Sym x))
(defn bool-sym [b] (Sym (if b "true" "false")))

(defn type-node [t]
  "The vocab type expression node of type tuple T, unchanged from its source spelling."
  (setv k (get t 0))
  (cond (= (len t) 1) (Sym k)
        (in k #("enum" "ref" "form")) (SList (+ [(Sym k)] (lfor h (get t 1) (Sym h))))
        (= k "list") (SList [(Sym "list") (type-node (get t 1))])
        True (SList (+ [(Sym "or")] (lfor x (get t 1) (type-node x))))))

(defn field-node [fs]
  (SList [(Sym "field") (Sym fs.name) (Kw "type") (type-node fs.type) (Kw "required") (bool-sym fs.required)]))

(defn form-schema [spec]
  "(form-schema HEAD :args (...) :rest T|nil :fields (...)) for one FormSpec."
  (SList [(Sym "form-schema") (Sym spec.head)
          (Kw "args") (SList (lfor a spec.args (type-node a)))
          (Kw "rest") (if (is spec.rest None) (Sym "nil") (type-node spec.rest))
          (Kw "fields") (SList (lfor n (sorted spec.fields) (field-node (get spec.fields n))))]))

(defn legacy-key [row]
  (setv [name t req] row)
  (SList [(Sym "key") (Sym name) (Kw "type") (parse-legacy-type t) (Kw "required") (bool-sym req)]))

(defn parse-legacy-type [t]
  (if (.startswith t "(list ")
      (SList [(Sym "list") (Sym (cut t 6 -1))])
      (Sym t)))

(defn legacy-shape []
  "(legacy-shape dag-json (shape NAME (key K :type T :required B) ...) ...)."
  (SList (+ [(Sym "legacy-shape") (Sym "dag-json")]
            (lfor [name rows] LEGACY-SHAPES
                  (SList (+ [(Sym "shape") (Sym name)] (lfor r rows (legacy-key r))))))))

(defn export-schema [vocab]
  "The schema node for VOCAB: one form-schema per head in sorted order, then the legacy shape."
  (when (not (isinstance vocab Vocab))
    (raise (TypeError f"export-schema needs a Vocab, got {(. (type vocab) __name__)}")))
  (SList (+ [(Sym "schema") (Str (or vocab.version SCHEMA-VERSION))]
            (lfor h (sorted vocab.forms) (form-schema (get vocab.forms h)))
            [(legacy-shape)])))

(defn schema-text [vocab]
  "Canonical text of export-schema(VOCAB): same vocab, same bytes."
  (write-canonical (export-schema vocab)))

;; ---------------------------------------------------------------- reading a schema back

(defn schema? [node]
  (and (isinstance node SList) node (= (get node 0) "schema")))

(defn kw-get [items key]
  "Value after keyword KEY in ITEMS, or None."
  (for [i (range 0 (- (len items) 1))]
    (when (and (isinstance (get items i) Kw) (= (get items i) key))
      (return (get items (+ i 1))))))

(defn spec-of [node]
  "FormSpec rebuilt from one form-schema node."
  (setv head (str (get node 1)) rest (kw-get node "rest"))
  (FormSpec head "schema" None
            (tuple (gfor a (kw-get node "args") (parse-type a "<schema>")))
            (if (= rest "nil") None (parse-type rest "<schema>"))
            (dfor f (kw-get node "fields")
                  (str (get f 1))
                  (FieldSpec (str (get f 1)) (parse-type (kw-get f "type") "<schema>")
                             (= (kw-get f "required") "true")))))

(defn schema-vocab [schema]
  "A Vocab view of SCHEMA (gloss verb sets are not part of the schema, so gloss values are checked for shape only)."
  (when (not (schema? schema))
    (raise (TypeError f"validate needs a (schema ...) node, got {(. (type schema) __name__)}")))
  (Vocab (str (get schema 1))
         (dfor n schema :if (and (isinstance n SList) n (= (get n 0) "form-schema"))
               (str (get n 1)) (spec-of n))
         (frozenset) (frozenset)))

;; ---------------------------------------------------------------- validate-form

(setv GLOSS-MEMBERSHIP (frozenset ["V010" "V011"]))

(defn value-reasons [vocab t node path]
  (lfor d (check-value vocab t node path) :if (not-in d.code GLOSS-MEMBERSHIP)
        f"{path}: {d.message}"))

(defn split-items [node body-ok]
  "Positional items, [(key value)] pairs and structural reasons of NODE; with BODY-OK (:rest sexpr) items after the fields are body items, as in c-vocab."
  (setv pos [] pairs [] bad [] i 1)
  (while (< i (len node))
    (setv x (get node i))
    (cond (and (or body-ok (not pairs)) (not (isinstance x Kw))) (do (.append pos x) (+= i 1))
          (not (isinstance x Kw)) (do (.append bad "positional item after a keyword") (+= i 1))
          (>= (+ i 1) (len node)) (do (.append bad f"keyword :{x} has no value") (+= i 1))
          True (do (.append pairs #((str x) (get node (+ i 1)))) (+= i 2))))
  #(pos pairs bad))

(defn form-reasons [vocab node path]
  "Reasons for NODE as one form at PATH (\"\" for the root)."
  (when (not (and (isinstance node SList) node (isinstance (get node 0) Sym)))
    (return [f"{path}: not a non-empty list with a symbol head"]))
  (setv head (str (get node 0)) spec (.get vocab.forms head))
  (when (is spec None) (return [f"{path}: unknown head {head}"]))
  (setv here (if path f"{path}/{head}" head)
        [pos pairs bad] (split-items node (= spec.rest #("sexpr")))
        out (lfor b bad f"{here}: {b}")
        seen (set))
  (when (< (len pos) (len spec.args))
    (.append out f"{here}: missing positional item {(+ (len pos) 1)}"))
  (for [[i x] (enumerate pos)]
    (setv t (if (< i (len spec.args)) (get spec.args i) spec.rest))
    (if (is t None)
        (.append out f"{here}: extra positional item {(+ i 1)}")
        (.extend out (value-reasons vocab t x f"{here}/{(+ i 1)}"))))
  (for [[k v] pairs]
    (setv fs (.get spec.fields k))
    (cond (in k seen) (.append out f"{here}: duplicate field {k}")
          (is fs None) (.append out f"{here}: unknown field {k}")
          True (.extend out (value-reasons vocab fs.type v f"{here}/:{k}")))
    (.add seen k))
  (for [n (sorted spec.fields)]
    (when (and (. (get spec.fields n) required) (not-in n seen))
      (.append out f"{here}: missing required field {n}")))
  out)

(defn validate-form [schema node]
  "Sorted 'PATH: reason' strings for NODE against SCHEMA; [] when valid."
  (sorted (form-reasons (schema-vocab schema) node "")))

;; ---------------------------------------------------------------- validate-legacy

(defn legacy-shapes [schema]
  "{shape-name: [(key type-node required)]} from SCHEMA's legacy-shape form."
  (when (not (schema? schema))
    (raise (TypeError f"validate needs a (schema ...) node, got {(. (type schema) __name__)}")))
  (setv ls (next (gfor n schema :if (and (isinstance n SList) n (= (get n 0) "legacy-shape")) n) None))
  (if (is ls None)
      {}
      (dfor s (cut ls 2 None)
            (str (get s 1))
            (lfor k (cut s 2 None) #((str (get k 1)) (kw-get k "type") (= (kw-get k "required") "true"))))))

(defn type-label [t] (write-canonical t))

(defn legacy-value-reasons [shapes t x path]
  (setv k (if (isinstance t SList) "list" (str t)))
  (cond (in k shapes) (legacy-reasons shapes k x path)
        (= k "str") (if (isinstance x str) [] [f"{path}: expected str"])
        (= k "bool") (if (isinstance x bool) [] [f"{path}: expected bool"])
        (= k "dict") (if (isinstance x dict) [] [f"{path}: expected dict"])
        (= k "list") (cond (not (isinstance x list)) [f"{path}: expected {(type-label t)}"]
                           (isinstance t SList)
                           (lfor [i y] (enumerate x)
                                 r (legacy-value-reasons shapes (get t 1) y f"{path}/{i}") r)
                           True [])
        True [f"{path}: expected {(type-label t)}"]))

(defn legacy-reasons [shapes name data path]
  (when (not (isinstance data dict)) (return [f"{path}: expected {name}"]))
  (setv out [])
  (for [[key t req] (get shapes name)]
    (cond (in key data) (.extend out (legacy-value-reasons shapes t (get data key) f"{path}/{key}"))
          req (.append out f"{path}: missing required key {key}")))
  out)

(defn validate-legacy [schema data]
  "Sorted 'PATH: reason' strings for a bridge-decoded legacy dict against legacy-shape; unknown keys allowed."
  (sorted (legacy-reasons (legacy-shapes schema) "dag-json" data "")))
