(import taskdagger.plan_check [check-plan]
        taskdagger.plan [derive-plan]
        taskdagger.expand [load-expanded])

(defn check-plan-codes [root [plan None]]
  (setv model (get (load-expanded root) 0)
        p (if (is plan None) (get (derive-plan model) 0) plan))
  (check-plan model p))
