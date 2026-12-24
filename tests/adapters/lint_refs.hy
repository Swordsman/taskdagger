(import taskdagger.lint-refs :as lr
        taskdagger.loader [load-texts])

(defn ref-edges-text [[text None] [raw None]]
  (if (is text None)
      (lr.ref-edges raw)
      (lfor e (lr.ref-edges (get (load-texts {"s.tdg" text}) 0)) (list e))))
