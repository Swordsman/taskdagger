(import ast
        taskdagger.nodes [Str Sym Kw Code]
        taskdagger.reader [read-text]
        taskdagger.writer :as w)

(defn canonical-of-text [[text None] [codepoint None] [sym None] [kw None] [code None]]
  "write-canonical of the single form in TEXT, a Str holding CODEPOINT, or a Sym or Kw built with that text."
  (w.write-canonical (cond (is-not code None) (Code None code)
                           (is-not sym None) (Sym sym)
                           (is-not kw None) (Kw kw)
                           (is-not codepoint None) (Str (chr codepoint))
                           True (get (read-text text) 0))))

(defn digest-of-text [[text None] [py None]]
  "digest of TEXT's form, 'SAME-AS (a b)' when it equals that of (a b); or digest of a Python literal."
  (when (is-not py None)
    (return (w.digest (ast.literal-eval py))))
  (setv d (w.digest (get (read-text text) 0)))
  (if (and (!= text "(a b)") (= d (w.digest (get (read-text "(a b)") 0))))
      "SAME-AS (a b)"
      d))

(defn digest-forms-of-text [[text None] [py None]]
  "digest-forms of TEXT; 'DIFFERS-FROM (b) (a)' when it differs from that text's digest."
  (when (is-not py None)
    (return (w.digest-forms (ast.literal-eval py))))
  (setv d (w.digest-forms (read-text text)))
  (if (and (= text "(a) (b)") (!= d (w.digest-forms (read-text "(b) (a)"))))
      "DIFFERS-FROM (b) (a)"
      d))

(defn pretty-roundtrip [text [width 100]]
  "Whether write-pretty of TEXT reads back to the same nodes."
  (setv nodes (read-text text))
  (= (read-text (w.write-pretty nodes width)) nodes))

(defn source-of-text [[text None] [code None]]
  "write-source of the single form in TEXT, or of a list (wrap CODE) whose second item is Code holding Hy's read of CODE with CODE's own layout."
  (import hy)
  (w.write-source (if (is-not code None)
                      (do (import taskdagger.nodes [SList]) (SList [(Sym "wrap") (Code (hy.read code) code)]))
                      (get (read-text text) 0))))
