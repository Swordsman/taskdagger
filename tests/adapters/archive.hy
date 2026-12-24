(import os
        tempfile
        taskdagger.archive :as ar
        taskdagger.fixtures [Evidence]
        taskdagger.expand [load-expanded]
        taskdagger.plan [derive-plan]
        taskdagger.writer [write-canonical]
        taskdagger.nodes [Kw Str SList])

(setv SUITE "tests/data/t3/archive/suite" AT "2026-01-01T00:00:00Z")

(defn model [[root SUITE]] (get (load-expanded root) 0))

(defn make-evidence [id oks]
  (lfor [i ok] (enumerate oks) (Evidence id f"fx{i}" ok "" None AT)))

(defn save-all [archive m ids [conventions #("cv-a")]]
  (lfor i ids (ar.archive-save archive m i (make-evidence i [True]) conventions :now AT)))

(defn archive-save-files [id evidence [force False] [executor-authored False] [evidence-contract None]]
  (setv m (model) ev (make-evidence (or evidence-contract id) evidence))
  (with [tmp (tempfile.TemporaryDirectory)]
    (setv a (os.path.join tmp "arch")
          s (ar.archive-save a m id ev :force force :executor-authored executor-authored :now AT))
    {"files" (sorted (os.listdir (os.path.join a s)))
     "indexed" (in s (ar.current-index a))}))

(defn archive-lookup-verdict [saved probe [conventions #("cv-a")]]
  (setv m (model))
  (with [tmp (tempfile.TemporaryDirectory)]
    (save-all tmp m saved)
    (. (ar.archive-lookup tmp m probe conventions) verdict)))

(defn archive-list-ids [[saved #()] [archive None]]
  (when (is-not archive None) (return (ar.archive-list archive)))
  (with [tmp (tempfile.TemporaryDirectory)]
    (save-all tmp (model) saved)
    (lfor e (ar.archive-list tmp) (get e "id"))))

(defn archive-info-id [saved [hash None]]
  (with [tmp (tempfile.TemporaryDirectory)]
    (setv shorts (save-all tmp (model) saved) info (ar.archive-info tmp (or hash (get shorts 0))))
    (dfor k ["executor-authored" "hash-recipe-version" "id"] k (get info k))))

(defn archive-reindex-check [[saved #()] [archive None]]
  (when (is-not archive None) (return (ar.archive-reindex archive)))
  (setv m (model))
  (with [tmp (tempfile.TemporaryDirectory)]
    (save-all tmp m saved)
    (os.remove (os.path.join tmp "index.tdg"))
    {"count" (ar.archive-reindex tmp) "verdict" (. (ar.archive-lookup tmp m "f-add" #("cv-a")) verdict)}))

(defn apply-tamper [tmp m shorts how]
  (setv by-id (dict (zip ["f-add" "f-sub"] shorts)))
  (cond (= how "edit-f-add")
        (do (setv node (SList (list (. (get m.index "f-add") node))))
            (for [[i x] (enumerate node)]
              (when (= x (Kw "interface"))
                (setv iface (SList (list (get node (+ i 1)))))
                (for [[j y] (enumerate iface)]
                  (when (= y (Kw "invariants"))
                    (setv (get iface (+ j 1)) (SList (+ (list (get iface (+ j 1))) [(Str "x")])))))
                (setv (get node (+ i 1)) iface)))
            (with [f (open (os.path.join tmp (get by-id "f-add") "contract.tdg") "w" :encoding "utf-8")]
              (.write f (+ (write-canonical node) "\n"))))
        (= how "drop-f-sub") (os.remove (os.path.join tmp (get by-id "f-sub") "entry.tdg"))))

(defn archive-verify [[saved #()] [tamper None] [archive None]]
  (when (is-not archive None) (return (ar.verify-hashes archive)))
  (setv m (model))
  (with [tmp (tempfile.TemporaryDirectory)]
    (setv shorts (save-all tmp m saved))
    (apply-tamper tmp m shorts tamper)
    (ar.verify-hashes tmp)))

(defn archive-replay-report [saved [plan "abc"]]
  (setv m (model "tests/data/t3/exec/abc") p (if (is plan None) None (get (derive-plan m) 0)))
  (with [tmp (tempfile.TemporaryDirectory)]
    (save-all tmp m saved #())
    (ar.replay-report tmp m p)))
