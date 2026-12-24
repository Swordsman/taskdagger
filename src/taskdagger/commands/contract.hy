"Handlers for checking, freezing, breaking, promoting, hashing, archiving and stubbing contracts."

(import taskdagger.commands.common :as common
        taskdagger.commands.common [ok fail result]
        os
        taskdagger.archive :as archive
        taskdagger.bridge [legacy-object?]
        taskdagger.fixtures [run-contract]
        taskdagger.freeze [freeze-check explain]
        taskdagger.hashing [hash-input-from-form hash-v2]
        taskdagger.lint [lint]
        taskdagger.lint-contract :as lint-contract
        taskdagger.maturity :as maturity
        taskdagger.model [field]
        taskdagger.state :as state-mod
        taskdagger.store :as store
        taskdagger.store [StaleStateError]
        taskdagger.stubs [write-stub StubError]
        taskdagger.expand [content-digest])

(defn non-info [diags] (lfor d diags :if (!= d.severity "info") d))
(defn errors? [diags] (any (gfor d diags (= d.severity "error"))))

;; ---------------------------------------------------------------- lookups

(defn model-of [ctx]
  "#(model None) or #(None Result) on load errors."
  (setv [m diags] (common.load-model ctx) bad (lfor d diags :if (= d.severity "error") d))
  (if bad #(None (result 1 None bad)) #(m None)))

(defn contract-form [model id]
  (setv f (.get model.index id))
  (if (and f (= f.head "contract")) f None))

(defn contracts [model]
  (lfor f model.forms :if (= f.head "contract") f))

(defn current-maturity [w id]
  "Maturity from the tree (the one source of contract maturity)."
  (common.tree-maturity (contract-form (get w "model") id)))

(defn with-contract [body]
  "Handler wrapper: load the world, refuse unknown args.id with CC001, else BODY(args ctx world)."
  (fn [args ctx]
    (setv w (common.load-world ctx))
    (cond (get w "diags") (result 1 None (get w "diags"))
          (is (contract-form (get w "model") args.id) None) (fail "CC001" f"unknown contract {args.id}" args.id)
          True (body args ctx w))))

(defn legacy-refused [ctx id]
  "[CC006] in legacy mode (a dag.json carries its own maturity and has no freeze record), else []."
  (if ctx.dag [(common.diag "CC006" "maturity write refused in legacy mode" id)] []))

(defn content-of [w id]
  "c-expand content-digest of contract ID as the expanded tree states it."
  (content-digest (. (contract-form (get w "model") id) node)))

(defn record [ctx w event]
  "Apply a contract EVENT to the saved state when there is one and save it; CC004 on a lost race. Never creates state."
  (setv st (get w "state"))
  (when (is st None) (return []))
  (setv [new diags] (state-mod.apply-event st event (get w "plan") (get w "model") (common.now-of ctx.env)))
  (when (errors? diags) (return diags))
  (try (common.save-world-state ctx w new)
       (except [e StaleStateError] (return [(common.diag "CC004" f"state changed underneath: {e}" "state")])))
  diags)

;; ---------------------------------------------------------------- checks

(defn evidence [model id]
  "Fixture evidence for ID (c-cli main makes the working directory importable, so project fixture entries resolve)."
  (run-contract model id))

(defn count-line [diags]
  (setv e (len (lfor d diags :if (= d.severity "error") d)) w (len (lfor d diags :if (= d.severity "warning") d)))
  f"{e} errors, {w} warnings")

(defn offline [effects]
  "EFFECTS without fetch: lint stays offline and repeatable, so url cites are left to cite-verify (dc-fix6-A)."
  (dfor [k v] (.items (or effects {})) :if (!= k "fetch") k v))

(defn lint-scope [args ctx]
  "lint keyword arguments: the injected effects without fetch (the checks rule set runs file cites), plus the suite root
  and the injected generators (the expansion check reads files), which a legacy DAG has none of."
  (setv effects {"effects" (offline (getattr args "effects" None))})
  (if ctx.dag effects (| effects {"root" ctx.root "generators" (tuple (getattr args "generators" #()))})))

(setv NO-TREE-CODES #("M003"))

(defn lint-diags [model load-diags args ctx]
  "#(report diagnostics): the load diagnostics of the tree (V*, M*, R*, X*: the same that every other command reports)
  first, then the rule sets' (dc-fix6-D, r6d-7); with no tree to lint (M003) the rule sets do not run, since they would
  only report what the missing tree lacks."
  (setv only (getattr args "only" None)
        no-tree (any (gfor d load-diags (in d.code NO-TREE-CODES)))
        [report diags] (lint model :rules (cond no-tree [] only #(only) True None) :load-diagnostics load-diags
                             #** (lint-scope args ctx)))
  #(report (+ (list load-diags) (list diags))))

(defn k-lint [args ctx]
  "Lint the tree, expansion check included (root and generators from the CLI), with the tree's load diagnostics first. --sexp: the stats report and non-info diagnostics. Text: one summary line; -v adds the stats and the info diagnostics they count."
  (setv [m load-diags] (common.load-model ctx)
        verbose (> (or (getattr args "v" 0) 0) 0)
        [report diags] (lint-diags m load-diags args ctx))
  (cond ctx.as-sexp (ok report (non-info diags))
        verbose (ok [(common.sexp-text report) (count-line diags)] diags)
        True (ok (count-line diags) (non-info diags))))

(defn own? [d id]
  (and d.subject (or (= d.subject id) (.startswith d.subject (+ id " ")))))

(defn evidence-rows [ev]
  (lfor e ev {"label" e.label "ok" e.ok "detail" e.detail}))

(defn [with-contract] k-contract-validate [args ctx w]
  (setv m (get w "model") ev (evidence m args.id)
        diags (lfor d (lint-contract.check m) :if (own? d args.id) d))
  (ok (evidence-rows ev) diags (if (all (gfor e ev e.ok)) 0 1)))

(defn legacy-kw [ctx]
  "freeze-check's legacy-object? predicate (c-bridge) for a legacy DAG; native suites pass none, so a JSON payload there is refused."
  (if ctx.dag {"legacy-object" legacy-object?} {}))

(defn [with-contract] k-freeze-check [args ctx w]
  (setv m (get w "model") rep (freeze-check m args.id (evidence m args.id) #** (legacy-kw ctx)))
  (ok {"contract" rep.contract "ok" rep.ok "mode" rep.mode
       "hash" (if rep.hash rep.hash.short None)
       "explain" (if args.explain (explain (list rep.diagnostics)) None)}
      rep.diagnostics (if rep.ok 0 1)))

;; ---------------------------------------------------------------- maturity moves

(defn renegotiated [current id]
  "#(maturity diags): a broken contract (broken by break-contract, or by an edit after its freeze) is renegotiated back
  to provisional, the step v2 names before a re-freeze; any other maturity is left as it is."
  (if (= current "broken")
      (maturity.transition current "provisional" id)
      #(current [])))

(defn [with-contract] k-freeze [args ctx w]
  "Run the freeze gate over the expanded contract and, on pass, write its freeze record entry (replay key and content
  digest); maturity lives in the record, so a contract written as a project macro call freezes like any other."
  (setv refused (legacy-refused ctx args.id))
  (when refused (return (result 1 None refused)))
  (setv m (get w "model") rep (freeze-check m args.id (evidence m args.id) #** (legacy-kw ctx)))
  (if (not rep.ok)
      (result 1 None (+ [(common.diag "CC003" f"freeze refused for {args.id}" args.id)] (list rep.diagnostics)))
      (do (setv [cur rdiags] (renegotiated (current-maturity w args.id) args.id))
          (when (errors? rdiags) (return (result 1 None rdiags)))
          (setv [_ tdiags] (maturity.transition cur "frozen" args.id :gate-ok True))
          (when (errors? tdiags) (return (result 1 None tdiags)))
          (store.record-freeze ctx.root args.id rep.hash.full "cli" (common.now-of ctx.env) (content-of w args.id))
          (ok {"contract" args.id "maturity" "frozen" "hash" rep.hash.short}
              (record ctx w {"kind" "freeze-contract" "contract" args.id "hash" rep.hash.full})))))

(defn [with-contract] k-break [args ctx w]
  (when (not (.strip (or args.reason ""))) (return (fail "CC002" "a reason is required" args.id)))
  (setv refused (legacy-refused ctx args.id))
  (when refused (return (result 1 None refused)))
  (setv [_ tdiags] (maturity.transition (current-maturity w args.id) "broken" args.id :reason args.reason))
  (when (errors? tdiags) (return (result 1 None tdiags)))
  (store.record-break ctx.root args.id args.reason "cli" (common.now-of ctx.env))
  (ok {"contract" args.id "maturity" "broken"}
      (record ctx w {"kind" "break-contract" "contract" args.id "reason" args.reason})))

(defn [with-contract] k-promote [args ctx w]
  (when (not (.strip (or args.rationale ""))) (return (fail "CC002" "a rationale is required" args.id)))
  (setv refused (legacy-refused ctx args.id))
  (when refused (return (result 1 None refused)))
  (setv [new rec diags] (maturity.promote (current-maturity w args.id) args.id "ratification"
                                          :rationale args.rationale :by "cli"))
  (when (errors? diags) (return (result 1 None diags)))
  (when (= new "frozen")
    (setv full (common.current-hash (get w "model") (contract-form (get w "model") args.id)))
    (store.record-freeze ctx.root args.id full "cli" (common.now-of ctx.env) (content-of w args.id)))
  (ok {"contract" args.id "maturity" new "promotion" rec}
      (+ (list diags) (if (= new "frozen") (record ctx w {"kind" "freeze-contract" "contract" args.id}) []))))

;; ---------------------------------------------------------------- hashes

(defn hash-row [model form]
  (setv h (hash-v2 (hash-input-from-form model form)))
  {"id" form.id "short" h.short "full" h.full "recipe" h.recipe})

(defn k-contract-hash [args ctx]
  (setv [m err] (model-of ctx) id (getattr args "id" None))
  (cond err err
        (and id (is (contract-form m id) None)) (fail "CC001" f"unknown contract {id}" id)
        True (ok (lfor f (contracts m) :if (or (is id None) (= f.id id)) (hash-row m f)))))

(defn existing-archives [ctx]
  (lfor a ctx.archives :if (os.path.isdir a) a))

(defn k-verify-hashes [args ctx]
  "Archive hash checks plus freeze drift of the tree against the ledger (CC008, CC009)."
  (setv [m err] (model-of ctx))
  (when err (return err))
  (setv diags (+ (lfor a (existing-archives ctx) d (archive.verify-hashes a) d)
                 (if ctx.dag [] (common.freeze-drift m (common.load-ledger ctx)))))
  (ok {"archives" (existing-archives ctx) "bad" (len diags)} diags))

;; ---------------------------------------------------------------- archive

(defn write-archive [ctx] (get ctx.archives 0))

(defn [with-contract] k-archive-save [args ctx w]
  (setv m (get w "model"))
  (try (ok {"contract" args.id
            "short-hash" (archive.archive-save (write-archive ctx) m args.id (evidence m args.id)
                                               :work-order (or args.work-order "")
                                               :implementation-ref (or args.impl-ref "")
                                               :now (common.now-of ctx.env))})
       (except [e archive.ArchiveError] (fail e.code (str e) args.id))))

(defn [with-contract] k-archive-lookup [args ctx w]
  (ok (lfor a (existing-archives ctx)
            :setv l (archive.archive-lookup a (get w "model") args.id)
            {"contract" args.id "archive" a "verdict" l.verdict "short-hash" l.short-hash "matched" l.matched})))

(defn lookup-view [rows]
  "One line per archive read; 'archive miss: ID' lines for misses, or 'no archive to read'."
  (if (not rows)
      "no archive to read"
      (.join "\n" (gfor r rows (if (get r "short-hash")
                                   f"{(get r "verdict")}: {(get r "contract")} {(get r "short-hash")} in {(get r "archive")}"
                                   f"archive miss: {(get r "contract")} ({(get r "verdict")}) in {(get r "archive")}")))))

(defn k-archive-list [args ctx]
  (ok (lfor a (existing-archives ctx) e (archive.archive-list a) (| {"archive" a} e))))

(defn k-archive-info [args ctx]
  (for [a (existing-archives ctx)]
    (try (return (ok (archive.archive-info a args.hash)))
         (except [KeyError] None)))
  (fail "CC005" f"archive hash not found: {args.hash}" args.hash))

(defn k-archive-reindex [args ctx]
  (setv a (write-archive ctx))
  (os.makedirs a :exist-ok True)
  (ok {"archive" a "entries" (archive.archive-reindex a)}))

(defn k-replay-report [args ctx]
  (setv w (common.load-world ctx))
  (if (get w "diags")
      (result 1 None (get w "diags"))
      (ok (if (os.path.isdir (write-archive ctx))
              (archive.replay-report (write-archive ctx) (get w "model") (get w "plan"))
              []))))

;; ---------------------------------------------------------------- stubs

(defn stub-one [ctx w id]
  (try {"id" id "path" (write-stub ctx.root (get w "model") id :manifest (get w "manifest"))}
       (except [e StubError] {"id" id "path" None "error" (str e)})))

(defn k-stub [args ctx]
  (setv w (common.load-world ctx) m (get w "model"))
  (cond (get w "diags") (result 1 None (get w "diags"))
        args.all (ok (lfor f (contracts m) :if (field f "fixtures") (stub-one ctx w f.id)))
        (or (not args.id) (is (contract-form m args.id) None))
        (fail "CC001" f"unknown contract {args.id}" (str args.id))
        True (do (setv row (stub-one ctx w args.id))
                 (ok row [] (if (.get row "error") 1 0)))))

;; ---------------------------------------------------------------- tables

(setv ID [[["id"] {}]]
      HANDLERS {"lint" k-lint "contract-validate" k-contract-validate "freeze-check" k-freeze-check
                "freeze-contract" k-freeze "break-contract" k-break "promote-contract" k-promote
                "contract-hash" k-contract-hash "verify-hashes" k-verify-hashes "archive-save" k-archive-save
                "archive-lookup" k-archive-lookup "archive-list" k-archive-list "archive-info" k-archive-info
                "archive-reindex" k-archive-reindex "replay-report" k-replay-report "stub" k-stub}
      ARGS {"lint" [[["--only"] {}]] "contract-validate" ID
            "freeze-check" [[["id"] {}] [["--explain"] {"action" "store_true"}]] "freeze-contract" ID
            "break-contract" [[["id"] {}] [["reason"] {}]] "promote-contract" [[["id"] {}] [["rationale"] {}]]
            "contract-hash" [[["id"] {"nargs" "?"}]]
            "archive-save" [[["id"] {}] [["--impl-ref"] {}] [["--work-order"] {}]] "archive-lookup" ID
            "archive-info" [[["hash"] {}]] "stub" [[["id"] {"nargs" "?"}] [["--all"] {"action" "store_true"}]]}
      VIEWS {"archive-lookup" lookup-view "archive-list" (common.empty-line "archive empty")})
