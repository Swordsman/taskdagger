;; c-commands-common fixture adapters.
(import taskdagger.commands.common [Ctx check-env load-model])

(defn env-keys [env]
  "(:keys K): the sorted keys of check-env's result."
  {"keys" (sorted (check-env env))})

(defn model-contracts [root [dag None]]
  "(:contracts SORTED-IDS :codes CODES) of load-model on a context for ROOT (and legacy DAG when given)."
  (setv [m diags] (load-model (Ctx root dag #() False {})))
  {"contracts" (sorted (gfor f m.forms :if (= f.head "contract") f.id))
   "codes" (lfor d diags d.code)})
