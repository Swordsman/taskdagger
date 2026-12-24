"The typed tree and its read-only queries."

(import dataclasses [dataclass]
        typing [Any Optional]
        taskdagger.nodes [Sym Kw Str SList])

(defclass [(dataclass :frozen True :eq False)] Form []
  "One vocabulary form: head, id (when addressable), positional args, fields, source node, file, parent id."
  #^ str head
  #^ (get Optional str) id
  #^ tuple args
  #^ dict fields
  #^ Any node
  #^ str file
  #^ (get Optional str) parent)

(defclass [(dataclass :frozen True :eq False)] Model []
  "A loaded suite: files, forms in file then position order, the id index and the term table."
  #^ str root
  #^ tuple files
  #^ tuple forms
  #^ dict index
  #^ dict terms
  #^ Any vocab)

;; ---------------------------------------------------------------- building (used by the loader)

(defn headed? [node]
  (and (isinstance node SList) (> (len node) 0) (isinstance (get node 0) Sym)))

(defn id-node? [node]
  (or (isinstance node Sym) (isinstance node Str)))

(defn split-node [node]
  "Positional items (up to the first keyword) and fields of NODE; the first value of a repeated key wins."
  (setv args [] fields {} i 1)
  (while (and (< i (len node)) (not (isinstance (get node i) Kw)))
    (.append args (get node i))
    (+= i 1))
  (while (< i (len node))
    (setv k (get node i))
    (if (and (isinstance k Kw) (< (+ i 1) (len node)) (not (isinstance (get node (+ i 1)) Kw)))
        (do (when (not-in (str k) fields)
              (setv (get fields (str k)) (get node (+ i 1))))
            (+= i 2))
        (+= i 1)))
  #((tuple args) fields))

(defn form-id [spec head args]
  "The id of an addressable form (first arg typed id, head not term), else None."
  (when (and spec (!= head "term") spec.args (= (get spec.args 0) #("id")) args (id-node? (get args 0)))
    (str (get args 0))))

(defn make-form [vocab node file parent]
  "Form for a headed NODE."
  (setv head (str (get node 0))
        [args fields] (split-node node))
  (Form head (form-id (.get vocab.forms head) head args) args fields node file parent))

(defn typed-subforms [vocab type value]
  "Headed nodes inside VALUE that TYPE admits as vocabulary forms, in order."
  (setv k (get type 0))
  (cond (= k "form") (if (and (headed? value) (in (str (get value 0)) (get type 1))) [value] [])
        (= k "list") (if (isinstance value SList)
                         (lfor x value n (typed-subforms vocab (get type 1) x) n)
                         [])
        (= k "or") (do (for [t (get type 1) :if (= (get t 0) "form")]
                         (setv found (typed-subforms vocab t value))
                         (when found (return found)))
                       [])
        True []))

(defn subforms [vocab form]
  "Nested form nodes of FORM, in source order, by its vocabulary spec."
  (setv spec (.get vocab.forms form.head))
  (when (is spec None) (return []))
  (setv found [])
  (for [[i x] (enumerate form.args)]
    (setv t (if (< i (len spec.args)) (get spec.args i) spec.rest))
    (when t (.extend found (typed-subforms vocab t x))))
  (for [[name v] (.items form.fields)]
    (setv fs (.get spec.fields name))
    (when fs (.extend found (typed-subforms vocab fs.type v))))
  (sorted found :key position-key))

(defn position-key [node]
  (setv p (getattr node "pos" None))
  (if p #(p.line p.col) #(0 0)))

(defn walk-forms [vocab node file parent top]
  "NODE's Form (kept when TOP or addressable) followed by its nested addressable Forms."
  (setv form (make-form vocab node file parent)
        inner (if form.id form.id parent)
        out (if (or top form.id) [form] []))
  (for [sub (subforms vocab form)]
    (.extend out (walk-forms vocab sub file inner False)))
  out)

(defn collect-forms [vocab file nodes]
  "Forms of one file: every headed top-level node and every nested addressable form, in position order."
  (lfor n nodes :if (headed? n) f (walk-forms vocab n file None True) f))

(defn make-model [root files forms vocab]
  "Model over FORMS; the first form with an id or term wins its index or terms entry."
  (setv index {} terms {})
  (for [f forms]
    (when (and f.id (not-in f.id index))
      (setv (get index f.id) f))
    (when (and (= f.head "term") f.args (id-node? (get f.args 0)) (not-in (str (get f.args 0)) terms))
      (setv (get terms (str (get f.args 0))) f)))
  (Model (str root) (tuple files) (tuple forms) index terms vocab))

;; ---------------------------------------------------------------- queries

(defn field [form name [default None]]
  "The raw node of FORM's field NAME, or DEFAULT."
  (when (not (isinstance form Form))
    (raise (TypeError f"field needs a Form, got {(. (type form) __name__)}")))
  (.get form.fields name default))

(defn ids [node]
  "The ids in a ref value (one id or a list of ids) as plain strs."
  (cond (is node None) []
        (id-node? node) [(str node)]
        (isinstance node SList)
        (lfor x node (if (id-node? x) (str x) (raise (TypeError f"not an id: {x !r}"))))
        True (raise (TypeError f"not an id or list of ids: {node !r}"))))

(defn plist [node]
  "A (:k v ...) list as a dict keyed by keyword text."
  (when (not (isinstance node SList))
    (raise (TypeError f"plist needs a list, got {(. (type node) __name__)}")))
  (when (% (len node) 2)
    (raise (ValueError "plist has odd length")))
  (setv out {})
  (for [i (range 0 (len node) 2)]
    (when (not (isinstance (get node i) Kw))
      (raise (ValueError f"plist key is not a keyword: {(get node i) !r}")))
    (setv (get out (str (get node i))) (get node (+ i 1))))
  out)

(defn children [model contract-id]
  "Contracts in CONTRACT-ID's contains, in order; unresolved ids are skipped."
  (setv form (get model.index contract-id))
  (when (!= form.head "contract")
    (raise (KeyError f"not a contract: {contract-id}")))
  (setv h (field form "hierarchy"))
  (when (not (headed? h)) (return []))
  (setv out [])
  (for [x (cut h 1 None)]
    (setv key (cond (id-node? x) (str x)
                    (and (headed? x) (> (len x) 1) (id-node? (get x 1))) (str (get x 1))
                    True None))
    (setv c (.get model.index key))
    (when (and c (= c.head "contract"))
      (.append out c)))
  out)

(defn of-head [model head]
  "Forms with HEAD in file then position order; KeyError for a head the vocabulary lacks."
  (when (not-in head model.vocab.forms)
    (raise (KeyError f"unknown head: {head}")))
  (lfor f model.forms :if (= f.head head) f))
