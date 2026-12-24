(import taskdagger.lint-contract :as lc
        taskdagger.reader [read-text])

(defn bundle-fields-text [text side]
  (lc.bundle-fields (get (read-text text) 0) side))

(defn ordering-steps-text [text]
  (lc.ordering-steps (get (read-text text) 0)))
