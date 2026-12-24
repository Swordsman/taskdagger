(import taskdagger.lint :as l
        taskdagger.loader [load-texts])

(defn run [rules texts]
  (setv [model load] (load-texts (dfor i (range 0 (len texts) 2) (get texts i) (get texts (+ i 1)))))
  (l.lint model :rules (if (is rules None) None (tuple (map str rules))) :load-diagnostics load))

(defn lint-codes [texts [rules None]]
  (get (run rules texts) 1))

(defn lint-report [texts [rules None]]
  (get (run rules texts) 0))
