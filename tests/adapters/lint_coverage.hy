(import taskdagger.lint-coverage :as lc
        taskdagger.loader [load-texts])

(defn missing-kinds-text [[text None] [raw None]]
  (lc.missing-kinds (if (is text None) raw (get (load-texts {"s.tdg" text}) 0))))
