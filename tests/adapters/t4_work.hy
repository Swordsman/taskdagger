(import os
        tempfile
        taskdagger.aar :as ar
        taskdagger.scaffold :as sc
        taskdagger.wash :as w
        taskdagger.workorder :as wo
        taskdagger.expand [load-expanded]
        taskdagger.lint [lint]
        taskdagger.plan [derive-plan]
        taskdagger.manifest [defaults]
        taskdagger.nodes [Kw])

(setv CLOCK "2026-12-22T00:00:00Z")

(defn read [path]
  (with [f (open path :encoding "utf-8")] (.read f)))

(defn errors [diags] (len (lfor d diags :if (= d.severity "error") d)))

(defn case-work-order [root task]
  (setv m (get (load-expanded root) 0) p (get (derive-plan m) 0))
  (wo.self-contained-check (wo.generate-work-order m p task (defaults) :now CLOCK) (frozenset m.index)))

(defn case-scaffold [brief]
  (with [tmp (tempfile.TemporaryDirectory)]
    (setv d (os.path.join tmp "suite"))
    (sc.scaffold-suite (read brief) d)
    (setv [m load-diags] (load-expanded (os.path.join d "design")))
    [(Kw "load-errors") (errors load-diags) (Kw "lint-errors") (errors (get (lint m :load-diagnostics load-diags) 1))]))

(defn fake-model []
  "Passes 1-2 surface new A items; passes 3-4 repeat earlier ones, so they surface nothing new. Each bills 1300. The v2-wash preset closes after pass 1 (one generation)."
  (setv n [0])
  (fn [prompt]
    (setv (get n 0) (+ 1 (get n 0)) k (get n 0))
    #((.join "\n" (lfor i (range 3) (if (<= k 2) f"A: item {k}.{i}" f"A: item 1.{i}"))) 1300)))

(defn case-wash [script]
  (when (!= script "v2") (raise (KeyError f"unknown wash script {script}")))
  (with [tmp (tempfile.TemporaryDirectory)]
    (setv env {} r (w.start "worker" "integration" "fake" (w.resolve-slot (defaults))) same True call (fake-model))
    (w.save-record tmp r None env)
    (while (not r.closed)
      (setv r (w.run-pass r call))
      (w.save-record tmp r None env)
      (setv same (and same (= (w.load-record tmp r.id None env) r))))
    [(Kw "closed") r.closed (Kw "reloaded-equal") same
     (Kw "worker-counts") (lfor t (w.worker-counts tmp None env) (list t))]))

(defn case-aar [aar root]
  (setv texts {(os.path.basename aar) (read aar)})
  (when (ar.validate-aar texts) (raise (ValueError f"sample AAR does not validate: {aar}")))
  (ar.run-checks (ar.compile-findings texts) root))

(setv CASES {"work-order" case-work-order "scaffold" case-scaffold "wash" case-wash "aar" case-aar})

(defn integration [case #** kwargs]
  ((get CASES case) #** (dfor [k v] (.items kwargs) k (if (isinstance v str) (str v) v))))
