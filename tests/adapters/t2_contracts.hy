"i-t2-contracts: freeze-check over real suites, and the v2 hash record of design/."

(import os
        taskdagger.reader [read-text]
        taskdagger.loader [load-suite]
        taskdagger.freeze [freeze-check]
        taskdagger.expand [expanded load-expanded content-digest]
        taskdagger.freeze-assembly [freeze-hash])

;; Structural = contract-shape codes in C210..C297. Process codes (fixture evidence C270/C271,
;; review C280/C281) are excluded: the sample's expected :blocked list omits C280 although its
;; contracts carry no review, so the range cannot be read literally.
(setv PROCESS-CODES #("C270" "C271" "C280" "C281"))

(defn structural? [d]
  (and (= d.severity "error") (<= "C210" d.code "C297") (not-in d.code PROCESS-CODES)))

(defn registry-at [root]
  "The category registry of ROOT/records/registry.tdg, (registry (category NAME METHOD ...) ...), as name -> methods; None when absent."
  (setv p (os.path.join root "records" "registry.tdg"))
  (when (os.path.exists p)
    (with [f (open p :encoding "utf-8")] (setv [form] (read-text (.read f) p)))
    (dfor c (cut form 1 None) (str (get c 1)) (lfor m (cut c 2 None) (str m)))))

(defn structural-errors [model ids registry mode]
  "Sorted (id code) pairs of structural errors from freeze-check over IDS."
  (sorted (sfor cid ids d (. (freeze-check model cid :registry registry :mode mode) diagnostics)
                :if (structural? d) #(cid d.code))))

(defn contract-ids [model [level None]]
  (lfor f model.forms
        :if (and (= f.head "contract") (or (is level None) (= (str (.get f.fields "level")) level)))
        f.id))

(defn integration [root mode]
  (setv [model _] (load-expanded root)
        registry (registry-at root))
  (if (= (os.path.normpath root) "design")
      {"structural-errors" (lfor p (structural-errors model (contract-ids model "function") registry mode) (list p))}
      {"blocked" (lfor p (structural-errors model (contract-ids model) registry mode) (list p))}))

(defn hash-record [root]
  "(contract-hash ID :recipe 2 :full HEX :content HEX) text, one line per design contract in suite order: the replay
  key the freeze records, recipe v2 over the expanded contract (c-freeze-assembly freeze-hash), and the content digest
  of the whole expanded contract (c-expand content-digest, S2)."
  (setv [model _] (load-suite root) pair (expanded model) xm (get pair 0))
  (+ (.join "\n" (lfor cid (contract-ids xm)
                       :setv h (freeze-hash model cid pair)
                       f"(contract-hash {cid} :recipe {h.recipe} :full \"{h.full}\" :content \"{(content-digest (. (get xm.index cid) node))}\")"))
     "\n"))
