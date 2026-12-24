"Derives the build plan from the project contract. The spec is the plan: no separate dag file."

(import dataclasses [dataclass]
        typing [Any Optional]
        taskdagger.diag [Diagnostic]
        taskdagger.model [Model field children of-head headed? id-node?]
        taskdagger.graph :as graph
        taskdagger.fixtures [to-data])

;; ---------------------------------------------------------------- records

(defclass [(dataclass :frozen True)] Edge []
  "dst depends on src; kind is order, bind or contract."
  #^ str src
  #^ str dst
  #^ str kind)

(defclass [(dataclass :frozen True)] Task []
  "One build unit, copied from a contract's :task form and placed in the tree."
  #^ str id
  #^ str kind
  #^ Any test-path
  #^ tuple artifacts
  #^ tuple deps
  #^ tuple requires
  #^ Any chunk
  #^ Any pool
  #^ Any tier
  #^ Any readiness
  #^ Any phase
  #^ Any effort
  #^ tuple shared-resources
  #^ bool human-gate
  #^ bool drone
  #^ bool wash)

(defclass [(dataclass :frozen True)] Chunk []
  "A module contract of the project tree: its member tasks, sub-chunks and bind scope."
  #^ str id
  #^ tuple members
  #^ tuple children
  #^ tuple boundary-contracts
  #^ tuple internal-contracts
  #^ Any parent
  #^ Any pool
  #^ Any verification-task
  #^ int quality-metric)

(defclass [(dataclass :frozen True)] GateRecord []
  "One gate evaluation: the contract whose ordering holds it, the condition text, the branch taken."
  #^ str at
  #^ str condition
  #^ bool branch)

(defclass [(dataclass :frozen True)] Plan []
  "The derived build plan."
  #^ Any project
  #^ dict tasks
  #^ tuple edges
  #^ dict chunks
  #^ tuple tiers
  #^ tuple gates
  #^ tuple deferred)

(defn empty-plan []
  (Plan None {} #() {} #() #() #()))

(defn diag [code severity message [subject None]]
  (Diagnostic code severity message :subject subject))

;; ---------------------------------------------------------------- tree helpers

(defn contract? [model id]
  (and (in id model.index) (= (. (get model.index id) head) "contract")))

(defn field-str [form name]
  (setv v (field form name))
  (when (is-not v None) (str v)))

(defn has-task? [model id]
  (and (contract? model id) (is-not (field (get model.index id) "task") None)))

(defn module? [model id]
  (and (contract? model id) (= (field-str (get model.index id) "level") "module")))

(defn child-ids [model id]
  (lfor c (children model id) c.id))

(defn find-project [model project-id]
  "(project form or None, diagnostics)."
  (if (is-not project-id None)
      (if (contract? model project-id)
          #((get model.index project-id) [])
          #(None [(diag "P101" "error" f"no project contract {project-id}" project-id)]))
      (do (setv ps (lfor f (of-head model "contract") :if (= (field-str f "level") "project") f))
          (cond (= (len ps) 1) #((get ps 0) [])
                (not ps) #(None [(diag "P101" "error" "no contract with :level project")])
                True #(None [(diag "P102" "error" "several project contracts and no project-id"
                                   (.join " " (lfor p ps p.id)))])))))

(defn tree-parents [model root-id]
  "contract id -> list of containing contract ids, for every contract under ROOT-ID's hierarchy."
  (setv parents {} seen #{root-id} todo [root-id])
  (while todo
    (setv cur (.pop todo 0))
    (for [c (child-ids model cur)]
      (.append (.setdefault parents c []) cur)
      (when (not-in c seen)
        (.add seen c)
        (.append todo c))))
  parents)

(defn ancestors [parents id]
  "First-parent chain above ID, nearest first."
  (setv out [] cur id seen #{id})
  (while (and (in cur parents) (get parents cur))
    (setv cur (get (get parents cur) 0))
    (when (in cur seen) (break))
    (.add seen cur)
    (.append out cur))
  out)

(defn chunk-ids [model tiers parents]
  "Tiers in order, then every module contract nested below a tier that has no task of its own, sorted.
  A module contract with a :task is one build unit (its function contracts are its internals), not a chunk."
  (setv tier-set (set tiers)
        nested (sorted (gfor [c ps] (.items parents)
                             :if (and (module? model c) (not-in c tier-set) (not (has-task? model c))
                                      (& (set (ancestors parents c)) tier-set))
                             c)))
  (+ (list tiers) nested))

(defn leaves [model id [seen None]]
  "Task ids reachable through ID's hierarchy, ID itself first when it has a task."
  (setv seen (if (is None seen) (set) seen))
  (when (in id seen) (return []))
  (.add seen id)
  (setv out (if (has-task? model id) [id] []))
  (when (contract? model id)
    (for [c (child-ids model id)]
      (for [x (leaves model c seen) :if (not-in x out)] (.append out x))))
  out)

;; ---------------------------------------------------------------- gates

(defn cond-text [node]
  "Plain s-expression text of a gate condition."
  (cond (is node None) ""
        (isinstance node list) (+ "(" (.join " " (map cond-text node)) ")")
        True (str node)))

(defclass MalformedGate [ValueError])

(defn setting [manifest path]
  "Value at dotted PATH in a nested manifest dict, else None."
  (setv cur manifest)
  (for [k (.split path ".")]
    (if (and (isinstance cur dict) (in k cur))
        (setv cur (get cur k))
        (return None)))
  cur)

(defn eval-cond [model manifest cond]
  "Truth of a gate condition; MalformedGate for any other shape."
  (when (not (headed? cond)) (raise (MalformedGate f"not a condition: {cond !r}")))
  (setv op (str (get cond 0)) args (cut cond 1 None))
  (cond (= op "maturity")
        (do (when (or (!= (len args) 2) (not (all (map id-node? args))))
              (raise (MalformedGate "maturity needs ID STATE")))
            (setv [i s] (lfor a args (str a)))
            (and (contract? model i) (= (field-str (get model.index i) "maturity") s)))
        (= op "manifest")
        (do (when (or (not args) (not (all (map id-node? args))))
              (raise (MalformedGate "manifest needs KEY+")))
            (is (setting manifest (.join "." (map str args))) True))
        (= op "all") (all (lfor c args (eval-cond model manifest c)))
        (= op "any") (any (lfor c args (eval-cond model manifest c)))
        True (raise (MalformedGate f"unknown condition {op}"))))

;; ---------------------------------------------------------------- orderings

(defclass Walk []
  "Accumulator for one derivation's ordering walk."
  (defn __init__ [self model manifest]
    (setv self.model model self.manifest manifest
          self.edges (set) self.deferred [] self.gates [] self.diags [] self.reached (set))))

(defn link [walk before after]
  (for [a before b after :if (!= a b)]
    (.add walk.edges #(a b "order"))))

(defn seq-leaves [walk owner items]
  "Leaves of ITEMS in sequence, with order edges from each step's leaves to the next's."
  (setv out [] prev None)
  (for [item items]
    (setv cur (step-leaves walk owner item))
    (when (and prev cur) (link walk prev cur))
    (when cur (setv prev cur))
    (.extend out cur))
  out)

(defn gate-leaves [walk owner node]
  "Body leaves when the gate holds; otherwise defer them and return none."
  (setv cond (if (> (len node) 1) (get node 1) None)
        body (cut node 2 None))
  (try (setv ok (eval-cond walk.model walk.manifest cond))
       (except [e MalformedGate]
         (.append walk.diags (diag "P105" "error" f"malformed gate condition: {e}" owner))
         (setv ok False)))
  (.append walk.gates (GateRecord owner (cond-text cond) ok))
  (if ok
      (seq-leaves walk owner body)
      (do (setv held (lfor item body x (all-leaves walk owner item) x))
          (.extend walk.deferred held)
          (.append walk.diags (diag "P107" "info" (+ "gate false, deferred: " (.join " " held)) owner))
          [])))

(defn all-leaves [walk owner item]
  "Every leaf an ordering item names, with no edges (used for deferred bodies)."
  (cond (id-node? item) (leaves walk.model (str item))
        (headed? item) (lfor x (cut item (if (= (str (get item 0)) "gate") 2 1) None)
                             y (all-leaves walk owner x) y)
        True []))

(defn step-leaves [walk owner item]
  "Leaves of one ordering step, adding the order edges it implies."
  (cond (id-node? item)
        (do (setv i (str item))
            (if (contract? walk.model i)
                (do (setv ls (leaves walk.model i))
                    (.update walk.reached ls)
                    ls)
                (do (.append walk.diags (diag "P103" "warning" f"ordering of {owner} names unknown id {i}" i))
                    [])))
        (headed? item)
        (do (setv op (str (get item 0)))
            (cond (in op #("sequence" "seq")) (seq-leaves walk owner (cut item 1 None))
                  (= op "par") (lfor x (cut item 1 None) y (step-leaves walk owner x) y)
                  (= op "gate") (gate-leaves walk owner item)
                  True []))
        True []))

(defn walk-orderings [walk ids]
  "Evaluate the :ordering of every contract in IDS."
  (for [i ids]
    (setv o (field (get walk.model.index i) "ordering"))
    (when (headed? o) (step-leaves walk i o))))

;; ---------------------------------------------------------------- binds

(defn owner-task [model parents id]
  "ID when it has a task, else the nearest containing contract with a task, else None."
  (for [c (+ [id] (ancestors parents id))]
    (when (has-task? model c) (return c)))
  None)

(defn observed? [model id]
  (= (field-str (get model.index id) "maturity") "observed"))

(defn bind-ends [node]
  "(from-id, to-id) of a bind form, or None when malformed."
  (setv ends (dfor x (cut node 1 None) :if (and (headed? x) (> (len x) 1)) (str (get x 0)) (str (get x 1))))
  (when (and (in "from" ends) (in "to" ends)) #((get ends "from") (get ends "to"))))

(defn all-binds [model]
  "(from-id, to-id) of every bind in any contract's :references."
  (lfor f (of-head model "contract")
        :setv r (field f "references")
        :if (headed? r)
        b (cut r 1 None)
        :if (and (headed? b) (= (str (get b 0)) "bind"))
        :setv ends (bind-ends b)
        :if ends
        ends))

(defn resolve-binds [model parents binds]
  "(edges, extra requires task->set, unknown deps task->set, diagnostics)."
  (setv edges (set) extra {} unknown {} diags [])
  (for [[a b] binds]
    (cond (not (contract? model b))
          (.append diags (diag "P103" "warning" f"bind names unknown id {b}" b))
          (is (owner-task model parents b) None)
          (when (not (observed? model b))
            (.append diags (diag "P106" "warning" f"bind endpoint {b} has no task and is not observed" b)))
          True
          (do (setv dst (owner-task model parents b))
              (cond (not (contract? model a))
                    (do (.add (.setdefault unknown dst (set)) a)
                        (.append diags (diag "P103" "warning" f"bind into {dst} names unknown id {a}" a)))
                    (is (owner-task model parents a) None)
                    (if (observed? model a)
                        (.add (.setdefault extra dst (set)) a)
                        (.append diags (diag "P106" "warning" f"bind endpoint {a} has no task and is not observed" a)))
                    True
                    (do (setv src (owner-task model parents a))
                        (when (!= src a) (.add (.setdefault extra dst (set)) a))
                        (when (!= src dst) (.add edges #(src dst "bind"))))))))
  #(edges extra unknown diags))

;; ---------------------------------------------------------------- tasks and chunks

(defn truthy [node]
  (or (is node True) (and (isinstance node str) (= (str node) "true"))))

(defn task-fields [form]
  "The :task form of a contract FORM as a dict of raw nodes (key text without colon)."
  (setv items (cut (field form "task") 1 None))
  (dfor i (range 0 (- (len items) 1) 2) (str (get items i)) (get items (+ i 1))))

(defn opt-str [node]
  (when (is-not node None) (str node)))

(defn make-task [model form chunk tier deps requires]
  (setv t (task-fields form)
        tp (.get t "test-path")
        eff (.get t "effort"))
  (Task form.id (str (get t "kind"))
        (if (or (is tp None) (= (str tp) "")) None (str tp))
        (tuple (lfor a (.get t "artifacts" []) (str a)))
        deps requires chunk (opt-str (.get t "pool")) tier
        (opt-str (.get t "readiness")) (field-str form "phase")
        (when (isinstance eff int) (int eff))
        (tuple (lfor s (.get t "shared-resources" []) (str s)))
        (truthy (.get t "human-gate")) (truthy (.get t "drone")) (truthy (.get t "wash"))))

(defn place [parents chunk-set tier-set id]
  "(innermost enclosing chunk, enclosing tier) of ID."
  (setv up (ancestors parents id))
  #((next (gfor c up :if (in c chunk-set) c) None)
    (next (gfor c (+ [id] up) :if (in c tier-set) c) None)))

(defn quality [members edges]
  "(internal, boundary) source contract ids and the quality metric for a chunk's members."
  (setv ms (set members) internal [] boundary [])
  (for [e edges :if (and (= e.kind "bind") (in e.src ms))]
    (.append (if (in e.dst ms) internal boundary) e.src))
  (setv total (+ (len internal) (len boundary)))
  #((tuple (sorted (set internal))) (tuple (sorted (set boundary)))
    (if total (// (* (len internal) 100) total) 100)))

(defn verification-of [model tasks cid]
  "The first direct child of CID that is an integration or verification task."
  (next (gfor c (child-ids model cid)
              :if (and (in c tasks) (in (. (get tasks c) kind) #("integration" "verification")))
              c)
        None))

(defn make-chunk [model tasks edges parents chunk-set cid]
  (setv v (verification-of model tasks cid)
        members (sorted (gfor t (.values tasks) :if (and (= t.chunk cid) (!= t.id v)) t.id))
        pools (set (gfor m members (. (get tasks m) pool)))
        [internal boundary metric] (quality members edges))
  (Chunk cid (tuple members)
         (tuple (sorted (gfor c chunk-set :if (= (get (place parents chunk-set #{} c) 0) cid) c)))
         boundary internal
         (get (place parents chunk-set #{} cid) 0)
         (if (and members (= (len pools) 1)) (next (iter pools)) None)
         v metric))

;; ---------------------------------------------------------------- derive

(defn assemble [model project manifest]
  "Plan and diagnostics for a found PROJECT form."
  (setv parents (tree-parents model project.id)
        tiers (lfor c (child-ids model project.id) :if (module? model c) c)
        chunk-list (chunk-ids model tiers parents)
        chunk-set (set chunk-list)
        walk (Walk model manifest))
  (walk-orderings walk (+ [project.id] (sorted (gfor c parents :if (contract? model c) c))))
  (setv deferred (sorted (set walk.deferred))
        held (set deferred)
        task-ids (sorted (gfor f (of-head model "contract")
                               :if (and f.id (is-not (field f "task") None) (not-in f.id held)) f.id))
        [bind-edges extra unknown bind-diags] (resolve-binds model parents (all-binds model))
        edges (sorted (gfor [a b k] (| walk.edges bind-edges)
                            :if (and (not-in a held) (not-in b held))
                            (Edge a b k))
                      :key (fn [e] #(e.src e.dst e.kind)))
        diags (+ walk.diags bind-diags))
  (setv tasks {})
  (for [i task-ids]
    (setv srcs (set (gfor e edges :if (= e.dst i) e.src))
          deps (tuple (sorted (| srcs (- (.get unknown i (set)) held))))
          requires (tuple (sorted (| srcs (- (.get extra i (set)) held))))
          [chunk tier] (place parents chunk-set (set tiers) i)
          (get tasks i) (make-task model (get model.index i) chunk tier deps requires))
    (when (and (not-in i walk.reached))
      (.append diags (diag "P104" "warning" f"task {i} is not reached by any ordering" i))))
  (setv chunks (dfor c chunk-list c (make-chunk model tasks edges parents chunk-set c)))
  #((Plan project.id tasks (tuple edges) chunks (tuple tiers) (tuple walk.gates) (tuple deferred)) diags))

(defn derive-plan [model [project-id None] [manifest None]]
  "(Plan, diagnostics) derived from MODEL's project contract."
  (when (not (isinstance model Model))
    (raise (TypeError f"derive-plan needs a Model, got {(. (type model) __name__)}")))
  (setv [project diags] (find-project model project-id))
  (if (is project None)
      #((empty-plan) diags)
      (assemble model project manifest)))

;; ---------------------------------------------------------------- queries

(defn check-plan-type [plan]
  (when (not (isinstance plan Plan))
    (raise (TypeError f"needs a Plan, got {(. (type plan) __name__)}"))))

(defn critical-path [plan]
  "(task ids on the heaviest path, its total effort); effort defaults to 1."
  (check-plan-type plan)
  (setv r (graph.critical-path (list plan.tasks)
                               (sorted (set (gfor e plan.edges #(e.src e.dst))))
                               (dfor [i t] (.items plan.tasks) i (if (is t.effort None) 1 t.effort))))
  #((get r "path") (get r "length")))

(defn plan-to-data [plan]
  "Canonical data of PLAN."
  (check-plan-type plan)
  (to-data plan))
