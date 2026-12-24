(import json :as js
        taskdagger.bridge :as br
        taskdagger.loader [load-texts]
        taskdagger.expand [load-expanded]
        taskdagger.reader [read-text]
        taskdagger.writer [write-canonical]
        taskdagger.hashing [hash-input-from-form hash-v2])

(defn forms-text [forms] (.join "\n" (map write-canonical forms)))

(defn head-id [f] [(str (get f 0)) (str (get f 1))])

(defn bridge-heads [json [form None]]
  (setv [forms diags] (br.json-to-tree (js.loads json)))
  (if (is form None)
      {"diagnostics" diags "forms" (lfor f forms (head-id f))}
      (write-canonical (next (gfor f forms :if (= (str (get f 1)) form) f)))))

(defn bridge-contract-form [json]
  (setv [node diags] (br.contract-to-form (js.loads json)))
  {"diagnostics" diags "form" (write-canonical node)})

(defn native-roundtrip [suite]
  "(:same-hash B :lost L): tree-to-json of the expanded SUITE, then json-to-tree; B true when every contract's replay
  key (hash-v2) is unchanged, L the sorted 'ID FIELD' of every field of a contract (and of its interface and task) that
  did not come back."
  (setv [m _] (load-expanded suite)
        [forms _] (br.json-to-tree (js.loads (br.canonical-json (br.tree-to-json m))))
        [back _] (load-texts {"bridge.tdg" (forms-text forms)})
        same True lost [])
  (for [f m.forms :if (= f.head "contract")]
    (setv g (.get back.index f.id))
    (when (is g None) (.append lost f"{f.id} *") (continue))
    (setv same (and same (= (. (hash-v2 (hash-input-from-form m f)) full) (. (hash-v2 (hash-input-from-form back g)) full))))
    (for [k f.fields :if (and (!= k "meta") (not-in k g.fields))] (.append lost f"{f.id} {k}"))
    (for [sub #("interface" "task") :if (and (in sub f.fields) (in sub g.fields))]
      (setv have (br.sub-plist (get g.fields sub)))
      (for [k (br.sub-plist (get f.fields sub)) :if (not-in k have)] (.append lost f"{f.id} {sub}.{k}"))))
  {"same-hash" same "lost" (sorted lost)})

(defn bridge-roundtrip [[json None] [suite None] [pick None] [native False]]
  (when native (return (native-roundtrip suite)))
  (if (is-not json None)
      (do (setv d (js.loads json)
                [forms _] (br.json-to-tree d)
                [model _] (load-texts {"bridge.tdg" (forms-text forms)}))
          (= (br.canonical-json (br.tree-to-json model)) (br.canonical-json d)))
      (do (setv out (br.tree-to-json (get (load-expanded suite) 0)))
          (br.canonical-json (if (is pick None) out (get out pick))))))

(defn load-json-codes [path]
  (setv [forms diags] (br.load-json-forms path)
        [_ ldiags] (load-texts {"bridge.tdg" (forms-text forms)}))
  (lfor d (+ diags ldiags) :if (= d.severity "error") d.code))

(defn legacy-object-of [[text None] #** kw]
  "With :raw the value goes straight in (nil included); else the one node of :text."
  (if (in "raw" kw) (br.legacy-object? (get kw "raw")) (br.legacy-object? (get (read-text text) 0))))

(defn read-json-summary [path]
  "Sorted top-level keys of read-json's dict and the length of its tasks."
  (setv d (br.read-json path))
  {"keys" (sorted d) "tasks" (len (.get d "tasks" []))})
