"Handlers that move execution state, and the work-order and plan commands."

(import taskdagger.commands.common :as common
        taskdagger.commands.common [ok fail result]
        os
        taskdagger.nodes [SList Sym node-kind]
        taskdagger.reader [read-file ReadError]
        taskdagger.fixtures [from-data]
        taskdagger.plan-check [check-plan]
        taskdagger.state :as state-mod
        taskdagger.store [StaleStateError]
        taskdagger.workorder :as wo
        taskdagger.derive [template-text])


(defn load [ctx]
  "#(world None) or #(None Result) when the suite does not load cleanly."
  (setv w (common.load-world ctx))
  (if (get w "diags") #(None (result 1 None (get w "diags"))) #(w None)))

;; ---------------------------------------------------------------- one mutation

(defn save [ctx w new]
  "Save NEW over the loaded revision; CE005 when the state changed underneath."
  (try (common.save-world-state ctx w new)
       (except [e StaleStateError] (fail "CE005" f"state changed underneath: {e}" "state"))
       (else None)))

(defn summary [st ids]
  "id -> status for each task or chunk of IDS in state ST."
  (dfor i ids :setv rec (or (.get (get st "tasks") i) (.get (get st "chunks") i)) :if rec i (get rec "status")))

(defn mutate [ctx w event subjects]
  "Apply EVENT to the (synced) saved state and save it; c-state diagnostics pass through unchanged."
  (mutate-all ctx w [event] subjects))

(defn mutate-all [ctx w events subjects]
  "Apply EVENTS in order to the synced saved state and save once; the first error stops and nothing is saved."
  (setv st (get w "state") found [])
  (when (is st None) (return (fail "CE003" "no state; run init" "state")))
  (for [e events]
    (setv [st diags] (state-mod.apply-event st e (get w "plan") (get w "model") (common.now-of ctx.env)))
    (.extend found diags)
    (when (any (gfor d diags (= d.severity "error"))) (return (result 1 None found))))
  (or (save ctx w st) (ok (summary st subjects) found)))

;; ---------------------------------------------------------------- evidence files

(setv EVIDENCE-HEAD "evidence")

(defn evidence-fields [nodes]
  "The keyword fields of NODES when they are exactly one (evidence :k v ...) form with a bool :ok and a str :detail when present; else None."
  (when (not (and (= (len nodes) 1) (isinstance (get nodes 0) SList) (get nodes 0)
                  (= (node-kind (get (get nodes 0) 0)) "sym") (= (str (get (get nodes 0) 0)) EVIDENCE-HEAD)))
    (return None))
  (setv rec (from-data (SList (cut (get nodes 0) 1 None))))
  (if (and (isinstance rec dict) (isinstance (.get rec "ok") bool)
           (isinstance (.get rec "detail" "") str))
      rec
      None))

(defn read-evidence [ctx rel]
  "#(record None) for an Evidence s-expression record (evidence :ok B :detail S ...), or #(None Result) with CE004 (missing) or CE006 (not an Evidence record)."
  (setv path (common.arg-path rel))
  (when (not (os.path.isfile path)) (return #(None (fail "CE004" f"evidence file missing: {rel}" rel))))
  (setv rec (try (evidence-fields (read-file path))
                 (except [[ReadError UnicodeDecodeError]] None)))
  (if (is rec None)
      #(None (fail "CE006" f"evidence file is not an Evidence record: {rel}" rel))
      #(rec None)))

(defn evidence-subject-error [rec id rel [required True] [check None]]
  "CE008 Result when the Evidence record REC is not about ID: its :contract names another contract or chunk (or is
  absent when REQUIRED), or its :check differs from the CHECK asked for; None when it is ID's (dc-fix6-D, r6d-9)."
  (setv c (.get rec "contract") k (.get rec "check"))
  (cond (and (is c None) required)
        (fail "CE008" f"evidence names no :contract; it must name {id}: {rel}" id)
        (and (is-not c None) (!= (str c) id))
        (fail "CE008" f"evidence is for {c}, not {id}: {rel}" id)
        (and (is-not k None) (is-not check None) (!= k check))
        (fail "CE008" f"evidence is for check {k}, not check {check}: {rel}" id)
        True None))

(defn evidence-detail [rec]
  (str (or (.get rec "detail") (.get rec "label") "")))

(defn known? [w kind id]
  (in id (getattr (get w "plan") (if (= kind "task") "tasks" "chunks"))))

(defn event-handler [kind build [target "task"]]
  "Handler applying one event of KIND built by BUILD(args) on the task or chunk args.id."
  (fn [args ctx]
    (setv [w err] (load ctx))
    (cond err err
          (not (known? w target args.id)) (fail "CE001" f"unknown {target} {args.id}" args.id)
          True (mutate ctx w (| {"kind" kind target args.id} (build args)) [args.id]))))

(defn none-extra [args] {})

;; ---------------------------------------------------------------- task handlers

(setv e-start (event-handler "start" none-extra)
      e-complete (event-handler "complete" (fn [a] (if a.message {"message" a.message} {})))
      e-fail (event-handler "fail" (fn [a] {"error" a.error}))
      e-skip (event-handler "skip" (fn [a] (if a.reason {"reason" a.reason} {})))
      e-force-retry (event-handler "retry" (fn [a] {"forced" True}))
      e-note (event-handler "note" (fn [a] {"text" a.text}))
      e-chunk-verify (event-handler "verify-chunk" none-extra "chunk")
      e-chunk-fail (event-handler "fail-chunk" (fn [a] {"reason" a.reason}) "chunk")
      e-restart-chunk (event-handler "restart-chunk" none-extra "chunk"))

(defn e-chunk-start [args ctx]
  "Note that building of a chunk began; a chunk already building or later is reported and left unchanged."
  (setv [w err] (load ctx))
  (when err (return err))
  (when (not (known? w "chunk" args.id)) (return (fail "CE001" f"unknown chunk {args.id}" args.id)))
  (setv st (get w "state"))
  (when (is st None) (return (fail "CE003" "no state; run init" "state")))
  (setv status (get (get (get st "chunks") args.id) "status"))
  (if (= status "pending")
      (mutate ctx w {"kind" "note" "chunk" args.id "text" "chunk-start"} [])
      (ok f"chunk {args.id} is already {status}; nothing changed")))

(defn e-report-done [args ctx]
  "Record a worker's done report with its Evidence file; CE006 for a non-Evidence file, CE007 when it reports failure."
  (setv [w err] (load ctx))
  (when err (return err))
  (when (not (known? w "task" args.id)) (return (fail "CE001" f"unknown task {args.id}" args.id)))
  (setv [rec rerr] (read-evidence ctx args.evidence))
  (cond rerr rerr
        (not (get rec "ok")) (fail "CE007" f"evidence reports failure: {args.evidence}" args.id)
        (evidence-subject-error rec args.id args.evidence) (evidence-subject-error rec args.id args.evidence)
        True (mutate ctx w {"kind" "report-done" "task" args.id
                            "evidence" {"ok" True "detail" (evidence-detail rec) "kind" "fixture"}}
                     [args.id])))

(defn e-record-evidence [args ctx]
  "Record one Evidence file for a task or chunk (check N): one record-evidence event."
  (setv [w err] (load ctx))
  (when err (return err))
  (when (= (bool args.task) (bool args.chunk))
    (return (result 2 None [(common.diag "CL007" "record-evidence needs exactly one of --task and --chunk")])))
  (setv [target id] (if args.task #("task" args.task) #("chunk" args.chunk)))
  (when (not (known? w target id)) (return (fail "CE001" f"unknown {target} {id}" id)))
  (setv [rec rerr] (read-evidence ctx args.evidence))
  (when rerr (return rerr))
  (setv serr (evidence-subject-error rec id args.evidence :required (= target "task") :check args.check))
  (when serr (return serr))
  (setv event (| {"kind" "record-evidence" target id "check" (if (is args.check None) (.get rec "check") args.check) "ok" (get rec "ok")
                  "detail" (evidence-detail rec)}
                 (if args.kind {"evidence-kind" args.kind} {})))
  (mutate ctx w event [id]))

;; ---------------------------------------------------------------- state lifecycle

(defn e-init [args ctx]
  (setv [w err] (load ctx))
  (when err (return err))
  (when (and (get w "state") (not args.force))
    (return (fail "CE002" "state exists; use --force" "state")))
  (setv st (common.new-run-state w ctx))
  (when args.mode (setv (get (get st "policy") "mode") args.mode))
  (or (save ctx w st) (ok (summary st (sorted (get st "tasks"))))))

(defn e-sync [args ctx]
  "Make the saved state follow the plan and the contract view (one sync event) and save it."
  (setv [w err] (load ctx))
  (cond err err
        (is (get w "saved") None) (fail "CE003" "no state; run init" "state")
        (is (get w "state") (get w "saved")) (ok "state already in sync" (get w "warnings"))
        True (or (save ctx w (get w "state")) (ok "state synced" (get w "warnings")))))

(defn e-verify-state [args ctx]
  "Consistency of the saved state against the plan and the contract view, plus freeze drift."
  (setv [w err] (load ctx))
  (cond err err
        (is (get w "saved") None) (fail "CE003" "no state; run init" "state")
        True (ok None (+ (state-mod.verify-state (get w "saved") (get w "plan") (get w "view"))
                         (common.freeze-drift (get w "model") (get w "ledger"))))))

(defn e-expose-outputs [args ctx]
  (setv [w err] (load ctx))
  (cond err err
        (not (known? w "chunk" args.id)) (fail "CE001" f"unknown chunk {args.id}" args.id)
        (is (get w "state") None) (fail "CE003" "no state; run init" "state")
        True (do (setv members (set (. (get (. (get w "plan") chunks) args.id) members)))
                 (ok (lfor i (state-mod.visible-outputs (get w "state")) :if (in i members) i)))))

;; ---------------------------------------------------------------- plan and work orders

(defn chunk-tasks [ch]
  "Every task the plan places in chunk CH: its members, then its verification task."
  (+ (list ch.members) (if (and ch.verification-task (not-in ch.verification-task ch.members)) [ch.verification-task] [])))

(defn plan-data [plan]
  {"project" plan.project "tiers" (list plan.tiers)
   "tasks" (dfor [i t] (sorted (.items plan.tasks)) i {"deps" (list t.deps) "tier" t.tier "chunk" t.chunk})
   "chunks" (dfor [c ch] (sorted (.items plan.chunks)) c (chunk-tasks ch))})

(defn e-plan [args ctx]
  (setv [w err] (load ctx))
  (if err err (ok (plan-data (get w "plan")) (check-plan (get w "model") (get w "plan") (get w "manifest")))))

(defn known-ids [model]
  (frozenset (gfor f model.forms :if f.id f.id)))

(defn contract-ids [model]
  (frozenset (gfor f model.forms :if (and f.id (= f.head "contract")) f.id)))

(defn e-work-order [args ctx]
  (setv [w err] (load ctx))
  (when err (return err))
  (when (not (known? w "task" args.id)) (return (fail "CE001" f"unknown task {args.id}" args.id)))
  (setv text (wo.generate-work-order (get w "model") (get w "plan") args.id (get w "manifest")
                                     (get ctx.archives 0) (common.now-of ctx.env)
                                     :template (template-text (get w "model") "t-work-order"))
        own (frozenset (. (get (. (get w "plan") tasks) args.id) artifacts))
        diags (wo.self-contained-check text (known-ids (get w "model")) own (contract-ids (get w "model"))))
  (when args.out
    (try (common.write-arg ctx args.out text)
         (except [ValueError] (return (fail "CS002" f"output path escapes the working directory: {args.out}" args.out)))))
  (ok (if args.out args.out text) diags))

;; ---------------------------------------------------------------- tables

(setv ID [[["id"] {}]]
      HANDLERS {"plan" e-plan "init" e-init "start" e-start "report-done" e-report-done "complete" e-complete
                "fail" e-fail "skip" e-skip "force-retry" e-force-retry "note" e-note
                "verify-state" e-verify-state "chunk-start" e-chunk-start "chunk-verify" e-chunk-verify
                "verify-chunk" e-chunk-verify "chunk-fail" e-chunk-fail "fail-chunk" e-chunk-fail
                "expose-outputs" e-expose-outputs "restart-chunk" e-restart-chunk "work-order" e-work-order
                "record-evidence" e-record-evidence "sync" e-sync}
      ARGS {"init" [[["--mode"] {}] [["--force"] {"action" "store_true"}]]
            "start" ID "report-done" [[["id"] {}] [["--evidence"] {"required" True}]]
            "complete" [[["id"] {}] [["message"] {"nargs" "?"}]] "fail" [[["id"] {}] [["error"] {}]]
            "skip" [[["id"] {}] [["--reason"] {}]] "force-retry" ID "note" [[["id"] {}] [["text"] {}]]
            "chunk-start" ID "chunk-verify" ID "verify-chunk" ID
            "chunk-fail" [[["id"] {}] [["reason"] {}]] "fail-chunk" [[["id"] {}] [["reason"] {}]]
            "expose-outputs" ID "restart-chunk" ID "work-order" [[["id"] {}] [["--out"] {}]]
            "record-evidence" [[["--task"] {}] [["--chunk"] {}] [["--check"] {"type" int}]
                               [["--evidence"] {"required" True}] [["--kind"] {}]]}
      VIEWS {})
