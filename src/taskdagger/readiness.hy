"Which tasks may start now. Pure: reads plan and state, returns ordered task ids."

(import taskdagger.plan [Plan]
        taskdagger.graph :as graph)

(setv MODES #("parallel" "sequential" "hybrid")
      GATES #("contract" "stub" "verified")
      POLICY-MODES #("spec-only" "validated" "enforced")
      DONE #("completed" "skipped")
      OPEN #("pending" "ready"))

(defclass ReadinessError [ValueError]
  "A readiness input error; .code is P401 (task missing from state) or P402 (unknown setting value)."
  (defn __init__ [self code message]
    (.__init__ (super) f"{code}: {message}")
    (setv self.code code)))

;; ---------------------------------------------------------------- state access

(defn check-policy [policy]
  "POLICY as a dict of the four readiness settings; P402 for an unknown value."
  (setv p {"readiness" (.get policy "readiness" "parallel") "chunk-gate" (.get policy "chunk-gate" "contract")
           "mode" (.get policy "mode" "validated") "start-on-observed" (is (.get policy "start-on-observed" False) True)})
  (for [[k allowed] [["readiness" MODES] ["chunk-gate" GATES] ["mode" POLICY-MODES]]]
    (when (not-in (get p k) allowed)
      (raise (ReadinessError "P402" f"unknown {k} {(get p k) !r}"))))
  p)

(defn status [state id]
  (get (get (get state "tasks") id) "status"))

(defn contract-info [state id]
  (.get (.get state "contracts" {}) id {}))

(defn chunk-status [state id]
  (.get (.get (.get state "chunks" {}) id {}) "status"))

;; ---------------------------------------------------------------- rules

(defn maturity-ok? [state policy id]
  "The frozen rule: frozen, observed on opt-in; under spec-only anything but broken."
  (setv m (.get (contract-info state id) "maturity" "provisional"))
  (if (= (get policy "mode") "spec-only")
      (!= m "broken")
      (or (= m "frozen") (and (= m "observed") (get policy "start-on-observed")))))

(defn gate-ok? [plan state policy id]
  "The chunk-gate rule for required contract ID owned by another chunk."
  (setv owner (. (get plan.tasks id) chunk)
        verified (= (chunk-status state owner) "verified")
        gate (get policy "chunk-gate"))
  (cond (= gate "contract") (maturity-ok? state policy id)
        (= gate "stub") (or verified (and (maturity-ok? state policy id)
                                           (is (.get (contract-info state id) "stub") True)))
        True verified))

(defn foreign? [plan task id]
  (and (in id plan.tasks) (!= (. (get plan.tasks id) chunk) task.chunk)))

(defn mode-of [task policy]
  (setv m (or task.readiness (get policy "readiness")))
  (when (not-in m MODES) (raise (ReadinessError "P402" f"unknown readiness {m !r} on {task.id}")))
  m)

(defn deps-done? [state ids]
  (all (gfor d ids (in (status state d) DONE))))

(defn mode-ok? [plan state policy task]
  "Task TASK satisfies its readiness mode."
  (setv mode (mode-of task policy)
        known (lfor d task.deps :if (in d plan.tasks) d))
  (cond (= mode "sequential") (deps-done? state known)
        (= mode "parallel") (all (gfor c task.requires (maturity-ok? state policy c)))
        True (and (deps-done? state (lfor d known :if (not (foreign? plan task d)) d))
                  (all (gfor c task.requires :if (or (foreign? plan task c) (not-in c plan.tasks))
                             (maturity-ok? state policy c))))))

(defn chunk-members [plan cid]
  "Members of chunk CID and of every chunk nested in it, transitively."
  (setv c (.get plan.chunks cid))
  (if (is c None)
      []
      (+ (list c.members) (lfor k c.children m (chunk-members plan k) m))))

(defn members-done? [plan state task]
  "An integration or verification task waits for every other member of its chunk and its nested chunks."
  (when (not-in task.kind #("integration" "verification")) (return True))
  (deps-done? state (lfor m (chunk-members plan task.chunk) :if (and (!= m task.id) (in m plan.tasks)) m)))

(defn ready? [plan state policy task]
  (and (in (status state task.id) OPEN)
       (mode-ok? plan state policy task)
       (all (gfor c task.requires :if (foreign? plan task c) (gate-ok? plan state policy c)))
       (members-done? plan state task)))

;; ---------------------------------------------------------------- entry

(defn ready-tasks [plan state]
  "Task ids that may start now, in topological order with ties by id."
  (when (not (isinstance plan Plan))
    (raise (TypeError f"ready-tasks needs a Plan, got {(. (type plan) __name__)}")))
  (setv policy (check-policy (.get state "policy" {})))
  (for [i plan.tasks :if (not-in i (.get state "tasks" {}))]
    (raise (ReadinessError "P401" f"task {i} missing from state")))
  (setv r (graph.topo-order (list plan.tasks) (sorted (set (gfor e plan.edges #(e.src e.dst)))))
        order (+ (get r "order") (sorted (- (set plan.tasks) (set (get r "order"))))))
  (lfor i order :if (ready? plan state policy (get plan.tasks i)) i))
