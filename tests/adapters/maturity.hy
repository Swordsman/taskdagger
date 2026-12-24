(import taskdagger.maturity :as mt
        taskdagger.fixtures [Evidence]
        taskdagger.hashing [hash-v2]
        taskdagger.loader [load-texts]
        taskdagger.writer [write-canonical]
        tests.adapters.hashing [subset-of BASE VARIANTS HEADER])

(defn promote-sample [current via [oks None] [rationale None] [by None]]
  (setv ev (when (is-not oks None) (lfor ok oks (Evidence "c-o" "f" ok "" None "2026-01-01T00:00:00Z"))))
  (mt.promote current "c-o" via ev rationale by))

(defn is-stale-case [case]
  (setv recorded (. (hash-v2 (subset-of BASE)) full))
  (cond (= case "same") (mt.is-stale recorded (subset-of BASE))
        (= case "invariant-change") (mt.is-stale recorded (subset-of (get VARIANTS "invariant-change")))
        True (mt.is-stale (cut recorded 0 16) (subset-of BASE))))

(defn skeleton-text [source name source-file commit at]
  (write-canonical (mt.extract-skeleton source name source-file commit at)))

(defn retire-seam-text [text id into reason]
  (write-canonical (mt.retire-seam (get (load-texts {"s.tdg" (+ HEADER text)}) 0) id into reason)))
