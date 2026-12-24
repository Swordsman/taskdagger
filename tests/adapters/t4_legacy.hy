"i-t4-legacy: round trips of real legacy files, hash encoding agreement, and the Dragonglass freeze regression."

(import json
        taskdagger.reader [read-text]
        taskdagger.writer [write-canonical]
        taskdagger.loader [load-texts load-forms]
        taskdagger.aliases [normalise]
        taskdagger.bridge [json-to-tree tree-to-json contract-to-form canonical-json legacy-object?]
        taskdagger.migrate [migrate-to-json]
        taskdagger.hashing [hash-input-from-json hash-input-from-form hash-v2]
        taskdagger.nodes [SList Sym Str Kw]
        taskdagger.freeze-fields :as ff
        taskdagger.freeze-context :as fc)

;; Process codes (fixture evidence C270/C271, review C280/C281) are not structural; excluded as in i-t2-contracts.
(setv PROCESS-CODES #("C270" "C271" "C280" "C281"))

(defn read-json [path] (with [f (open path :encoding "utf-8")] (json.load f)))

(defn errors [diags] (lfor d diags :if (= d.severity "error") d))

(defn roundtrip? [dag]
  "json-to-tree -> canonical .tdg text -> read-text and load-texts -> tree-to-json equals DAG, with no load errors."
  (setv [forms _] (json-to-tree dag)
        text (.join "\n" (map write-canonical forms)))
  (read-text text "bridge.tdg")
  (setv [model diags] (load-texts {"bridge.tdg" text}))
  (and (not (errors diags)) (= (canonical-json (tree-to-json model)) (canonical-json dag))))

(defn hash-pair? [dag]
  "Every contract hashes the same from JSON (via contract-to-form) and from its loaded bridge form."
  (all (gfor c (.get dag "contracts" [])
             :setv node (get (contract-to-form c) 0)
             :setv model (get (load-forms {"<json>" [node]}) 0)
             :setv from-form (hash-input-from-form model (get model.index (get c "id")))
             :setv from-json (hash-input-from-json c contract-to-form)
             (and (= from-json from-form) (= (hash-v2 from-json) (hash-v2 from-form))))))

(setv SUITE-HEADER (SList [(Sym "suite") (Sym "dragonglass") (Kw "title") (Str "Dragonglass frozen contracts")
                           (Kw "version") (Str "legacy") (Kw "status") (Sym "draft")]))

(setv FREEZE-CHECKS [ff.check-preconditions (fn [m c] (ff.check-fixture-form m c legacy-object?)) ff.check-cross-ref ff.check-field-backing
                     ff.check-filter ff.check-ports fc.check-libraries fc.check-conventions fc.check-review
                     (fn [m c] (fc.check-abc m c None)) (fn [m c] (fc.check-satisfiable m c None))])

(defn structural? [d]
  (and (= d.severity "error") (<= "C210" d.code "C297") (not-in d.code PROCESS-CODES)))

(defn freeze-false-rejects [contracts]
  "Structural error codes from every freeze check over the contracts, imported via contract-to-form."
  (setv nodes (lfor c contracts (get (contract-to-form c) 0))
        model (get (load-forms {"dragonglass.tdg" (+ [SUITE-HEADER] nodes)}) 0))
  (lfor f model.forms :if (and (= f.head "contract") (is f.parent None))
        check FREEZE-CHECKS  d (check model f) :if (structural? d) d.code))

(setv CHECKS
  {"roundtrip" (fn [p] (roundtrip? (read-json p)))
   "normalised-roundtrip" (fn [p] (roundtrip? (get (normalise (read-json p)) 0)))
   "migrate-roundtrip" (fn [p] (roundtrip? (get (migrate-to-json (read-json p)) 0)))
   "hash-pair" (fn [p] (hash-pair? (read-json p)))
   "freeze-no-false-reject" (fn [p] (freeze-false-rejects (read-json p)))})

(defn integration [check path] ((get CHECKS check) path))
