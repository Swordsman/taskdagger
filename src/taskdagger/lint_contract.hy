"Contract validation: design/13 rules 1-8, fan-in, provenance, fixture obligations, task placement, id shape and size bands."

(import re
        collections [Counter]
        taskdagger.diag [Diagnostic]
        taskdagger.nodes [Sym Kw SList]
        taskdagger.model [Model field of-head headed? id-node?])

(setv LEVEL-RANKS {"project" 4 "module" 3 "class" 2 "method" 1 "function" 1}
      KEBAB (re.compile r"[a-z0-9]+(-[a-z0-9]+)*")
      LEAF-LEVELS #("function" "method")
      BANDED-LEVELS #("module" "project"))

;; ---------------------------------------------------------------- small helpers

(defn diag [code severity message subject]
  (Diagnostic code severity message :subject subject))

(defn head-of [node]
  (when (headed? node) (str (get node 0))))

(defn contracts-of [model]
  "Contract forms by id, first wins. model.index alone is not used: from/to forms also carry ids."
  (setv out {})
  (for [f (of-head model "contract")]
    (when (and f.id (not-in f.id out)) (setv (get out f.id) f)))
  out)

(defn level-rank [level]
  "Rank of a contract level; KeyError for an unknown level."
  (get LEVEL-RANKS (str level)))

(defn contains-ids [form]
  "Ids listed in FORM's (contains ...), inline contracts by their id, in order."
  (setv h (field form "hierarchy"))
  (if (= (head-of h) "contains")
      (lfor x (cut h 1 None)
            :if (or (id-node? x) (and (headed? x) (> (len x) 1)))
            (str (if (id-node? x) x (get x 1))))
      []))

(defn bundle-fields [signature side]
  "Field names of the in or out bundle of a (-> (bundle ...) (bundle ...)) signature, else None."
  (when (not-in side #("in" "out"))
    (raise (ValueError f"side must be 'in' or 'out', got {side !r}")))
  (when (not (and (= (head-of signature) "->") (= (len signature) 3)
                  (= (head-of (get signature 1)) "bundle") (= (head-of (get signature 2)) "bundle")))
    (return None))
  (setv out [])
  (for [x (cut (get signature (if (= side "in") 1 2)) 1 None)]
    (when (and (isinstance x Sym) (= x "|")) (break))
    (when (isinstance x Kw) (.append out (str x))))
  out)

(defn sig-fields [form side]
  "bundle-fields of FORM's interface signature, None when it has none."
  (setv i (and form (field form "interface")))
  (when (not (headed? i)) (return None))
  (setv [_ fs] (split-plist i))
  (if (in "signature" fs) (bundle-fields (get fs "signature") side) None))

(defn split-plist [node]
  "Positional items and keyword fields of a headed NODE."
  (setv args [] fields {} i 1)
  (while (< i (len node))
    (setv x (get node i))
    (if (and (isinstance x Kw) (< (+ i 1) (len node)))
        (do (setv (get fields (str x)) (get node (+ i 1))) (+= i 2))
        (do (.append args x) (+= i 1))))
  #(args fields))

;; ---------------------------------------------------------------- ordering

(defn item-ids [item]
  "Every id inside an ordering item (gate conditions excluded)."
  (cond (id-node? item) [(str item)]
        (= (head-of item) "gate") (lfor x (cut item 2 None) y (item-ids x) y)
        (headed? item) (lfor x (cut item 1 None) y (item-ids x) y)
        True []))

(defn item-steps [item]
  "Steps an ordering item contributes: a par is one step, seq and gate flatten."
  (setv h (head-of item))
  (cond (id-node? item) [[(str item)]]
        (= h "par") [(item-ids item)]
        (= h "seq") (lfor x (cut item 1 None) s (item-steps x) s)
        (= h "gate") (lfor x (cut item 2 None) s (item-steps x) s)
        True []))

(defn ordering-steps [sequence]
  "The ids of each top-level step of a (sequence ...) in order."
  (when (!= (head-of sequence) "sequence")
    (raise (ValueError f"not a sequence: {sequence !r}")))
  (lfor x (cut sequence 1 None) s (item-steps x) s))

(defn precedence-edges [item]
  "(a, b) pairs where a is ordered before b by sequential steps inside ITEM."
  (setv h (head-of item))
  (when (not (in h #("sequence" "seq" "par" "gate"))) (return []))
  (setv kids (cut item (if (= h "gate") 2 1) None)
        out (lfor k kids e (precedence-edges k) e))
  (when (!= h "par")
    (for [[i a] (enumerate kids)]
      (for [b (cut kids (+ i 1) None)]
        (for [x (item-ids a)]
          (for [y (item-ids b)] (.append out #(x y)))))))
  out)

;; ---------------------------------------------------------------- refs

(defn binds [form]
  "(from-id, from-port, to-id, to-port) for each bind in FORM's refs."
  (setv r (field form "references") out [])
  (when (= (head-of r) "refs")
    (for [b (cut r 1 None)]
      (when (and (= (head-of b) "bind") (= (len b) 3))
        (setv [fa ff] (split-plist (get b 1)) [ta tf] (split-plist (get b 2)))
        (when (and fa ta)
          (.append out #((str (get fa 0)) (str (.get ff "port" "")) (str (get ta 0)) (str (.get tf "port" ""))))))))
  out)

(defn merges [form]
  "(to-id, port) of each merge-into in FORM's refs."
  (setv r (field form "references") out [])
  (when (= (head-of r) "refs")
    (for [m (cut r 1 None)]
      (when (and (= (head-of m) "merge-into") (> (len m) 1) (= (head-of (get m 1)) "to"))
        (setv [ta tf] (split-plist (get m 1)))
        (when ta (.append out #((str (get ta 0)) (str (.get tf "port" ""))))))))
  out)

(defn ref-ids [form]
  "Every id named in FORM's refs (bind from/to, merge-into to/from)."
  (setv r (field form "references") out [])
  (when (= (head-of r) "refs")
    (for [x (cut r 1 None)]
      (for [end (cut x 1 None)]
        (when (and (in (head-of end) #("from" "to")) (> (len end) 1))
          (.append out (str (get end 1)))))))
  out)

;; ---------------------------------------------------------------- rules (each: model, form -> diags)

(defn rule-strangers [model form]
  "L401: ordering or references name an id outside contains and self."
  (setv own (set (+ (contains-ids form) [form.id])) out [])
  (setv o (field form "ordering"))
  (for [[name found] [["ordering" (if (= (head-of o) "sequence") (item-ids o) [])]
                      ["references" (ref-ids form)]]]
    (for [x (list (dict.fromkeys found))]
      (when (not-in x own)
        (.append out (diag "L401" "error" f"{x} in :{name} is not a child of {form.id}" f"{form.id} :{name}")))))
  out)

(defn rule-ordering-cover [model form]
  "L402: with a non-empty ordering, each child appears exactly once."
  (setv o (field form "ordering"))
  (when (not (and (= (head-of o) "sequence") (> (len o) 1))) (return []))
  (setv n (Counter (item-ids o)))
  (lfor c (contains-ids form) :if (!= (.get n c 0) 1)
        (diag "L402" "error" f"child {c} appears {(.get n c 0)} times in the ordering" form.id)))

(defn rule-ports [model form]
  "L403: bind ports must be fields of the source output and target input bundles."
  (setv out [])
  (for [[a ap z zp] (binds form)]
    (for [[cid port side] [[a ap "out"] [z zp "in"]]]
      (setv fs (sig-fields (.get (contracts-of model) cid) side))
      (when (and (is-not fs None) (not-in port fs))
        (.append out (diag "L403" "error" f"port {port} is not in the {side} bundle of {cid}" form.id)))))
  out)

(defn rule-provenance [model form]
  "L404: observed contracts carry provenance."
  (if (and (= (str (field form "maturity" "")) "observed") (is (field form "provenance") None))
      [(diag "L404" "error" "observed contract without :provenance" form.id)]
      []))

(defn error-diag? [node]
  "True when an expected value holds a Diagnostic or a :severity error|warning entry."
  (when (not (isinstance node SList)) (return False))
  (when (and node (isinstance (get node 0) Sym) (= (get node 0) "Diagnostic")) (return True))
  (for [[a b] (zip node (cut node 1 None))]
    (when (and (isinstance a Kw) (= a "severity") (in (str b) #("error" "warning"))) (return True)))
  (any (gfor x node (error-diag? x))))

(defn fixture-kinds [form]
  "(has-output, has-error) over FORM's fixtures (dc-reneg-r4, shared by L405 and C204/C205): a diagnostic-producing output is an error case, fixture-file is both."
  (setv fx (or (field form "fixtures") []) outs [] errs [])
  (for [x fx]
    (setv h (head-of x))
    (cond (= h "fixture-file") (do (.append outs x) (.append errs x))
          (= h "fixture")
          (do (setv [_ fs] (split-plist x))
              (if (or (in "expected-error" fs) (error-diag? (.get fs "expected-output")))
                  (.append errs fs)
                  (when (in "expected-output" fs) (.append outs fs))))))
  (when (and (not outs) (>= (len errs) 2) (any (gfor e errs (and (isinstance e dict) (in "expected-output" e)))))
    (return #(True True)))
  #((bool outs) (bool errs)))

(defn ratified? [form]
  (setv p (field form "provenance"))
  (and (headed? p) (in "ratification" (get (split-plist p) 1))))

(defn integration? [form]
  (setv t (field form "task"))
  (and (headed? t) (= (str (.get (get (split-plist t) 1) "kind" "")) "integration")))

(defn rule-fixtures [model form]
  "L405: frozen function and method contracts need an output and an error fixture."
  (when (not (and (= (str (field form "maturity" "")) "frozen")
                  (in (str (field form "level" "")) LEAF-LEVELS)
                  (not (integration? form)) (not (ratified? form))))
    (return []))
  (setv [o e] (fixture-kinds form))
  (setv missing (if o "an error" "an output"))
  (if (and o e) []
      [(diag "L405" "error" f"frozen contract lacks {missing} fixture" form.id)]))

(defn rule-levels [model form]
  "L406: each child is strictly finer than its parent; a module may contain modules."
  (setv mine (.get LEVEL-RANKS (str (field form "level" ""))) out [])
  (when (is mine None) (return out))
  (for [cid (contains-ids form)]
    (setv c (.get (contracts-of model) cid)
          r (and c (.get LEVEL-RANKS (str (field c "level" "")))))
    (when (and r (>= r mine) (not (= mine r (get LEVEL-RANKS "module"))))
      (.append out (diag "L406" "error" f"{cid} is not finer than its parent {form.id}" cid))))
  out)

(defn row-var [form]
  (setv i (field form "interface"))
  (and (headed? i) (.get (get (split-plist i) 1) "row-var")))

(defn rule-row-var [model form]
  "L407: under a row variable, a child's input keeps every named parent input field."
  (setv pin (sig-fields form "in"))
  (when (not (and (row-var form) pin)) (return []))
  (setv out [])
  (for [cid (contains-ids form)]
    (setv cin (sig-fields (.get (contracts-of model) cid) "in"))
    (when (and (is-not cin None) (any (gfor f pin (not-in f cin))))
      (.append out (diag "L407" "error" f"{cid} drops input fields of {form.id}" cid))))
  out)

(defn rule-bind-order [model form]
  "L409 backward binds and L410 binds inside one par group."
  (setv o (field form "ordering"))
  (when (!= (head-of o) "sequence") (return []))
  (setv idx {} out [])
  (for [[k step] (enumerate (ordering-steps o))]
    (for [x step] (.setdefault idx x k)))
  (for [[a _ z _] (binds form)]
    (when (and (in a idx) (in z idx))
      (cond (> (get idx a) (get idx z))
            (.append out (diag "L409" "error" f"bind {a} -> {z} runs backward in the ordering" form.id))
            (= (get idx a) (get idx z))
            (.append out (diag "L410" "warning" f"bind {a} -> {z} inside one par group" form.id)))))
  out)

(defn rule-fan-in [model form]
  "L411: several binds into one (target, port) need a merge-into."
  (setv n (Counter (gfor [_ _ z zp] (binds form) #(z zp))) merged (set (merges form)))
  (lfor [k c] (.items n) :if (and (>= c 2) (not-in k merged))
        (diag "L411" "error" f"{c} binds into {(get k 0)} :{(get k 1)} without a merge-into" form.id)))

(defn child-forms [model form]
  "FORM's contains children that resolve to contracts."
  (setv cs (contracts-of model))
  (lfor cid (contains-ids form) :if (in cid cs) (get cs cid)))

(defn build-unit? [model form]
  "True when no contains child of FORM has contains children of its own."
  (not (any (gfor c (child-forms model form) (contains-ids c)))))

(defn grouping? [model form]
  "True when FORM has a module child."
  (any (gfor c (child-forms model form) (= (str (field c "level" "")) "module"))))

(defn rule-task-leaf [model form]
  "L412: tasks belong to build units."
  (if (and (is-not (field form "task") None) (not (build-unit? model form)))
      [(diag "L412" "error" "a :task on a contract that is not a build unit" form.id)]
      []))

(defn rule-row-unify [model form]
  "L413: a child input bound by nothing, absent from the parent input and no row variable."
  (setv pin (sig-fields form "in"))
  (when (or (is pin None) (row-var form)) (return []))
  (setv bound (set (gfor [_ _ z zp] (binds form) #(z zp))) out [])
  (for [cid (contains-ids form)]
    (for [f (or (sig-fields (.get (contracts-of model) cid) "in") [])]
      (when (and (not-in #(cid f) bound) (not-in f pin))
        (.append out (diag "L413" "warning" f"input {f} of {cid} is bound by nothing" f"{cid} :{f}")))))
  out)

(defn rule-id-shape [model form]
  "L414: contract ids are lowercase kebab-case."
  (if (KEBAB.fullmatch form.id) []
      [(diag "L414" "warning" "contract id is not lowercase kebab-case" form.id)]))

(defn rule-size-band [model form]
  "L415: module and project contracts hold at most 10 children; grouping contracts at least 2."
  (setv n (len (contains-ids form)))
  (if (and (in (str (field form "level" "")) BANDED-LEVELS)
           (or (> n 10) (and (< n 2) (grouping? model form))))
      [(diag "L415" "warning" f"{n} contains children, outside the size band" form.id)]
      []))

(setv PER-CONTRACT [rule-strangers rule-ordering-cover rule-ports rule-provenance rule-fixtures
                    rule-levels rule-row-var rule-bind-order rule-fan-in rule-task-leaf
                    rule-row-unify rule-id-shape rule-size-band])

;; ---------------------------------------------------------------- cycles (L408)

(defn find-cycles [graph order]
  "Each simple cycle of GRAPH (node -> successors) once, as its node set, scanning nodes in ORDER."
  (setv seen-cycles [] state {})
  (defn visit [n path]
    (setv (get state n) 1)
    (.append path n)
    (for [m (.get graph n [])]
      (cond (= (.get state m) 1)
            (do (setv cyc (frozenset (cut path (.index path m) None)))
                (when (not-in cyc seen-cycles) (.append seen-cycles cyc)))
            (not-in m state) (visit m path)))
    (.pop path)
    (setv (get state n) 2))
  (for [n order] (when (not-in n state) (visit n [])))
  seen-cycles)

(defn rule-cycles [model contracts]
  "L408: a cycle through contains, or an id ordered before itself within one contract's ordering."
  (setv order (lfor f contracts f.id)
        rank (dfor [i x] (enumerate order) x i)
        contains (dfor f contracts f.id (contains-ids f))
        out [])
  (setv graphs [[contains "contains"]])
  (for [f contracts]
    (setv o (field f "ordering"))
    (when (= (head-of o) "sequence")
      (setv prec {})
      (for [[a b] (precedence-edges o)]
        (.append (.setdefault prec a []) b))
      (.append graphs [prec "ordering"])))
  (for [[graph what] graphs]
    (setv nodes (+ order (sorted (- (set graph) (set order)))))
    (for [cyc (find-cycles graph nodes)]
      (setv first (min cyc :key (fn [x] #((.get rank x (len rank)) x))))
      (.append out (diag "L408" "error" f"cycle through {what}: {(sorted cyc)}" first))))
  out)

;; ---------------------------------------------------------------- entry

(defn check [model]
  "Every contract finding over MODEL."
  (when (not (isinstance model Model))
    (raise (TypeError f"check needs a Model, got {(. (type model) __name__)}")))
  (setv contracts (lfor f (of-head model "contract") :if f.id f))
  (+ (lfor f contracts rule PER-CONTRACT d (rule model f) d)
     (rule-cycles model contracts)))
