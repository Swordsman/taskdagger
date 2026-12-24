(import taskdagger.freeze-assembly :as fa
        taskdagger.loader [load-texts])

(setv HEADER "(suite s :title \"t\" :version \"1\" :status draft) ")

(defn model-of [text]
  (when (is-not text None) (get (load-texts {"s.tdg" (+ HEADER text)}) 0)))

(defn assembly-codes [text] (fa.check-assembly (model-of text)))

(defn mock-table-text [id text] (fa.mock-table (model-of text) id))
