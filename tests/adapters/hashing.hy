(import hashlib
        json :as js
        taskdagger.hashing :as h
        taskdagger.diag [Diagnostic]
        taskdagger.loader [load-texts]
        taskdagger.reader [read-text]
        taskdagger.writer [write-canonical])

(setv HEADER "(suite s :title \"t\" :version \"1\" :status draft) "
      ;; the expected canonical text of f-hash-input-from-form "canonical subset", written out literally
      BASE-CANONICAL "(hash-subset :fixtures ((:expected-error (\"ValueError\" \"Z1\") :input (:x 0)) (:expected-output 2 :input (:x 1))) :invariants (\"a\" \"b\") :side-effects (\"reads-files\") :signature \"f(x) -> int\")"
      BASE "(contract c-a :level function :maturity provisional :interface (interface :signature \"f(x) -> int\" :invariants (\"b\" \"a\") :side-effects (reads-files)) :fixtures ((fixture \"l\" :input (:x 1) :expected-output 2 :notes \"n\") (fixture \"e\" :input (:x 0) :expected-error (ValueError \"Z1\"))))")

(defn subset-of [text [cid "c-a"]]
  (setv model (get (load-texts {"s.tdg" (+ HEADER text)}) 0))
  (h.hash-input-from-form model (get model.index cid)))

(defn subset-text-from-tdg [text] (write-canonical (h.subset-node (subset-of text))))

(defn subset-text-from-json [json [tdg None] [to-form-error False]]
  (defn to-form [d]
    (if to-form-error
        #(None [(Diagnostic "B001" "error" "test conversion failure")])
        #((get (read-text tdg) 0) [])))
  (write-canonical (h.subset-node (h.hash-input-from-json (js.loads json) to-form))))

(setv VARIANTS
  {"same-contract" BASE
   "label-only-change" (.replace (.replace BASE "(fixture \"l\"" "(fixture \"m\"") ":notes \"n\"" ":notes \"other\"")
   "invariant-change" (.replace BASE "(\"b\" \"a\")" "(\"c\" \"a\")")})

(defn hash-v2-compare [case]
  (cond (= case "raw-dict") (h.hash-v2 {"signature" "f"})
        (= case "canonical-text")
        (do (setv r (h.hash-v2 (subset-of BASE)))
            {"equal" (= r.full (.hexdigest (hashlib.sha256 (.encode BASE-CANONICAL "utf-8")))) "recipe" r.recipe "short-len" (len r.short)})
        True
      (do (setv a (h.hash-v2 (subset-of BASE)) b (h.hash-v2 (subset-of (get VARIANTS case))))
          {"equal" (= a.full b.full) "recipe" b.recipe "short-len" (len b.short)})))

(defn signature-hash-json [recipe [json None] [case None]]
  (if (= case "v2-invariants-only")
      {"equal" (= (. (h.signature-hash (subset-of BASE) recipe) full)
                  (. (h.signature-hash (subset-of (get VARIANTS "invariant-change")) recipe) full))}
      (h.signature-hash (js.loads json) recipe)))
