(import taskdagger.loader :as l
        taskdagger.reader [read-text])

(defn texts-dict [texts]
  "Flat list name text name text ... as a dict; TypeError for odd length."
  (when (% (len texts) 2)
    (raise (TypeError "texts must be a flat list of name text pairs")))
  (dfor i (range 0 (len texts) 2) (get texts i) (get texts (+ i 1))))

(defn load-codes [root]
  (get (l.load-suite root) 1))

(defn load-texts-codes [texts]
  (get (l.load-texts (texts-dict texts)) 1))

(defn load-forms-codes [[texts None] [raw None]]
  (if (is texts None)
      (get (l.load-forms raw) 1)
      (get (l.load-forms (dfor [n t] (.items (texts-dict texts)) n (read-text t n))) 1)))
