(import taskdagger.lint-layers :as ll
        taskdagger.loader [load-texts])

(defn model-of [text] (get (load-texts {"s.tdg" text}) 0))

(defn unmet-whys-text [[text None] [raw None]]
  (ll.unmet-whys (if (is text None) raw (model-of text))))

(defn phase-of-text [id text]
  (ll.phase-of (model-of text) id))
