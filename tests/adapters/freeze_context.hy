(import taskdagger.freeze-context :as fc
        taskdagger.fixtures [Evidence]
        taskdagger.loader [load-texts])

(defn evidence-of [cid oks]
  "Evidence items for CID from a flat (label ok ...) list; anything else passes through."
  (if (and (isinstance oks list) (not (isinstance oks str)))
      (lfor i (range 0 (len oks) 2) (Evidence cid (str (get oks i)) (get oks (+ i 1)) "" None "2026-01-01T00:00:00Z"))
      oks))

(defn freeze-check-text [check id text [registry None] [evidence-oks None]]
  (setv model (get (load-texts {"s.tdg" text}) 0))
  (cond (= check "check-abc") (fc.check-abc model id registry)
        (= check "check-satisfiable") (fc.check-satisfiable model id (evidence-of id evidence-oks))
        True ((getattr fc (hy.mangle check)) model id)))
