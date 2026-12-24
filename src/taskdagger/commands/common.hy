"What every command handler shares: the context and result records and the helpers that load, save and write. No JSON (dc-json-ban): legacy dag.json reaches the model only through the bridge."

(import dataclasses
        dataclasses [dataclass]
        hy
        os
        typing [Any]
        taskdagger.bridge :as bridge
        taskdagger.diag [Diagnostic to-plist]
        taskdagger.nodes [SList]
        taskdagger.fixtures [to-data]
        taskdagger.writer [write-canonical]
        taskdagger.fsutil [atomic-write resolve-in-root utc-now PathError]
        taskdagger.hashing [hash-input-from-form hash-v2]
        taskdagger.loader :as loader
        taskdagger.expand [load-expanded content-digest]
        taskdagger.model [field]
        taskdagger.manifest :as manifest
        taskdagger.plan :as plan
        taskdagger.state :as state
        taskdagger.store :as store)

;; ---------------------------------------------------------------- records

(defclass [(dataclass :frozen True)] Ctx []
  "Where a command runs: suite root, legacy DAG, archive read paths, output mode (s-expression or text), environment."
  #^ str root
  #^ Any dag
  #^ tuple archives
  #^ bool as-sexp
  #^ dict env)

(defclass [(dataclass :frozen True)] Result []
  "What a handler returns: exit code, data for the view, diagnostics."
  #^ int exit
  #^ Any data
  #^ tuple diagnostics)

(defclass LegacyInputError [ValueError]
  "CS007: a legacy input (dag.json) that cannot be used; carries the file as given and the reason."
  (defn __init__ [self path reason]
    (.__init__ (super) f"legacy input unusable: {path}: {reason}")
    (setv self.code "CS007" self.path path self.reason reason)))

(defn read-legacy [reader path [name None]]
  "READER(PATH), with c-bridge LEGACY-ERRORS (invalid JSON, not a dag object) raised as LegacyInputError naming NAME (default PATH) and the reason."
  (try (reader path)
       (except [e bridge.LEGACY-ERRORS]
         (raise (LegacyInputError (or name path) (str e))))))

;; ---------------------------------------------------------------- environment

(defn check-env [env]
  "ENV as a dict; an empty list or tuple (an empty plist in fixture data) is the empty map; else TypeError."
  (when (and (isinstance env #(list tuple)) (not env)) (return {}))
  (when (not (isinstance env dict))
    (raise (TypeError f"env must be a dict, got {(. (type env) __name__)}")))
  env)

(defn now-of [env]
  "The injected clock (env TASKDAGGER_NOW) or the current UTC time."
  (or (.get (check-env env) "TASKDAGGER_NOW") (utc-now)))

;; ---------------------------------------------------------------- results

(defn diag [code message [subject None] [severity "error"]]
  (Diagnostic code severity message :subject subject))

(defn ok [data [diags #()] [exit 0]]
  (Result exit data (tuple diags)))

(defn fail [code message [subject None] [data None]]
  (Result 1 data #((diag code message subject))))

(defn result [exit data diags]
  (Result exit data (tuple diags)))

(defn empty-line [line]
  "A text view that prints LINE for an empty result and defers to the default view otherwise."
  (fn [data] (if data None line)))

(defn clean-line [line]
  "A --check text view: LINE when the check came back clean (its empty list), nothing when it failed (data None, the diagnostics say why), the default view otherwise."
  (fn [data] (cond (is data None) "" (= data []) line True None)))

(defn plain [x]
  "X with Diagnostics as keyword lists (to-plist), other records as keyword lists of their fields, sets as sorted lists and tuples as lists; other values as they are."
  (cond (isinstance x Diagnostic) (to-plist x)
        (and (dataclasses.is-dataclass x) (not (isinstance x type)))
        (dfor f (dataclasses.fields x) (hy.unmangle f.name) (plain (getattr x f.name)))
        (isinstance x dict) (dfor [k v] (.items x) (str k) (plain v))
        (isinstance x #(set frozenset)) (lfor v (sorted x :key str) (plain v))
        (and (isinstance x #(list tuple)) (not (isinstance x SList))) (lfor v x (plain v))
        True x))

(defn sexp-text [x]
  "Canonical s-expression text of a result value (the --sexp and text views share it; no JSON)."
  (write-canonical (to-data (plain x))))

(defn with-warnings [r warnings]
  "R with the load WARNINGS appended to its diagnostics."
  (Result r.exit r.data (+ (tuple r.diagnostics) (tuple warnings))))

(defn errors-only [diags]
  (lfor d diags :if (= d.severity "error") d))

;; ---------------------------------------------------------------- loading and saving

(defn load-model [ctx]
  "#(model diags): from the legacy DAG when ctx.dag is set (bridge load-json-forms through read-legacy, aliases with allow-conflict, so U001 warns, then loader load-forms), else c-expand load-expanded on the suite root: the expanded model, so contracts written as project macro calls are seen like any other (dc-reneg-build6)."
  (if ctx.dag
      (do (setv [forms d1] (read-legacy (fn [p] (bridge.load-json-forms p :allow-conflict True)) ctx.dag)
                [model d2] (loader.load-forms {ctx.dag forms} :root ctx.root))
          #(model (+ (list d1) (list d2))))
      (do (when (not (os.path.isdir ctx.root)) (raise (FileNotFoundError f"suite root not found: {ctx.root}")))
          (load-expanded ctx.root))))

(defn warnings-only [diags]
  (lfor d diags :if (= d.severity "warning") d))

;; ---------------------------------------------------------------- contract view and freeze drift

(defn contract-forms [model]
  (lfor f model.forms :if (= f.head "contract") f))

(defn tree-maturity [form]
  (str (field form "maturity" "provisional")))

(defn current-hash [model form]
  (. (hash-v2 (hash-input-from-form model form)) full))

(defn contract-view [model ledger]
  "id -> {maturity hash [current]}: maturity from the tree, hash from the LEDGER; current only for a frozen contract with a record."
  (dfor f (contract-forms model)
        :setv rec (.get ledger f.id)
        :setv m (tree-maturity f)
        f.id (| {"maturity" m "hash" (if rec (get rec "hash") None)}
                (if (and rec (= m "frozen")) {"current" (current-hash model f)} {}))))

(defn drifted? [model form rec]
  "True when contract FORM differs from its freeze record entry REC: by content digest when the entry has one (any change
  to the expanded contract, S2), else by replay key (entries written before S2)."
  (if (in "content" rec)
      (!= (content-digest form.node) (get rec "content"))
      (!= (current-hash model form) (get rec "hash"))))

(defn freeze-drift [model ledger]
  "CC008 per contract whose freeze record entry is not broken and that changed after its freeze (drifted?); CC009
  (warning) per contract the tree states frozen without a record, which only a legacy DAG can do."
  (setv out [])
  (for [f (contract-forms model)]
    (setv rec (.get ledger f.id))
    (cond (and (is rec None) (= (tree-maturity f) "frozen"))
          (.append out (diag "CC009" f"frozen contract {f.id} has no freeze record" f.id "warning"))
          (and rec (not-in "broken" rec) (drifted? model f rec))
          (.append out (diag "CC008" f"frozen contract {f.id} edited after freeze; renegotiate it (break-contract, then freeze-contract)" f.id))))
  out)

(defn load-ledger [ctx]
  "The freeze record under the root; {} for a legacy run root not made yet (nothing frozen there)."
  (if (and ctx.dag (not (os.path.isdir ctx.root))) {} (store.load-ledger ctx.root)))

(defn load-run-manifest [ctx]
  "#(manifest diags) of the root; the defaults for a legacy run root not made yet (its first save makes it)."
  (if (and ctx.dag (not (os.path.isdir ctx.root))) #((manifest.defaults) []) (manifest.load-manifest ctx.root)))

;; ---------------------------------------------------------------- the world

(defn sync-in-memory [st p m view now]
  "#(synced-state diags) after one sync event, or the unchanged state when it fails."
  (setv [new diags] (state.sync-state st p view now))
  (cond (any (gfor d diags (= d.severity "error"))) #(st diags)
        (= (core-of new) (core-of st)) #(st diags)
        True #(new diags)))

(defn core-of [st]
  "STATE without its history and clock fields, to tell whether a sync changed anything."
  (dfor [k v] (.items st) :if (not-in k #("events" "updated-at" "metrics" "revision")) k v))

(defn load-world [ctx]
  "dict of model, manifest, plan, ledger, view, saved (state on disk), state (synced in memory), revision, diags (load and plan errors)."
  (setv [m d1] (load-model ctx)
        [man d2] (load-run-manifest ctx)
        [p d3] (plan.derive-plan m None man)
        errs (errors-only (+ (list d1) (list d2) (list d3))))
  (setv saved (try (store.load-state ctx.root) (except [FileNotFoundError] None))
        ledger (load-ledger ctx)
        view (if errs {} (contract-view m ledger))
        st saved sync-diags [])
  (when (and saved (not errs))
    (setv [st sync-diags] (sync-in-memory saved p m view (now-of ctx.env))))
  {"model" m "manifest" man "plan" p "ledger" ledger "view" view "saved" saved "state" st
   "revision" (if saved (.get saved "revision") None)
   "warnings" (warnings-only (+ (list d1) (list sync-diags)))
   "diags" errs})

(defn fresh-state [world ctx]
  "The (synced) saved state, or a new one computed in memory from the plan and contract view (never written)."
  (or (get world "state")
      (new-run-state world ctx)))

(defn new-run-state [world ctx]
  "A new state from the plan, its contract hashes and maturity from the contract view."
  (setv st (state.new-state (get world "plan") (get world "model") (get world "manifest") (now-of ctx.env))
        [synced _] (sync-in-memory st (get world "plan") (get world "model") (get world "view") (now-of ctx.env)))
  synced)

(defn save-world-state [ctx world new-state]
  "Save NEW-STATE with compare-and-swap on the revision loaded from disk; the new revision."
  (when ctx.dag (os.makedirs ctx.root :exist-ok True))
  (store.save-state ctx.root new-state (get world "revision")))

;; ---------------------------------------------------------------- paths

(defn write-in-root [ctx rel text]
  "Write TEXT atomically at REL under the suite root (PathError, a ValueError, when REL escapes; handlers report CS002)."
  (setv path (resolve-in-root ctx.root rel))
  (os.makedirs (os.path.dirname path) :exist-ok True)
  (atomic-write path text)
  path)

(defn arg-path [rel]
  "A path argument as given on the command line: absolute, or resolved against the working directory, the project
  directory the commands run from (dc-fix6-D S3); never against the suite root, which only tree-internal paths use."
  (os.path.abspath rel))

(defn write-arg [ctx rel text]
  "Write TEXT atomically at the path argument REL (arg-path); PathError (a ValueError; handlers report CS002) when it
  escapes the working directory, so an output a command generates stays inside the project directory."
  (setv path (arg-path rel) base (os.path.abspath (os.getcwd)))
  (when (!= (os.path.commonpath [base path]) base)
    (raise (PathError "F002" f"path escapes the working directory: {rel}")))
  (os.makedirs (os.path.dirname path) :exist-ok True)
  (atomic-write path text)
  path)
