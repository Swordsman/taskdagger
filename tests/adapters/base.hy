(import taskdagger.base :as b
        taskdagger.loader [load-texts]
        taskdagger.reader [read-text]
        taskdagger.diag [Diagnostic])

(defn env-summary [[macros None]]
  (setv table (if macros (dfor n macros n (get (read-text f"(macro {n} () :doc \"t\" 1)") 0)) None)
        names (.names (b.base-env table)))
  (dfor k ["contract" "cite" "check" "macro" "form-of"] f"has-{k}" (in k names)))

(defn fake-effects [files no-matcher]
  (setv store (dfor [n t] (or files []) (str n) (str t))
        effects {"read-file" (fn [p] (get store p))})
  (when (not no-matcher)
    (setv (get effects "match-quote") (fn [text q] (if (in q text) "ok" "mismatch"))))
  effects)

(defn as-data [v]
  (if (isinstance v b.Verdict) {"verdict" v.verdict} v))

(defn eval-text [text [macros-text None] [files None] [no-matcher False]]
  (setv env (b.base-env :effects (fake-effects files no-matcher)))
  (for [n (if macros-text (read-text macros-text) [])]
    (b.eval-form n env))
  (as-data (b.eval-form (get (read-text text) -1) env)))

(defn check-text [tree check]
  (setv result (b.run-check (get (read-text check) 0) (get (load-texts {"s.tdg" tree}) 0) (b.base-env)))
  (if (isinstance result Diagnostic) [result] result))
