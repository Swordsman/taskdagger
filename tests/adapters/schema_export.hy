(import taskdagger.schema-export :as se
        taskdagger.writer [write-canonical]
        taskdagger.reader [read-text]
        taskdagger.vocab [load-vocab])

(setv MINI ["tests/data/t4/mini-vocab.tdg"])

(defn schema-of-vocab [[paths None] [head None] [vocab None]]
  "Canonical text of the form-schema named HEAD, or the sorted heads; :vocab goes straight to export-schema."
  (when (is-not vocab None) (return (se.export-schema vocab)))
  (setv s (se.export-schema (load-vocab paths))
        forms (lfor n s :if (and (isinstance n list) n (= (get n 0) "form-schema")) n))
  (if (is head None)
      (lfor n forms (str (get n 1)))
      (write-canonical (next (gfor n forms :if (= (str (get n 1)) (str head)) n)))))

(defn validate-mini [text [schema None]]
  (se.validate-form (if (is None schema) (se.export-schema (load-vocab MINI)) schema)
                    (get (read-text text) 0)))
