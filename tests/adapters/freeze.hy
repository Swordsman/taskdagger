(import taskdagger.freeze :as fz
        taskdagger.diag [Diagnostic]
        taskdagger.loader [load-texts])

(setv HEADER "(suite s :title \"t\" :version \"1\" :status draft) ")

(defn triples [diags]
  (lfor [c s subj] diags (Diagnostic (str c) (str s) "test" :subject (str subj))))

(defn apply-mode-codes [mode diags] (fz.apply-mode (triples diags) mode))

(defn freeze-report-text [id mode text]
  (setv r (fz.freeze-check (get (load-texts {"s.tdg" (+ HEADER text)}) 0) id :mode mode))
  {"ok" r.ok "codes" (sorted (sfor d r.diagnostics d.code)) "hashed" (is-not r.hash None)})

(defn explain-triples [diags] (fz.explain (triples diags)))
