"Coverage of the tree by its independent documents (scenarios, walkthrough), of features by contracts, and the carry list a spec tree must hold."

(import collections [Counter]
        taskdagger.diag [Diagnostic]
        taskdagger.model [Model field ids of-head headed? id-node?])

(setv TREE-HEADS #("why" "what" "how" "contract")
      NOT-HEADS #("why-not" "what-not" "how-not")
      CARRY-HEADS #("term" "prior-art" "convention" "phase" "why-not" "decision"))

(defn err [code message subject]
  (Diagnostic code "error" message :subject subject))

(defn first-arg [form]
  (when form.args (str (get form.args 0))))

(defn safe-ids [node]
  "ids of NODE, [] for anything that is not an id list."
  (try (ids node) (except [TypeError] [])))

(defn tree-ids [model]
  "Ids of tree nodes: why, what, how, their nots, and contracts."
  (set (gfor f model.forms :if (and f.id (in f.head (+ TREE-HEADS NOT-HEADS))) f.id)))

;; ---------------------------------------------------------------- scenarios and walks

(defn missing-kinds [model]
  "Scenario kinds with no scenario, in vocab enum order."
  (when (not (isinstance model Model))
    (raise (TypeError f"missing-kinds needs a Model, got {(. (type model) __name__)}")))
  (setv kinds (get (. (get model.vocab.forms "scenario") fields ["kind"] type) 1)
        seen (set (gfor f (of-head model "scenario") (str (field f "kind" "")))))
  (lfor k kinds :if (not-in k seen) k))

(defn non-node-refs [model head fname code]
  "CODE for each HEAD whose FNAME names a resolved id that is not a tree node."
  (setv tree (tree-ids model) out [])
  (for [f (of-head model head)]
    (for [x (safe-ids (field f fname))]
      (when (and (in x model.index) (not-in x tree))
        (.append out (err code f"{head} {f.id} :{fname} names {x}, not a tree node" f.id)))))
  out)

(defn unwalked [model]
  "L504 for each what no walk validates."
  (setv done (set (gfor w (of-head model "walk") x (safe-ids (field w "validates")) x)))
  (lfor f (of-head model "what") :if (and f.id (not-in f.id done))
        (err "L504" "no walk validates this what" f.id)))

(defn duplicate-steps [model]
  "L505 for each walk reusing an earlier walk's :step."
  (setv seen (set) out [])
  (for [w (of-head model "walk")]
    (setv s (field w "step"))
    (if (in s seen)
        (.append out (err "L505" f"walk step {s} is used twice" w.id))
        (.add seen s)))
  out)

;; ---------------------------------------------------------------- features

(defn feature-gaps [model]
  "L506 uncovered in-scope features and L507 covers naming no feature; only when features exist."
  (setv feats (of-head model "feature"))
  (when (not feats) (return []))
  (setv declared (set (gfor f feats (first-arg f)))
        contracts (lfor c (of-head model "contract") :if c.id c)
        covered (set (gfor c contracts x (or (field c "covers") []) (str x))))
  (+ (lfor f feats :if (and (= (str (field f "status" "")) "in") (not-in (first-arg f) covered))
           (err "L506" "in-scope feature is covered by no contract" (first-arg f)))
     (lfor c contracts x (list (dict.fromkeys (gfor y (or (field c "covers") []) (str y))))
           :if (not-in x declared)
           (err "L507" f":covers names {x}, not a declared feature" c.id))))

;; ---------------------------------------------------------------- decisions and questions

(defn decision-faults [model]
  "L508 empty :over and L509 :chose among its own options."
  (setv out [])
  (for [d (of-head model "decision")]
    (setv over (or (field d "over") [])
          names (lfor o over :if (and (headed? o) (> (len o) 1)) (str (get o 1))))
    (when (not over) (.append out (err "L508" "decision has an empty :over" d.id)))
    (when (in (str (field d "chose" "")) names)
      (.append out (err "L509" "decision chose one of its own rejected options" d.id))))
  out)

(defn no-open-question [model]
  "L510 when the suite has no open-question."
  (if (of-head model "open-question") []
      (do (setv s (of-head model "suite"))
          [(err "L510" "the suite has no open-question" (if s (first-arg (get s 0)) None))])))

;; ---------------------------------------------------------------- phase 0 signatures

(defn container-map [model]
  "Contract id -> id of the first contract whose contains lists it."
  (setv out {})
  (for [c (of-head model "contract")]
    (setv h (field c "hierarchy"))
    (when (headed? h)
      (for [x (cut h 1 None)]
        (setv k (cond (id-node? x) (str x) (and (headed? x) (> (len x) 1)) (str (get x 1)) True None))
        (when (and k (not-in k out)) (setv (get out k) c.id)))))
  out)

(defn effective-phase [model cid parents contracts]
  "Phase order of contract CID, inherited from its nearest container; None when there is none."
  (setv seen (set) c cid)
  (while (and c (not-in c seen))
    (.add seen c)
    (setv f (.get contracts c) p (and f (field f "phase")))
    (when p
      (setv ph (.get model.index (str p)))
      (return (when (and ph (= ph.head "phase")) (int (field ph "order" 0)))))
    (setv c (.get parents c)))
  None)

(defn has-signature? [form]
  (setv i (field form "interface"))
  (and (headed? i) (in "signature" (lfor x i (str x)))))

(defn unsigned-phase0 [model]
  "L511 for module contracts in phase 0 without an interface signature."
  (setv parents (container-map model)
        contracts (dfor c (reversed (of-head model "contract")) :if c.id c.id c))
  (lfor c (of-head model "contract")
        :if (and c.id (= (str (field c "level" "")) "module")
                 (= (effective-phase model c.id parents contracts) 0) (not (has-signature? c)))
        (err "L511" "phase 0 module contract lacks an :interface :signature" c.id)))

;; ---------------------------------------------------------------- carry list

(defn missing-carry [model]
  "L512 for each carry kind the tree lacks."
  (setv heads (set (gfor f model.forms f.head)))
  (lfor h CARRY-HEADS
        :if (not (if (= h "why-not") (& heads (set NOT-HEADS)) (in h heads)))
        (Diagnostic "L512" "warning" f"the tree has no {h} form" :subject h)))

;; ---------------------------------------------------------------- entry

(defn check [model]
  "Every coverage finding over MODEL."
  (+ (lfor k (missing-kinds model) (err "L501" f"no scenario of kind {k}" k))
     (non-node-refs model "scenario" "exercises" "L502")
     (non-node-refs model "walk" "validates" "L503")
     (unwalked model) (duplicate-steps model) (feature-gaps model)
     (decision-faults model) (no-open-question model) (unsigned-phase0 model) (missing-carry model)))
