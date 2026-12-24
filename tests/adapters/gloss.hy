(import taskdagger.gloss :as g
        taskdagger.reader [read-text]
        taskdagger.vocab [load-vocab])

(defn gloss-of-text [gloss subject [terms None]]
  (g.render-gloss (get (read-text gloss) 0) subject terms))

(defn check-gloss-table [[drop None] [table None]]
  (setv vocab (load-vocab))
  (cond (is-not table None) (g.check-table vocab table)
        (is-not drop None) (g.check-table vocab (dfor [k v] (.items (g.shipped-table)) :if (!= k drop) k v))
        True (g.check-table vocab)))
