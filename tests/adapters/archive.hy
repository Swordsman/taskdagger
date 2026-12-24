(import os
        tempfile
        taskdagger.archive :as ar
        taskdagger.fixtures [Evidence]
        taskdagger.expand [load-expanded]
        taskdagger.loader [load-texts]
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


(setv ARCHIVE-CANDIDATE "tests.adapters.fixtures:add2"
      REQUEST-HEADER "(suite s :title \"archive fulfillment\" :version \"1\" :status draft)\n")

(defn request-model [id [expected 3] [fixture-file False]]
  (setv fixtures (if fixture-file
                     "((fixture-file \"request-tests.tdg\"))"
                     f"((fixture \"adds\" :input (:a 1 :b 2) :expected-output {expected}))")
        text (+ REQUEST-HEADER
                f"(contract {id} :level function :maturity provisional "
                f":interface (interface :description \"Request {id}\" "
                ":signature \"add(a: int, b: int) -> int\" :side-effects (none) "
                ":entry \"worker.generated:fulfill\") "
                f":fixtures {fixtures})")
        [m diagnostics] (load-texts {"suite.tdg" text}))
  (assert (not diagnostics) (str diagnostics))
  m)

(defn worker-for [calls]
  (fn [id]
    (.append calls id)
    ARCHIVE-CANDIDATE))

(defn archive-fulfill-scenario [scenario]
  (with [tmp (tempfile.TemporaryDirectory)]
    (setv archive (os.path.join tmp "archive"))
    (cond
      (= scenario "initial")
      (do
        (setv calls [] result (ar.archive-fulfill archive (request-model "c-original") "c-original"
                                                  (worker-for calls) :now AT))
        {"status" result.status "worker-calls" (len calls)})

      (= scenario "adopt")
      (do
        (ar.archive-fulfill archive (request-model "c-original") "c-original" (worker-for []) :now AT)
        (setv calls [] result (ar.archive-fulfill archive (request-model "c-new") "c-new"
                                                  (worker-for calls) :now AT)
              rows (ar.archive-adoptions archive "c-new"))
        {"status" result.status "worker-calls" (len calls) "records" (len rows)
         "entry-id" (get (ar.archive-info archive result.short-hash) "id")})

      (= scenario "adoption-exact")
      (do
        (ar.archive-fulfill archive (request-model "c-original") "c-original" (worker-for []) :now AT)
        (ar.archive-fulfill archive (request-model "c-new") "c-new" (worker-for []) :now AT)
        (setv calls [] result (ar.archive-fulfill archive (request-model "c-new") "c-new"
                                                  (worker-for calls) :now AT))
        {"status" result.status "worker-calls" (len calls)})

      (= scenario "strict")
      (do
        (ar.archive-fulfill archive (request-model "c-original") "c-original" (worker-for []) :now AT)
        (setv calls [] result (ar.archive-fulfill archive (request-model "c-strict" 4) "c-strict"
                                                  (worker-for calls) :now AT))
        {"status" result.status "worker-calls" (len calls) "entries" (len (ar.archive-list archive))
         "adoptions" (len (ar.archive-adoptions archive "c-strict"))
         "verdict" (. (ar.archive-lookup archive (request-model "c-strict" 4) "c-strict") verdict)})

      (= scenario "worker-mutation")
      (do
        (setv previous (os.getcwd))
        (os.chdir tmp)
        (try
          (do
            (with [f (open "request-tests.tdg" "w" :encoding "utf-8")]
              (.write f "(fixture \"original\" :input (:a 1 :b 2) :expected-output 3)\n"))
            (setv calls [])
            (defn mutating-worker [id]
              (.append calls id)
              (with [f (open "request-tests.tdg" "w" :encoding "utf-8")]
                (.write f "(fixture \"altered\" :input (:a 1 :b 2) :expected-output 4)\n"))
              ARCHIVE-CANDIDATE)
            (setv result (ar.archive-fulfill archive (request-model "c-file" 3 True) "c-file"
                                             mutating-worker :now AT))
            {"status" result.status "worker-calls" (len calls)
             "labels" (lfor e result.evidence e.label)})
          (finally (os.chdir previous))))

      True (raise (KeyError scenario)))))

(defn archive-adoption-contracts [[saved #("f-add" "f-sub")] [contract-id None] [malformed False]]
  (with [tmp (tempfile.TemporaryDirectory)]
    (when malformed
      (with [f (open (os.path.join tmp "adoptions.tdg") "w" :encoding "utf-8")]
        (.write f "(adoption"))
      (return (ar.archive-adoptions tmp contract-id)))
    (setv m (model) shorts (save-all tmp m saved))
    (for [[id short] (zip saved shorts)]
      (ar.record-adoption tmp m id short ARCHIVE-CANDIDATE (make-evidence id [True]) AT))
    (lfor row (ar.archive-adoptions tmp contract-id) (get row "contract"))))

(defn record-adoption-check [[id "f-add"]]
  (with [tmp (tempfile.TemporaryDirectory)]
    (setv m (model) short (get (save-all tmp m ["f-add"]) 0)
          evidence (make-evidence id [True]))
    (ar.record-adoption tmp m id short ARCHIVE-CANDIDATE evidence AT)
    (setv before (ar.archive-adoptions tmp id))
    (ar.record-adoption tmp m id short ARCHIVE-CANDIDATE evidence AT)
    (setv after (ar.archive-adoptions tmp id))
    {"rows" (len after) "stable" (= before after) "candidate" (get (get after 0) "candidate")}))
