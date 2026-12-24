(import os
        tempfile
        taskdagger.aar :as aar)

(setv CLOCK "2026-12-22T00:00:00Z")

(defn pairs->dict [items]
  (dfor i (range 0 (len items) 2) (str (get items i)) (str (get items (+ i 1)))))

(defn validate-pairs [[texts None] [raw None]]
  (aar.validate-aar (if (is-not raw None) raw (pairs->dict texts))))

(defn scaffold-aar-check [types]
  (lfor t types (sorted (sfor d (aar.validate-aar {"x1.tdg" (aar.scaffold-aar (str t) "x1" "cli" :now CLOCK)}) d.code))))

(defn file-aar-tmp [text now]
  (with [tmp (tempfile.TemporaryDirectory)]
    (aar.file-aar tmp (str text) :now (str now))))

(defn compile-pairs [texts]
  (aar.compile-findings (pairs->dict texts)))

(defn run-checks-sample [root]
  (setv checks (aar.compile-findings
                 {"f.tdg" "(finding fd1 :text \"placeholder\" :shape \"p\" :detector \"TODO|FIXME\" :severity error)"}))
  (aar.run-checks checks (str root)))
