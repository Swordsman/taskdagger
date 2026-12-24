(import hy
        taskdagger.nodes [SList]
        taskdagger.freeze-fields :as ff
        taskdagger.loader [load-texts])

(defn bridge-stand-in [node]
  "Test stand-in for the legacy bridge's legacy-object?: a (json TEXT) whose TEXT starts with an open brace."
  (and (isinstance node SList) (= (len node) 2) (= (str (get node 0)) "json") (.startswith (.lstrip (str (get node 1))) "{")))

(defn freeze-check-text [check id text [legacy False]]
  (setv model (get (load-texts {"s.tdg" text}) 0) f (getattr ff (hy.mangle check)))
  (if legacy (f model id bridge-stand-in) (f model id)))
