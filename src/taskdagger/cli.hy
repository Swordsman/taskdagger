"The one entry point: parse global options, resolve the suite or legacy DAG, dispatch to a handler, print, exit. Output is text or one canonical s-expression; no JSON (dc-json-ban)."

(import argparse
        contextlib
        io
        os
        re
        sys
        taskdagger.diag [has-errors format-text to-plist sort-diags]
        taskdagger.fixtures [to-data]
        taskdagger.writer [write-canonical]
        taskdagger.nodes [Sym Kw SList]
        taskdagger.fsutil [utc-now]
        taskdagger.cite [default-fetch match-quote]
        taskdagger.gloss [render-gloss]
        taskdagger.model [field of-head]
        taskdagger.stubs [generate-stub]
        taskdagger.workorder [work-orders]
        taskdagger.derive [rendered template-text]
        taskdagger.plan [derive-plan]
        taskdagger.manifest [defaults records-path load-manifest]
        taskdagger.commands.common [Ctx Result LegacyInputError check-env diag plain sexp-text])

(defclass CliError [ValueError]
  "A dispatcher defect (CL009 duplicate handler name)."
  (defn __init__ [self code message]
    (.__init__ (super) f"{code}: {message}")
    (setv self.code code)))

;; ---------------------------------------------------------------- archives and context

(setv DEFAULT-ARCHIVE (os.path.join ".taskdagger" "contract-archive")
      GLOBAL-VALUE-FLAGS #("--suite" "--dag" "--archive"))

(defn archive-paths [root flags env]
  "Archive read paths: flags, then TASKDAGGER_ARCHIVE entries, then ROOT's default; duplicates dropped."
  (when (not (isinstance flags #(list tuple)))
    (raise (TypeError f"flags must be a list, got {(. (type flags) __name__)}")))
  (setv env (check-env env))
  (setv from-env (lfor p (.split (.get env "TASKDAGGER_ARCHIVE" "") os.pathsep) :if p p)
        out [])
  (for [p (+ (list flags) from-env [(os.path.join root (records-path root DEFAULT-ARCHIVE))])]
    (when (not-in p out) (.append out p)))
  (tuple out))

(defn archive-warnings [paths]
  (lfor p paths :if (and (os.path.exists p) (not (os.path.isdir p)))
        (diag "CL005" "archive path is not a directory" p "warning")))

(defn source-diags [ns root dag]
  (cond (and (getattr ns "suite" None) dag (getattr ns "dag" None)) [(diag "CL004" "suite and legacy DAG both given" root)]
        (and dag (not (os.path.isfile dag))) [(diag "CL003" "legacy DAG file not found" dag)]
        (and (not dag) (not (os.path.isdir root))) [(diag "CL002" "suite root not found" root)]
        True []))

(setv DESIGN-DIR "design" ROOT-FILE "suite.tdg" LEGACY-RUN-SUFFIX "-progress")

(defn find-root []
  "The suite root seen from the working directory (the project directory, dc-fix6-D S3): ./design when ./design/suite.tdg exists, else '.' (./suite.tdg)."
  (if (os.path.isfile (os.path.join DESIGN-DIR ROOT-FILE)) DESIGN-DIR "."))

(defn legacy-root [dag]
  "The run root of a legacy DAG: DIR/STEM-progress beside the dag file, as v2 kept STEM-progress.json beside it, so a
  legacy run never reads or writes the run state of a suite in the working directory (dc-fix6-D, r6d-12)."
  (setv [stem _] (os.path.splitext (os.path.basename dag)))
  (os.path.join (os.path.dirname dag) (+ stem LEGACY-RUN-SUFFIX)))

(defn make-ctx [ns env]
  "#(Ctx diags) from parsed global options and the environment: root is --suite, else the legacy run root of the DAG, else find-root."
  (setv env (check-env env))
  (setv dag (or (getattr ns "dag" None) (.get env "TASKDAGGER_FILE"))
        root (or (getattr ns "suite" None) (if dag (legacy-root dag) (find-root)))
        archives (archive-paths root (or (getattr ns "archive" None) []) env))
  #((Ctx root dag archives (bool (getattr ns "sexp" False)) env)
    (+ (source-diags ns root dag) (archive-warnings (cut archives 0 -1)))))

;; ---------------------------------------------------------------- upward needs (dc-tier-direction)

(defn row-fields [row]
  (dfor i (range 2 (- (len row) 1) 2) :if (isinstance (get row i) Kw) (str (get row i)) (get row (+ i 1))))

(defn output-rows [model generator]
  "Keyword fields of each root :outputs row whose :generator is GENERATOR."
  (setv suite (next (gfor f model.forms :if (and (= f.head "suite") (is f.parent None)) f) None)
        rows (or (and suite (field suite "outputs")) []))
  (lfor r rows
        :if (and (isinstance r SList) r (= (str (get r 0)) "output"))
        :setv kv (row-fields r)
        :if (= (str (.get kv "generator" "")) generator)
        kv))

(defn has-entry? [form]
  (setv iface (field form "interface"))
  (and (isinstance iface SList) (any (gfor x iface (and (isinstance x Kw) (= (str x) "entry"))))))

(defn stub-ids [model]
  "Ids of contracts with an :entry and fixtures, in load order."
  (lfor f model.forms :if (and (= f.head "contract") (is-not (field f "fixtures") None) (has-entry? f)) f.id))

(defn stubs-generator [model]
  "Fixture stubs (c-stubs generate-stub, Python) under each c-stubs :outputs row's path."
  (dfor row (output-rows model "c-stubs") id (stub-ids model)
        (os.path.normpath (os.path.join (str (get row "path")) f"{id}.py")) (generate-stub model id "python")))

(defn project-manifest [model]
  "The manifest of MODEL's root (c-manifest load-manifest: defaults < base layer), so expanded orders follow the
  project's settings exactly as the work-order command does; defaults when the root is not a folder."
  (if (and model.root (os.path.isdir model.root))
      (get (load-manifest model.root) 0)
      (defaults)))

(defn work-orders-generator [model]
  "Every work order and the index (c-workorder work-orders: tier folders plus index.md) under each c-workorder :outputs row's path."
  (setv rows (output-rows model "c-workorder"))
  (when (not rows) (return {}))
  (setv [plan _] (derive-plan model) orders (work-orders model plan (project-manifest model)
                                                       (template-text model "t-work-order")))
  (dfor row rows [rel text] (.items orders)
        (os.path.normpath (os.path.join (str (get row "path")) rel)) text))

(defn command-rows [text]
  "#(name purpose) of each three-column command row '| `NAME` | ARGS | PURPOSE |' in TEXT."
  (lfor line (.splitlines text)
        :if (.startswith line "| `")
        :setv cells (lfor c (.split (.strip (.strip line) "|") " | ") (.strip c))
        :if (= (len cells) 3)
        #((.strip (get cells 0) "`") (get cells 2))))

(defn hy-str [text]
  (+ "\"" (.replace (.replace (str text) "\\" "\\\\") "\"" "\\\"") "\""))

(defn purposes-text [model]
  "Source of commands/purposes.hy: every command row of the tree's rule texts (the tools doc's command tables), first
  row per name wins, in tree order."
  (setv out {})
  (for [r (of-head model "rule") [name purpose] (command-rows (str (or (field r "text") "")))]
    (when (not-in name out) (setv (get out name) purpose)))
  (+ "\"One-line purpose of every command and alias, for the --help command table. Generated by taskdagger expand from the\n"
     "command tables of the tools doc rules (the root's :outputs row with generator c-cli); never edit by hand (L601).\"\n\n"
     "(setv PURPOSES {\n"
     (.join "" (gfor [n p] (.items out) f"  {(hy-str n)} {(hy-str p)}\n"))
     "})\n"))

(defn purposes-generator [model]
  "commands/purposes.hy at each c-cli :outputs row's path, from the tree's command tables (purposes-text)."
  (dfor row (output-rows model "c-cli") (os.path.normpath (str (get row "path"))) (purposes-text model)))

(defn views-generator [model]
  "Every view the root declares (c-derive rendered), when a c-derive :outputs row exists."
  (if (output-rows model "c-derive") (get (rendered model.root) 0) {}))

(defn read-file [path]
  (with [f (open path :encoding "utf-8")] (.read f)))

(defn cite-matcher [text quote]
  "c-base's match-quote effect (text, quote) -> verdict, over c-cite match-quote (quote, text) -> bool."
  (if (match-quote quote text) "ok" "mismatch"))

(defn fetch-text [url]
  "c-base's fetch effect: the page text of URL (c-cite default-fetch gives status and text)."
  (get (default-fetch url) 1))

(setv GENERATORS #(stubs-generator work-orders-generator views-generator purposes-generator)
      EFFECTS {"fetch" fetch-text "clock" utc-now "read-file" read-file "match-quote" cite-matcher "gloss" render-gloss})

;; ---------------------------------------------------------------- the command table

(defn merge-handlers [tables]
  "Union of HANDLERS tables; CliError CL009 when a name appears twice."
  (setv out {})
  (for [t tables [name h] (.items t)]
    (when (in name out) (raise (CliError "CL009" f"duplicate handler name {name}")))
    (setv (get out name) h))
  out)

(defn merge-specs [modules attr]
  (setv out {})
  (for [m modules] (.update out (getattr m attr {})))
  out)

(import taskdagger.commands.query :as cmd-query
        taskdagger.commands.contract :as cmd-contract
        taskdagger.commands.exec :as cmd-exec
        taskdagger.commands.suite :as cmd-suite
        taskdagger.commands.purposes [PURPOSES])

(setv MODULES [cmd-query cmd-contract cmd-exec cmd-suite]
      COMMANDS (merge-handlers (lfor m MODULES m.HANDLERS))
      ARGS (merge-specs MODULES "ARGS")
      VIEWS (merge-specs MODULES "VIEWS"))

;; ---------------------------------------------------------------- parsing

(defn add-globals [p [suppress False]]
  (setv d (if suppress {"default" argparse.SUPPRESS} {}))
  (.add-argument p "--suite" #** d)
  (.add-argument p "--dag" #** d)
  (.add-argument p "--archive" :action "append" #** (or d {"default" []}))
  (.add-argument p "--sexp" :action "store_true" #** d)
  (.add-argument p "-v" :action "count" #** (or d {"default" 0}))
  p)

(defn global-parser []
  "The parser of global options alone."
  (add-globals (argparse.ArgumentParser :prog "taskdagger" :add-help False)))

(defn command-table []
  "The --help epilog: every command name and its one-line purpose, from COMMANDS."
  (+ "commands:\n"
     (.join "\n" (gfor n (sorted COMMANDS) (.rstrip f"  {n :<18} {(.get PURPOSES n "")}")))))

(defn build-parser []
  (setv p (add-globals (argparse.ArgumentParser :prog "taskdagger"
                                                :description "Contract-based task DAG toolchain."
                                                :epilog (command-table)
                                                :formatter-class argparse.RawDescriptionHelpFormatter)))
  (setv sub (.add-subparsers p :dest "command" :metavar "COMMAND"))
  (for [name (sorted COMMANDS)]
    (setv sp (add-globals (.add-parser sub name) :suppress True))
    (for [[flags kw] (.get ARGS name [])]
      (.add-argument sp #* flags #** kw)))
  p)

(defn find-command [argv]
  "The first token that is neither a global option nor its value, else None."
  (setv skip False)
  (for [a argv]
    (cond skip (setv skip False)
          (in a GLOBAL-VALUE-FLAGS) (setv skip True)
          (.startswith a "-") None
          True (return a)))
  None)

(defn parse [argv stdout]
  "#(namespace None) or #(None exit-or-Result) for help and usage errors."
  (setv cmd (find-command argv) err (io.StringIO))
  (when (and cmd (not-in cmd COMMANDS))
    (return #(None (Result 2 None #((diag "CL001" f"unknown command {cmd}" cmd))))))
  (try
    (with [_ (contextlib.redirect-stdout stdout) __ (contextlib.redirect-stderr err)]
      (setv ns (.parse-args (build-parser) argv)))
    (except [e SystemExit]
      (return #(None (if (= e.code 0) 0
                         (Result 2 None #((diag "CL007" (.strip (.getvalue err)))))))))
    (else (when (is ns.command None)
            (return #(None (Result 2 None #((diag "CL007" "a command is required"))))))))
  #(ns None))

;; ---------------------------------------------------------------- output

(defn default-view [data]
  (cond (is data None) ""
        (isinstance data str) data
        (and (isinstance data #(list tuple)) (not (isinstance data SList)))
        (.join "\n" (gfor x data (if (isinstance x str) x (sexp-text x))))
        True (sexp-text data)))

(defn or-default [view data]
  "VIEW's text for DATA; the default view when there is no VIEW or it returns None; 'none' for an empty list or dict."
  (setv text (if view (view data) None))
  (cond (is-not text None) text
        (and (isinstance data #(list tuple dict)) (not data)) "none"
        True (default-view data)))

(defn final-exit [result]
  (if (and (= result.exit 0) (has-errors (list result.diagnostics))) 1 result.exit))

(defn result-form [result code diags]
  "(result :data D :diagnostics (DIAG ...) :exit N), each DIAG a keyword list."
  (SList [(Sym "result") (Kw "data") (to-data (plain result.data))
          (Kw "diagnostics") (to-data (lfor d diags (to-plist d)))
          (Kw "exit") (to-data code)]))

(defn emit [result as-sexp view stdout [stderr None]]
  "Write RESULT as one s-expression to STDOUT, or its text view to STDOUT and sorted diagnostics to STDERR; the final exit code."
  (when (not (isinstance result Result))
    (raise (TypeError f"result must be a Result, got {(. (type result) __name__)}")))
  (setv code (final-exit result) diags (sort-diags (list result.diagnostics)))
  (if as-sexp
      (.write stdout (+ (write-canonical (result-form result code diags)) "\n"))
      (do (setv text (or-default view result.data))
          (when text (.write stdout (+ (.rstrip text "\n") "\n")))
          (for [d diags] (.write (or stderr sys.stderr) (+ (format-text d) "\n")))))
  code)

;; ---------------------------------------------------------------- main

(defn wants-sexp [argv]
  (in "--sexp" argv))

(setv CODE-RE (re.compile r"[A-Z]{1,3}[0-9]{3}"))

(defn coded? [e]
  "True when E carries a taskdagger diagnostic code (.code like Y002 or W003): a library refusal, not a defect."
  (and (isinstance (getattr e "code" None) str) (bool (.fullmatch CODE-RE e.code))))

(defn run-handler [handler ns ctx]
  "The handler's Result; unusable legacy input is the user error CS007 (subject = the file); an exception that carries
  a diagnostic code is that diagnostic (its code and message, subject its .subject or the command; dc-fix6-D, r6d-17);
  any other exception CL006."
  (try (handler ns ctx)
       (except [e LegacyInputError]
         (Result 1 None #((diag e.code (str e) e.path))))
       (except [e Exception]
         (Result 1 None #((if (coded? e)
                              (diag e.code (str e) (or (getattr e "subject" None) ns.command))
                              (diag "CL006" f"{(. (type e) __name__)}: {e}" ns.command)))))))

(defn inject-upward [ns]
  "Hand the handlers this tier's GENERATORS and EFFECTS through their arguments (dc-tier-direction)."
  (setv ns.generators GENERATORS ns.effects EFFECTS)
  ns)

(defn importable-cwd []
  "Put the working directory (the suite's project root) at the front of sys.path when neither it nor '' is there, as
  python -m does, so the console script imports a project's fixture modules (tests.adapters.*) the same way."
  (setv cwd (os.getcwd))
  (when (and (not-in cwd sys.path) (not-in "" sys.path))
    (.insert sys.path 0 cwd)))

(defn main [[argv None] [env None] [stdout None] [stderr None]]
  "Parse ARGV, build the context, run the handler, print, return the exit code."
  (when (and (is-not argv None) (not (isinstance argv #(list tuple))))
    (raise (TypeError f"argv must be a list of strings, got {(. (type argv) __name__)}")))
  (importable-cwd)
  (setv argv (list (if (is argv None) (cut sys.argv 1 None) argv))
        env (check-env (if (is env None) (dict os.environ) env))
        stdout (or stdout sys.stdout)
        stderr (or stderr sys.stderr))
  (setv [ns early] (parse argv stdout))
  (when (is-not early None)
    (return (if (isinstance early Result) (emit early (wants-sexp argv) None stdout stderr) early)))
  (setv [ctx cdiags] (make-ctx ns env))
  (when (has-errors cdiags)
    (return (emit (Result 1 None (tuple cdiags)) ctx.as-sexp None stdout stderr)))
  (setv r (run-handler (get COMMANDS ns.command) (inject-upward ns) ctx))
  (emit (Result r.exit r.data (+ (tuple cdiags) (tuple r.diagnostics))) ctx.as-sexp (.get VIEWS ns.command) stdout stderr))
