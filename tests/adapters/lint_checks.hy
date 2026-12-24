"c-lint-checks fixture adapter."
(import tests.adapters.lint-common [texts-dict]
        taskdagger.loader [load-texts]
        taskdagger.lint-checks [check])

(defn check-codes [[texts None] [raw None]]
  "Diagnostics of lint-checks check over the model TEXTS load to; RAW, when given, goes straight to check."
  (if (is-not raw None)
      (check raw)
      (check (get (load-texts (texts-dict texts)) 0))))
