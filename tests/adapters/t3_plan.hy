(import taskdagger.expand [load-expanded]
        taskdagger.plan [derive-plan]
        taskdagger.plan_check [check-plan])

(defn integration [root]
  "check-plan errors for the suite under ROOT, run on real files."
  (setv model (get (load-expanded root) 0)
        plan (get (derive-plan model) 0))
  (lfor d (check-plan model plan) :if (= d.severity "error") d))
