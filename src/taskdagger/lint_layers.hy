"The why-chain: whats serve whys, hows serve whats, contracts serve whats or hows; nots stay closed; phases never depend forward."

(import taskdagger.diag [Diagnostic]
        taskdagger.nodes [Str]
        taskdagger.model [Model field ids of-head headed? id-node?])

(setv NOT-HEADS #("why-not" "what-not" "how-not")
      SERVES {"what" #("why") "how" #("what") "contract" #("what" "how")}
      SERVE-CODES {"what" "L203" "how" "L204" "contract" "L205"}
      PORT-HEADS #("from" "to"))

(defn diag [code severity message subject]
  (Diagnostic code severity message :subject subject))

(defn safe-ids [node]
  (try (ids node) (except [TypeError] [])))

(defn node-of [model id]
  "The form named ID; bind port forms (from, to) never shadow a real node."
  (setv f (.get model.index id))
  (if (and f (in f.head PORT-HEADS))
      (next (gfor g model.forms :if (and (= g.id id) (not-in g.head PORT-HEADS)) g) f)
      f))

(defn blank? [node]
  (or (is node None) (and (isinstance node Str) (not (.strip node)))))

;; ---------------------------------------------------------------- service chain

(defn empty-for [model]
  "L201 whats and L202 hows with an empty :for."
  (lfor [head code word] [["what" "L201" "unjustified"] ["how" "L202" "untraceable"]]
        f (of-head model head) :if (and f.id (not (safe-ids (field f "for"))))
        (diag code "error" f"{head} with an empty :for ({word})" f.id)))

(defn wrong-targets [model]
  "L203-L205: a :for naming a resolved node of the wrong layer."
  (setv out [])
  (for [[head allowed] (.items SERVES)]
    (for [f (of-head model head) :if f.id]
      (for [x (safe-ids (field f "for"))]
        (setv t (node-of model x))
        (setv want (.join " or " allowed))
        (when (and t (not-in t.head allowed))
          (.append out (diag (get SERVE-CODES head) "error" f"{x} is a {t.head}, not a {want}"
                             f"{head} {f.id} :for"))))))
  out)

(defn unmet-whys [model]
  "Ids of non-aspirational whys that no what serves, in load order."
  (when (not (isinstance model Model))
    (raise (TypeError f"unmet-whys needs a Model, got {(. (type model) __name__)}")))
  (setv served (set (gfor w (of-head model "what") x (safe-ids (field w "for")) x)))
  (lfor f (of-head model "why")
        :if (and f.id (not-in f.id served) (!= (str (field f "aspirational" "")) "true"))
        f.id))

;; ---------------------------------------------------------------- nots

(defn not-faults [model]
  "L207 blank reasons and L208 blank revisit-when strings."
  (setv out [])
  (for [h NOT-HEADS f (of-head model h) :if f.id]
    (when (blank? (field f "reason"))
      (.append out (diag "L207" "error" "not with an empty :reason" f.id)))
    (setv r (field f "revisit-when"))
    (when (and (isinstance r Str) (blank? r))
      (.append out (diag "L208" "error" "not with a blank :revisit-when" f.id))))
  out)

(defn reintroduced [model]
  "L209: a closed not's term reused by a why, what, how or as a contract id."
  (setv closed (set (gfor h NOT-HEADS f (of-head model h)
                          :if (and (is (field f "reopened") None) (field f "term"))
                          (str (field f "term")))))
  (+ (lfor h #("why" "what" "how") f (of-head model h)
           :if (and f.id (in (str (field f "term" "")) closed))
           (diag "L209" "error" "term belongs to a closed not" f.id))
     (lfor f (of-head model "contract") :if (and f.id (in f.id closed))
           (diag "L209" "error" "contract id is a closed not's term" f.id))))

;; ---------------------------------------------------------------- phases

(defn container-map [model]
  "Contract id -> id of the first contract whose contains lists it."
  (setv out {})
  (for [c (of-head model "contract")]
    (for [k (contains-ids c)]
      (when (not-in k out) (setv (get out k) c.id))))
  out)

(defn contains-ids [form]
  (setv h (field form "hierarchy"))
  (if (headed? h)
      (lfor x (cut h 1 None)
            :if (or (id-node? x) (and (headed? x) (> (len x) 1)))
            (str (if (id-node? x) x (get x 1))))
      []))

(defn own-phase [model form]
  (setv p (field form "phase") ph (and p (id-node? p) (node-of model (str p))))
  (when (and ph (= ph.head "phase") (is-not (field ph "order") None))
    (int (field ph "order"))))

(defn phase-in [model id parents]
  "Effective phase of ID given the container map PARENTS."
  (setv seen (set) c id)
  (while (and c (not-in c seen))
    (.add seen c)
    (setv f (node-of model c))
    (when (is f None) (return None))
    (when (is-not (field f "phase") None) (return (own-phase model f)))
    (setv c (.get parents c)))
  None)

(defn phase-of [model id]
  "Effective phase order of ID: its own :phase, else its nearest container's; KeyError for an unknown id."
  (when (not-in id model.index) (raise (KeyError f"unknown id: {id}")))
  (phase-in model id (container-map model)))

(defn step-ids [item]
  (cond (id-node? item) [(str item)]
        (headed? item) (lfor x (cut item (if (= (str (get item 0)) "gate") 2 1) None) y (step-ids x) y)
        True []))

(defn dependencies [model]
  "(node, dependency) pairs: :for targets, contains children, earlier sequence steps."
  (setv out [])
  (for [f model.forms :if (and f.id (not-in f.head PORT-HEADS))]
    (for [x (safe-ids (field f "for"))] (.append out #(f.id x)))
    (when (= f.head "contract")
      (for [x (contains-ids f)] (.append out #(f.id x)))
      (setv o (field f "ordering"))
      (when (headed? o)
        (setv steps (lfor s (cut o 1 None) (step-ids s)))
        (for [[k step] (enumerate steps)]
          (for [earlier (cut steps 0 k) a step b earlier] (.append out #(a b)))))))
  out)

(defn inversions [model]
  "L210 for each dependency on a node of a later phase."
  (setv parents (container-map model) memo {} out [] seen (set))
  (defn ph [x]
    (when (not-in x memo) (setv (get memo x) (phase-in model x parents)))
    (get memo x))
  (for [[a b] (dependencies model)]
    (setv pa (ph a) pb (ph b))
    (when (and (is-not pa None) (is-not pb None) (> pb pa) (not-in #(a b) seen))
      (.add seen #(a b))
      (.append out (diag "L210" "error" f"{a} (phase {pa}) depends on {b} (phase {pb})" a))))
  out)

;; ---------------------------------------------------------------- entry

(defn check [model]
  "Every layer finding over MODEL."
  (when (not (isinstance model Model))
    (raise (TypeError f"check needs a Model, got {(. (type model) __name__)}")))
  (+ (empty-for model) (wrong-targets model)
     (lfor w (unmet-whys model) (diag "L206" "warning" "no what serves this why" w))
     (not-faults model) (reintroduced model) (inversions model)))
