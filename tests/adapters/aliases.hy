(import json :as js
        taskdagger.aliases :as al)

(defn canonical-json [v] (js.dumps v :sort-keys True :separators #("," ":") :ensure-ascii False))

(defn normalise-json [json [allow-conflict False]]
  (setv [out diags] (al.normalise (js.loads json) allow-conflict))
  {"diagnostics" diags "json" (canonical-json out)})

(defn schema-check-summary [[path None] [json None] [allow-conflict False]]
  (setv dag (if (is path None) (js.loads json) (with [f (open path :encoding "utf-8")] (js.load f)))
        r (al.schema-check dag allow-conflict)
        out {"conflicts" r.conflicts "contract-ready" (list r.contract-ready)
             "tasks" r.tasks "with-contract-ids" (list r.with-contract-ids)})
  (when (is-not json None)
    (setv (get out "mapped") (lfor [k n] (sorted (.items r.mapped)) x #(k n) x)))
  out)

(defn check-contract-json-text [json] (al.check-contract-json (js.loads json)))
