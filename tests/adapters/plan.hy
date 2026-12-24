(import taskdagger.plan :as pl
        taskdagger.expand [load-expanded]
        taskdagger.nodes [Sym])

(defn derived [root]
  (pl.derive-plan (get (load-expanded root) 0)))

(defn plan-summary [[root None] [model None]]
  (setv [plan diags] (if (is-not root None) (derived root) (pl.derive-plan model)))
  {"chunks" (sorted plan.chunks)
   "deferred" (list plan.deferred)
   "diagnostics" (lfor d diags d.code)
   "edges" (lfor e plan.edges [e.src e.dst (Sym e.kind)])
   "tasks" (sorted plan.tasks)
   "tiers" (list plan.tiers)})

(defn plan-critical-path [root]
  (pl.critical-path (get (derived root) 0)))

(defn plan-data-head [[root None] [plan None]]
  (setv p (if (is-not root None) (get (derived root) 0) plan)
        data (pl.plan-to-data p))
  [(get data 0) (sorted p.tasks)])
