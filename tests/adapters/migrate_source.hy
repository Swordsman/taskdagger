"m-contracts-to-source adapter: the migration's two acceptance facts over a suite root."

(import os
        taskdagger.nodes [SList Kw]
        taskdagger.reader [read-file]
        taskdagger.loader [load-suite]
        taskdagger.expand [expanded]
        taskdagger.freeze-assembly [freeze-hash]
        taskdagger.lint-expansion [check-expansion])

(setv FREEZES (os.path.join "records" "freezes.tdg"))

(defn kw-value [node key]
  "The value after :KEY in NODE, else None."
  (setv items (list node))
  (for [i (range 1 (- (len items) 1))]
    (when (and (isinstance (get items i) Kw) (= (str (get items i)) key))
      (return (get items (+ i 1)))))
  None)

(defn recorded-hashes [root]
  "id -> full recipe v2 hash of every (freeze ID :recipe 2 :hash FULL ...) record under ROOT; {} without a record."
  (setv path (os.path.join root FREEZES))
  (if (os.path.isfile path)
      (dfor n (read-file path) :if (and (isinstance n SList) (> (len n) 1) (= (str (get n 0)) "freeze"))
            (str (get n 1)) (str (kw-value n "hash")))
      {}))

(defn expanded-hashes [root]
  "id -> recipe v2 hash of every contract in ROOT's expanded tree (the hash a freeze records)."
  (setv [model _] (load-suite root)
        pair (expanded model))
  (dfor f (. (get pair 0) forms) :if (= f.head "contract")
        f.id (. (freeze-hash model f.id pair) full)))

(defn changed-ids [root]
  "Sorted ids whose recorded hash differs from re-expansion, or that the expansion no longer produces."
  (setv now (expanded-hashes root))
  (sorted (gfor [i h] (.items (recorded-hashes root)) :if (!= (.get now i) h) i)))

(defn check [root]
  "The diagnostics that say a reached source file lies under the expansion dir, M012 for a declared dir (c-tree,
  dc-fix6-A) or L604 for the default one (a half-done move: outputs there cannot be judged, so nothing else is
  reported); otherwise (:changed IDS), the contracts whose recipe v2 hash re-expansion does not reproduce."
  (setv mixed (lfor d (check-expansion root) :if (in d.code #("M012" "L604")) d))
  (if mixed mixed {"changed" (changed-ids root)}))
