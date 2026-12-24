"Read-only handlers over the model, plan and state. None writes."

(import taskdagger.commands.common :as common
        taskdagger.commands.common [ok fail result]
        copy
        datetime [datetime]
        importlib
        os
        taskdagger.graph :as graph
        taskdagger.model [field ids]
        taskdagger.plan :as plan-mod
        taskdagger.readiness [ready-tasks]
        taskdagger.state :as state-mod
        taskdagger.views :as views)


;; ---------------------------------------------------------------- shared lookups

(defn world [ctx] (common.load-world ctx))
(defn warn [code message subject] (common.diag code message subject "warning"))

(defn state-of [w ctx] (common.fresh-state w ctx))
(defn plan-of [w] (get w "plan"))
(defn model-of [w] (get w "model"))
(defn edges-of [plan] (sorted (set (gfor e plan.edges #(e.src e.dst)))))
(defn status-of [st id] (get (get (get st "tasks") id) "status"))

(defn contract-forms [model]
  (lfor f model.forms :if (= f.head "contract") f))

(defn maturity [form] (str (field form "maturity" "provisional")))

(defn with-world [body]
  "Handler wrapper: load the world, return its load errors alone when it has any, else BODY(args ctx world)."
  (fn [args ctx]
    (setv w (world ctx))
    (if (get w "diags")
        (common.Result 1 None (tuple (get w "diags")))
        (common.with-warnings (body args ctx w) (get w "warnings")))))

(defn need-task [w id]
  (when (not-in id (. (plan-of w) tasks)) (fail "CQ001" f"unknown task {id}" id)))

(defn need-contract [w id]
  (setv f (.get (. (model-of w) index) id))
  (when (or (is f None) (!= f.head "contract")) (fail "CQ002" f"unknown contract {id}" id)))

(defn need-chunk [w id]
  (when (not-in id (. (plan-of w) chunks)) (fail "CQ003" f"unknown chunk {id}" id)))

;; ---------------------------------------------------------------- plan and task views

(defn task-row [plan st id]
  (setv t (get plan.tasks id))
  {"id" id "status" (status-of st id) "deps" (list t.deps) "artifacts" (list t.artifacts)
   "tier" t.tier "chunk" t.chunk "kind" t.kind})

(defn [with-world] q-status [args ctx w]
  (setv st (state-of w ctx) p (plan-of w) counts {})
  (for [t (.values (get st "tasks"))]
    (setv (get counts (get t "status")) (+ 1 (.get counts (get t "status") 0))))
  (ok {"project" p.project "tasks" counts
       "chunks" (dfor [c ch] (.items (get st "chunks")) c (get ch "status"))
       "saved" (is-not (get w "state") None)}))

(defn tier-members [plan tier]
  (sorted (gfor t (.values plan.tasks) :if (= t.tier tier) t.id)))

(defn [with-world] q-queues [args ctx w]
  (setv p (plan-of w))
  (ok (dfor tier p.tiers tier (tier-members p tier))))

(defn [with-world] q-tasks [args ctx w]
  (setv p (plan-of w) st (state-of w ctx) q (getattr args "queue" None))
  (ok (lfor i (sorted p.tasks) :if (or (is q None) (= (. (get p.tasks i) tier) q)) (task-row p st i))))

(defn [with-world] q-task [args ctx w]
  (or (need-task w args.id) (ok (task-row (plan-of w) (state-of w ctx) args.id))))

(defn match-tier [plan tier]
  (next (gfor t plan.tiers :if (= (.lower t) (.lower tier)) t) None))

(defn [with-world] q-ready [args ctx w]
  (setv p (plan-of w) ids (ready-tasks p (state-of w ctx)) tier (getattr args "tier" None))
  (when (is tier None) (return (ok ids)))
  (setv t (match-tier p tier))
  (if (is t None)
      (ok [] [(warn "CQ004" f"unknown tier {tier}" tier)])
      (ok (lfor i ids :if (= (. (get p.tasks i) tier) t) i))))

(defn [with-world] q-blocked [args ctx w]
  (setv st (state-of w ctx))
  (ok (lfor [i t] (sorted (.items (get st "tasks"))) :if (= (get t "status") "blocked")
            {"id" i "blocked-by" (get t "blocked-by")})))

(defn [with-world] q-crit-path [args ctx w]
  (setv [path length] (plan-mod.critical-path (plan-of w)))
  (ok {"path" path "length" length}))

(defn [with-world] q-deps [args ctx w]
  (or (need-task w args.id) (ok (list (. (get (. (plan-of w) tasks) args.id) deps)))))

(defn [with-world] q-dependents [args ctx w]
  (setv p (plan-of w))
  (or (need-task w args.id) (ok (graph.reachable (sorted p.tasks) (edges-of p) args.id))))

(defn [with-world] q-artifacts [args ctx w]
  (or (need-task w args.id) (ok (list (. (get (. (plan-of w) tasks) args.id) artifacts)))))

(defn libraries [form]
  "Each :libraries entry of FORM as a plain dict."
  (setv node (field form "libraries"))
  (if (is node None) []
      (lfor x node
            (if (isinstance x (. (importlib.import-module "taskdagger.nodes") SList))
                (dfor [k v] (.items ((. (importlib.import-module "taskdagger.model") plist)
                                     (cut x (if (= (str (get x 0)) "library") 2 1) None)))
                      k (str v))
                {"name" (str x)}))))

(defn lib-rows [model only]
  (lfor f (contract-forms model) :if (or (is only None) (= f.id only)) lib (libraries f)
        (| {"contract" f.id} lib)))

(defn [with-world] q-libs [args ctx w]
  (setv id (getattr args "id" None))
  (or (and id (need-contract w id)) (ok (lib-rows (model-of w) id))))

(defn [with-world] q-contract-libs [args ctx w]
  (ok (lfor r (lib-rows (model-of w) None)
            (| r {"status" (if (.get r "verified-at") "verified" "unverified")}))))

(defn [with-world] q-hints [args ctx w]
  (setv p (plan-of w) st (state-of w ctx))
  (ok {"ready" (ready-tasks p st) "critical-path" (get (plan-mod.critical-path p) 0)
       "parallel-width" (len (ready-tasks p (parallel-copy st)))}))

(defn [with-world] q-index [args ctx w]
  (ok (lfor f (. (model-of w) forms) :if f.id {"id" f.id "head" f.head "file" f.file})))

(defn [with-world] q-structure [args ctx w]
  (setv p (plan-of w) nodes (sorted p.tasks) es (edges-of p))
  (ok {"levels" (get (graph.levels nodes es) "levels") "communities" (graph.communities nodes es)}))

;; ---------------------------------------------------------------- contracts

(defn [with-world] q-contracts [args ctx w]
  (ok (lfor f (contract-forms (model-of w)) {"id" f.id "level" (str (field f "level" "")) "maturity" (maturity f)})))

(defn [with-world] q-contract [args ctx w]
  (or (need-contract w args.id)
      (do (setv f (get (. (model-of w) index) args.id))
          (ok {"id" f.id "level" (str (field f "level" "")) "maturity" (maturity f) "file" f.file
               "fields" (sorted f.fields)}))))

(defn [with-world] q-contract-status [args ctx w]
  (setv counts {})
  (for [f (contract-forms (model-of w))]
    (setv (get counts (maturity f)) (+ 1 (.get counts (maturity f) 0))))
  (ok counts))

(defn [with-world] q-frozen-boundary [args ctx w]
  (ok (lfor [c ch] (sorted (.items (. (plan-of w) chunks)))
            {"chunk" c "boundary" (list ch.boundary-contracts)
             "unfrozen" (lfor b ch.boundary-contracts
                              :if (!= (maturity (get (. (model-of w) index) b)) "frozen") b)})))

(defn [with-world] q-broken [args ctx w]
  (setv st (state-of w ctx))
  (ok (sorted (gfor [c v] (.items (get st "contracts")) :if (= (get v "maturity") "broken") c))))

(defn [with-world] q-task-contracts [args ctx w]
  (or (need-task w args.id)
      (ok (+ [args.id] (list (. (get (. (plan-of w) tasks) args.id) requires))))))

(defn stub-path [root manifest id]
  "Root-relative stub path of ID: stubs.output-path read against RECORDS (cv-records)."
  (setv mf (importlib.import-module "taskdagger.manifest"))
  (+ (mf.records-path root (mf.get-setting manifest "stubs.output-path")) "/" id ".py"))

(defn [with-world] q-task-stubs [args ctx w]
  (or (need-task w args.id)
      (ok (lfor r (. (get (. (plan-of w) tasks) args.id) requires) (stub-path ctx.root (get w "manifest") r)))))

;; ---------------------------------------------------------------- readiness and chunks

(defn parallel-copy [st]
  (setv s (copy.deepcopy st))
  (setv (get (get s "policy") "readiness") "parallel")
  s)

(defn [with-world] q-parallel-ready [args ctx w]
  (ok (ready-tasks (plan-of w) (parallel-copy (state-of w ctx)))))

(defn [with-world] q-chunks [args ctx w]
  (setv st (state-of w ctx))
  (ok (lfor [c ch] (sorted (.items (. (plan-of w) chunks)))
            {"id" c "status" (get (get (get st "chunks") c) "status") "members" (list ch.members)
             "verification-task" ch.verification-task})))

(defn [with-world] q-chunk [args ctx w]
  (or (need-chunk w args.id)
      (do (setv ch (get (. (plan-of w) chunks) args.id) st (state-of w ctx))
          (ok {"id" args.id "status" (get (get (get st "chunks") args.id) "status") "members" (list ch.members)
               "children" (list ch.children) "boundary" (list ch.boundary-contracts)
               "verification-task" ch.verification-task "quality-metric" ch.quality-metric}))))

(defn [with-world] q-chunk-ready [args ctx w]
  (setv p (plan-of w) out {})
  (for [i (ready-tasks p (state-of w ctx))]
    (.append (.setdefault out (or (. (get p.tasks i) chunk) "-") []) i))
  (ok out))

;; ---------------------------------------------------------------- simulation and reports

(defn simulate [p model st now]
  "Waves of ready tasks, each completed in memory, until none is ready."
  (setv waves [] s st)
  (while True
    (setv wave (lfor i (ready-tasks p s) :if (= (status-of s i) "ready") i))
    (when (or (not wave) (> (len waves) (len p.tasks))) (break))
    (.append waves wave)
    (for [i wave kind ["start" "report-done" "complete"]]
      (setv [s _] (state-mod.apply-event s {"kind" kind "task" i} p model now))))
  waves)

(defn [with-world] q-dry-run [args ctx w]
  (setv st (state-of w ctx) mode (getattr args "mode" None))
  (when mode (setv st (parallel-copy st) (get (get st "policy") "readiness") mode))
  (ok (simulate (plan-of w) (model-of w) st (common.now-of ctx.env))))

(defn minutes-between [a b]
  (/ (- (.timestamp (datetime.strptime b "%Y-%m-%dT%H:%M:%SZ"))
        (.timestamp (datetime.strptime a "%Y-%m-%dT%H:%M:%SZ")))
     60))

(defn last-event-at [st id]
  (next (gfor e (reversed (get st "events")) :if (= (.get e "task") id) (get e "at")) None))

(defn [with-world] q-stalled [args ctx w]
  (setv n (getattr args "minutes" None))
  (when (is n None) (setv n 60))
  (when (<= n 0) (return (fail "CQ006" f"stalled minutes must be positive, got {n}" (str n))))
  (setv st (state-of w ctx) now (common.now-of ctx.env))
  (ok (lfor [i t] (sorted (.items (get st "tasks")))
            :if (= (get t "status") "in_progress")
            :setv at (or (last-event-at st i) (get t "started-at"))
            :if (and at (> (minutes-between at now) n))
            i)))

(defn report-rows [st]
  (lfor [i t] (sorted (.items (get st "tasks")))
        {"id" i "status" (get t "status") "attempts" (get t "attempts")
         "evidence" (len (lfor e (get st "evidence") :if (= (.get e "task") i) e))}))

(defn [with-world] q-completion-report [args ctx w]
  "Final status per task and chunk; complete (exit 0) only when every task is completed or skipped, every chunk verified
  and no frozen contract drifted from its freeze record (c-commands-common freeze-drift errors, listed as :drifted and
  reported; dc-fix6-D, r6d-18)."
  (setv st (state-of w ctx) rows (report-rows st)
        chunks (dfor [c ch] (.items (get st "chunks")) c (= (get ch "status") "verified"))
        drift (lfor d (common.freeze-drift (model-of w) (get w "ledger")) :if (= d.severity "error") d)
        done (and (all (gfor r rows (in (get r "status") #("completed" "skipped")))) (all (.values chunks)) (not drift)))
  (ok {"tasks" rows "chunks" chunks "drifted" (lfor d drift d.subject) "complete" done} drift (if done 0 1)))

(setv VIEW-FNS {"mermaid" views.mermaid "dot" views.dot "ascii" views.ascii})

(defn [with-world] q-view [args ctx w]
  (setv f (.get VIEW-FNS args.kind))
  (when (is f None) (return (fail "CQ005" f"unknown view kind {args.kind}" args.kind)))
  (setv text (f (plan-of w) "build-dag") out (getattr args "out" None))
  (when out
    (try (common.write-arg ctx out text)
         (except [ValueError] (return (fail "CS002" f"output path escapes the working directory: {out}" out)))))
  (ok (if out out text)))

;; ---------------------------------------------------------------- tables

(setv ID [[["id"] {}]]
      HANDLERS {"status" q-status "queues" q-queues "tasks" q-tasks "task" q-task "ready" q-ready
                "blocked" q-blocked "crit-path" q-crit-path "critical-path" q-crit-path "critpath" q-crit-path
                "deps" q-deps "dependents" q-dependents "artifacts" q-artifacts "libs" q-libs "hints" q-hints
                "index" q-index "structure" q-structure "contracts" q-contracts "contract" q-contract
                "contract-status" q-contract-status "frozen-boundary" q-frozen-boundary "broken" q-broken
                "parallel-ready" q-parallel-ready "chunks" q-chunks "chunk" q-chunk "chunk-ready" q-chunk-ready
                "contract-libs" q-contract-libs "task-contracts" q-task-contracts "task-stubs" q-task-stubs
                "dry-run" q-dry-run "stalled" q-stalled "completion-report" q-completion-report "view" q-view}
      ARGS {"tasks" [[["--queue"] {}]] "task" ID "ready" [[["--tier"] {}]] "deps" ID "dependents" ID
            "artifacts" ID "libs" [[["id"] {"nargs" "?"}]] "contract" ID "chunk" ID "task-contracts" ID
            "task-stubs" ID "dry-run" [[["--mode"] {}]] "stalled" [[["--minutes"] {"type" int}]]
            "view" [[["kind"] {}] [["--out"] {}]]}
      VIEWS {"ready" (common.empty-line "no ready tasks") "parallel-ready" (common.empty-line "no ready tasks")
             "blocked" (common.empty-line "no blocked tasks") "stalled" (common.empty-line "no stalled tasks")
             "broken" (common.empty-line "no broken contracts")})
