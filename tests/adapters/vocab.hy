(import taskdagger.vocab :as v
        taskdagger.reader [read-text])

(defn vocab-summary [[paths None]]
  "Key facts of load-vocab(PATHS)."
  (setv voc (v.load-vocab paths))
  {"has-contract" (in "contract" voc.forms)
   "has-why" (in "why" voc.forms)
   "verbs-include-checks" (in "checks" voc.gloss-verbs)})

(defn check-form-text [text]
  "check-form of TEXT's first node against the shipped vocab."
  (v.check-form (v.load-vocab) (get (read-text text) 0)))

(defn check-value-text [type text]
  "check-value of TEXT's first node against TYPE (vocab type text), path 'v'."
  (setv t (get (read-text type) 0))
  (v.check-value (v.load-vocab) (v.parse-type t "<fixture>") (get (read-text text) 0) "v"))
