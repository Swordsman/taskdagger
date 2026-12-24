(import taskdagger.tree :as t)

(defn root-summary [root]
  (setv [info diags] (t.read-root root))
  {"codes" (lfor d diags d.code)
   "contains" (if info (list info.contains) None)
   "records" (if info info.records-dir None)})

(defn reached [[root None] [raw None]]
  (if (is root None)
      (t.reached-files raw)
      (t.reached-files (get (t.read-root root) 0))))

(defn orphan-codes [root]
  (t.orphans root (get (t.read-root root) 0)))

(defn reader-of-root [root]
  "The Root's :reader for ROOT."
  (. (get (t.read-root root) 0) reader))

(defn freeze-summary [root]
  "(:ids SORTED-IDS :broken SORTED-IDS :codes CODES) of c-tree freeze-record over ROOT."
  (setv [rec diags] (t.freeze-record root))
  {"ids" (sorted rec) "broken" (sorted (gfor [k v] (.items rec) :if (in "broken" v) k)) "codes" (lfor d diags d.code)})
