"Assembly-time validators over the whole suite, constraint precedence, and mocks derived from shared fixtures."

(import taskdagger.diag [Diagnostic]
        taskdagger.nodes [SList]
        taskdagger.model [Model field headed? collect-forms]
        taskdagger.freeze-fields [field-set phrases kw-fields head-of contract-form]
        taskdagger.expand [expanded contract-digest]
        taskdagger.hashing [HashResult hash-v2 hash-input-from-form short-hash])

(setv KINDS {"frozen-contract" 2 "convention" 1 "label" 0})

;; ---------------------------------------------------------------- bind graph

(defn endpoint-id [node]
  (when (and (in (head-of node) #("from" "to")) (> (len node) 1)) (str (get node 1))))

(defn bind-pairs [refs]
  "(producer consumer) pairs of every bind and merge-into in a refs node."
  (setv out [])
  (when (headed? refs)
    (for [r (cut refs 1 None)]
      (cond (and (= (head-of r) "bind") (= (len r) 3))
            (do (setv [a b] [(endpoint-id (get r 1)) (endpoint-id (get r 2))])
                (when (and a b) (.append out #(a b))))
            (= (head-of r) "merge-into")
            (do (setv to (lfor x (cut r 1 None) :if (= (head-of x) "to") (endpoint-id x)))
                (for [x (cut r 1 None) :if (= (head-of x) "from") t to]
                  (.append out #((endpoint-id x) t)))))))
  out)

(defn producers-of [model]
  "Consumer contract id -> sorted ids of contracts bound into it."
  (setv out {})
  (for [c model.forms :if (= c.head "contract")]
    (for [[a b] (bind-pairs (field c "references"))]
      (.add (.setdefault out b (set)) a)))
  (dfor [k v] (.items out) k (sorted v)))

(defn contract-of [model cid]
  (setv f (.get model.index cid))
  (when (and f (= f.head "contract")) f))

(defn upstream [producers start]
  "Every contract upstream of START (exclusive), cycle-safe."
  (setv seen (set) todo (list (.get producers start [])))
  (while todo
    (setv n (.pop todo))
    (when (not-in n seen)
      (.add seen n)
      (.extend todo (.get producers n []))))
  seen)

(defn has-field? [model cid f]
  (setv c (contract-of model cid))
  (and c (in f (or (field-set c) []))))

;; ---------------------------------------------------------------- f-check-assembly

(defn required-fields [form]
  (lfor w (phrases form "requires field") :if (= (len w) 1) (get w 0)))

(defn transient-fields [form]
  (sfor w (phrases form "transient") f w f))

(defn consumer-findings [model producers consumer]
  "C296/C297 findings for one consumer contract."
  (setv out [])
  (for [f (required-fields consumer)]
    (setv subject f"{consumer.id} :{f}" direct (.get producers consumer.id []))
    (when (any (gfor p direct :setv c (contract-of model p) (and c (in f (transient-fields c)))))
      (.append out (Diagnostic "C297" "error" f"required field {f} is declared transient by its producer" :subject subject)))
    (when (any (gfor p direct
                     (and (not (has-field? model p f))
                          (any (gfor u (upstream producers p) (has-field? model u f))))))
      (.append out (Diagnostic "C296" "error" f"required field {f} is produced upstream but dropped mid-chain" :subject subject))))
  out)

(defn check-assembly [model]
  "Whole-suite assembly validators (C296, C297); TypeError when MODEL is not a Model."
  (when (not (isinstance model Model))
    (raise (TypeError f"check-assembly needs a Model, got {(. (type model) __name__)}")))
  (setv producers (producers-of model))
  (lfor c model.forms :if (= c.head "contract") d (consumer-findings model producers c) d))

;; ---------------------------------------------------------------- f-governing

(defn governing [constraints subject]
  "Winning constraint by precedence frozen-contract > convention (labels never constrain), and C299 diagnostics."
  (for [c constraints :if (not-in (get c "kind") KINDS)]
    (raise (ValueError (+ "unknown constraint kind " (repr (get c "kind"))))))
  (setv live (lfor c constraints :if (!= (get c "kind") "label") c)
        diags [] conflicted (set))
  (for [k (sorted (sfor c live (get c "key")))]
    (setv vals (fn [kind] (sfor c live :if (and (= (get c "key") k) (= (get c "kind") kind)) (get c "value")))
          fc (vals "frozen-contract") cv (vals "convention"))
    (when (and fc cv (!= fc cv))
      (.add conflicted k)
      (.append diags (Diagnostic "C299" "error"
                                 f"frozen contract and convention disagree on {k}; escalate to a human"
                                 :subject f"{subject} {k}"))))
  (setv ranked (sorted (lfor c live :if (not-in (get c "key") conflicted) c)
                       :key (fn [c] (- (get KINDS (get c "kind"))))))
  #((if (and ranked (not diags)) (dict (get ranked 0)) None) diags))

;; ---------------------------------------------------------------- f-mock-table

(defn mock-table [model contract-id]
  "One mock row per inline fixture of CONTRACT-ID, in fixture order: input with output or error."
  (setv form (contract-form model contract-id) out [])
  (for [fx (or (field form "fixtures") []) :if (= (head-of fx) "fixture")]
    (setv fs (kw-fields fx) row {"input" (.get fs "input" (SList []))})
    (cond (in "expected-error" fs) (setv (get row "error") (get fs "expected-error"))
          (in "expected-output" fs) (setv (get row "output") (get fs "expected-output")))
    (.append out row))
  out)

;; ---------------------------------------------------------------- expanded output (the freeze hashes it; c-expand expanded)

(defn v2-hasher [xmodel]
  "Recipe v2 full hash of the expanded contract node it is given (made a Form with c-model collect-forms, never looked
  up again by id), its fixture files resolved through XMODEL."
  (fn [node]
    (setv form (next (gfor f (collect-forms xmodel.vocab "<expanded>" [node]) :if (is f.parent None) f)))
    (. (hash-v2 (hash-input-from-form xmodel form)) full)))

(defn freeze-hash [model contract-id [pair None]]
  "HashResult (recipe 2) the freeze records for CONTRACT-ID: c-expand contract-digest over the expanded contract with
  recipe v2 injected as its hasher, never the source text of a macro call. PAIR is a precomputed (expanded model)."
  (setv [xmodel x] (or pair (expanded model))
        full (if (is x None)
                 ((v2-hasher xmodel) (. (contract-form xmodel contract-id) node))
                 (contract-digest x contract-id (v2-hasher xmodel))))
  (HashResult full (short-hash full) 2))
