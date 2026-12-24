(import json :as js
        taskdagger.migrate :as mg)

(defn load-input [path json]
  (if (is path None) (js.loads json) (with [f (open path :encoding "utf-8")] (js.load f))))

(defn migrate-report [[path None] [json None]]
  (setv [_ report diags] (mg.migrate-to-json (load-input path json)))
  (if (is path None) diags report))

(defn migrate-heads [[path None] [json None]]
  (setv [forms _ _] (mg.migrate-tdag (load-input path json)))
  (lfor f forms [(str (get f 0)) (str (get f 1))]))
