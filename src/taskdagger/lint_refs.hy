"Every id a node names resolves; each edge is stated once; forward references and orphans are reported."

(import collections [Counter]
        taskdagger.diag [Diagnostic]
        taskdagger.nodes [Kw]
        taskdagger.model [Model field of-head headed? id-node?])

(setv FIELD-NAMES {"contains" "hierarchy" "sequence" "ordering" "refs" "references"})
(setv SPECIAL-HEADS #("contains" "sequence" "refs")
      PORT-HEADS #("from" "to" "merge-into")
      ORPHAN-LEVELS #("function" "method" "class"))

(defn diag [code severity message subject]
  (Diagnostic code severity message :subject subject))

(defn head-of [node]
  (when (headed? node) (str (get node 0))))

(defn id-list [node]
  "Ids in a ref value: one id, or the id items of a list."
  (cond (id-node? node) [(str node)]
        (isinstance node list) (lfor x node :if (id-node? x) (str x))
        True []))

(defn nodes-of [model]
  "Addressable forms that are real nodes (bind port forms only echo ids)."
  (lfor f model.forms :if (and f.id (not-in f.head PORT-HEADS)) f))

;; ---------------------------------------------------------------- edges

(defn contains-edges [form]
  (setv h (field form "hierarchy"))
  (if (= (head-of h) "contains")
      (lfor x (cut h 1 None)
            :if (or (id-node? x) (and (headed? x) (> (len x) 1)))
            (str (if (id-node? x) x (get x 1))))
      []))

(defn sequence-ids [item]
  "Ids inside an ordering item, gate conditions excluded."
  (setv h (head-of item))
  (cond (id-node? item) [(str item)]
        (in h #("sequence" "par" "seq")) (lfor x (cut item 1 None) y (sequence-ids x) y)
        (= h "gate") (lfor x (cut item 2 None) y (sequence-ids x) y)
        True []))

(defn refs-ids [form]
  "Ids at the ends of FORM's binds and merge-intos, in order."
  (setv r (field form "references") out [])
  (when (= (head-of r) "refs")
    (for [x (cut r 1 None) end (cut x 1 None)]
      (when (and (in (head-of end) #("from" "to")) (> (len end) 1))
        (.append out (str (get end 1))))))
  out)

(defn ref-type? [type]
  "True for id, (ref ...), (list id) and (list (ref ...))."
  (setv k (get type 0))
  (or (in k #("id" "ref"))
      (and (= k "list") (in (get (get type 1) 0) #("id" "ref")))))

(defn nested-nodes [type value]
  "Headed nodes inside VALUE admitted by form-typed TYPE (through list and or)."
  (setv k (get type 0))
  (cond (= k "form") (if (and (headed? value) (in (str (get value 0)) (get type 1))) [value] [])
        (= k "list") (if (isinstance value list) (lfor x value n (nested-nodes (get type 1) x) n) [])
        (= k "or") (lfor t (get type 1) n (nested-nodes t value) n)
        True []))

(defn node-fields [node]
  "Keyword field dict of a headed NODE."
  (setv out {} items (list (cut node 1 None)) i 0)
  (while (< i (len items))
    (setv x (get items i))
    (if (and (isinstance x Kw) (< (+ i 1) (len items)))
        (do (setv (get out (str x)) (get items (+ i 1))) (+= i 2))
        (+= i 1)))
  out)

(defn typed-ref-groups [vocab head fields]
  "(field, ids) for each ref-typed field of a HEAD form, descending into non-addressable subforms."
  (setv spec (.get vocab.forms head) out [])
  (when (is spec None) (return out))
  (for [[name v] (.items fields)]
    (setv fs (.get spec.fields name))
    (cond (is fs None) None
          (ref-type? fs.type) (.append out #(name (id-list v)))
          True (for [sub (nested-nodes fs.type v)]
                 (setv h (str (get sub 0)) sspec (.get vocab.forms h))
                 (when (and sspec (not-in h SPECIAL-HEADS)
                            (not (and sspec.args (= (get sspec.args 0) #("id")))))
                   (.extend out (typed-ref-groups vocab h (node-fields sub)))))))
  out)

(defn form-edges [vocab form]
  "(field, [target ids]) groups of FORM, one group per ref list."
  (+ (typed-ref-groups vocab form.head form.fields)
     (if (= form.head "contract")
         [#("contains" (contains-edges form))
          #("sequence" (sequence-ids (field form "ordering")))
          #("refs" (refs-ids form))]
         [])))

(defn ref-edges [model]
  "(source-id, field, target-id) in load order, duplicates kept."
  (when (not (isinstance model Model))
    (raise (TypeError f"ref-edges needs a Model, got {(. (type model) __name__)}")))
  (lfor f (nodes-of model) [fld targets] (form-edges model.vocab f) t targets #(f.id fld t)))

;; ---------------------------------------------------------------- findings

(defn load-order [model]
  "Id -> load position of its first real node."
  (setv out {})
  (for [[i f] (enumerate (nodes-of model))]
    (.setdefault out f.id i))
  out)

(setv TOOL-GENERATORS (frozenset ["c-expand" "c-derive" "c-workorder" "c-stubs" "c-commands-contract"]))

(defn tool-generator? [fld t]
  "True for an :outputs row's :generator naming one of the tool's own generators, which no user suite defines."
  (and (= fld "generator") (in t TOOL-GENERATORS)))

(defn edge-findings [model]
  "L101 unresolved, L103 forward and L102 duplicate findings over every ref list."
  (setv order (load-order model) out [])
  (for [[i f] (enumerate (nodes-of model))]
    (for [[fld targets] (form-edges model.vocab f)]
      (setv subject f"{f.head} {f.id} :{(.get FIELD-NAMES fld fld)}")
      (for [t (list (dict.fromkeys targets))]
        (cond (tool-generator? fld t) None
              (not-in t order)
              (.append out (diag "L101" "error" f"unresolved id {t}" subject))
              (> (get order t) (get order f.id))
              (.append out (diag "L103" "info" f"forward reference to {t}" subject))))
      (when (and (!= fld "sequence") (!= fld "refs"))
        (for [[t n] (.items (Counter targets)) :if (> n 1)]
          (.append out (diag "L102" "error" f"{t} is listed {n} times" subject))))))
  out)

(defn duplicate-binds [model]
  "L102 for a bind stated twice in one refs."
  (setv out [])
  (for [f (of-head model "contract") :if f.id]
    (setv r (field f "references"))
    (when (= (head-of r) "refs")
      (setv n (Counter (gfor b (cut r 1 None) :if (= (head-of b) "bind") (repr b))))
      (for [[b k] (.items n) :if (> k 1)]
        (.append out (diag "L102" "error" "a bind is stated twice" f"contract {f.id} :references")))))
  out)

(defn held-ids [model]
  (set (gfor f (of-head model "contract") x (contains-edges f) x)))

(defn orphans-and-roots [model]
  "L104 orphan leaf contracts and L105 when more than one root contract exists."
  (setv held (held-ids model)
        free (lfor f (of-head model "contract") :if (and f.id (not-in f.id held)) f)
        out (lfor f free :if (in (str (field f "level" "")) ORPHAN-LEVELS)
                  (diag "L104" "warning" "no contains holds this contract" f.id)))
  (when (> (len free) 1)
    (setv s (of-head model "suite") names (.join " " (gfor f free f.id)))
    (.append out (diag "L105" "info" f"several root contracts: {names}"
                       (when (and s (. (get s 0) args)) (str (get (. (get s 0) args) 0))))))
  out)

(defn check [model]
  "Every reference finding over MODEL."
  (when (not (isinstance model Model))
    (raise (TypeError f"check needs a Model, got {(. (type model) __name__)}")))
  (+ (edge-findings model) (duplicate-binds model) (orphans-and-roots model)))
