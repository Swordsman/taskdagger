;; c-cli fixture adapters; the commands adapters reuse run-cli, run-codes and run-in-copy from here.
(import importlib
        io
        os
        shutil
        tempfile
        taskdagger.cli :as cli
        taskdagger.diag [Diagnostic]
        taskdagger.nodes [SList]
        taskdagger.reader [read-text]
        taskdagger.fixtures [from-data])

(setv HELP-PROBES #("ready" "freeze-contract" "record-evidence"))

(defn read-result [text]
  "The one (result :k v ...) s-expression on stdout as a dict of its keyword fields."
  (setv nodes (read-text text "<stdout>"))
  (assert (= (len nodes) 1) f"stdout holds {(len nodes)} forms, want one")
  (from-data (SList (cut (get nodes 0) 1 None))))

(defn run-cli [argv [env None]]
  "main with ARGV, ENV (default {}) and a StringIO stdout; (:exit N :out D), D read as one s-expression when --sexp was given, else the stdout text; for --help (:exit N :contains W), W the HELP-PROBES words found as command-table entries."
  (setv out (io.StringIO) code (cli.main argv (if (is env None) {} env) out (io.StringIO)) text (.getvalue out))
  (if (in "--help" argv)
      {"exit" code "contains" (lfor w HELP-PROBES :if (in f"\n  {w} " text) w)}
      {"exit" code "out" (if (in "--sexp" argv) (read-result text) text)}))

(defn run-codes [argv [env None]]
  "main with --sexp appended; (:exit N :codes C) with C the diagnostic codes in output order."
  (setv r (run-cli (+ (list argv) ["--sexp"]) env))
  {"exit" (get r "exit") "codes" (lfor d (get (get r "out") "diagnostics") (get d "code"))})

(defn replace-in [root edit]
  "Apply EDIT (FILE OLD NEW) under ROOT as a text replacement; AssertionError when OLD is absent."
  (setv [rel old new] edit path (os.path.join root rel))
  (with [f (open path :encoding "utf-8")] (setv text (.read f)))
  (assert (in old text) f"edit target {old !r} not in {rel}")
  (with [f (open path "w" :encoding "utf-8")] (.write f (.replace text old new 1))))

(defn run-in-copy [suite steps [edit None] [probe None]]
  "Copy SUITE to a temp dir and run each argv of STEPS there, from the copy as the working directory, so path arguments resolve in it (dc-fix6-D S3) (EDIT applied before the last); the last (:exit :codes). PROBE(root, last) may check the copy before it is removed."
  (when (not (isinstance steps #(list tuple)))
    (raise (TypeError f"steps must be a list, got {(. (type steps) __name__)}")))
  (with [tmp (tempfile.TemporaryDirectory)]
    (setv root (+ tmp "/suite") last None old (os.getcwd))
    (shutil.copytree suite root)
    (os.chdir root)
    (try
      (for [[i argv] (enumerate steps)]
        (when (and edit (= i (- (len steps) 1))) (replace-in root edit))
        (setv last (run-codes (+ (list argv) ["--suite" root]))))
      (finally (os.chdir old)))
    (when probe (probe root last))
    last))

(defn handler-names [module]
  (sorted (. (importlib.import-module f"taskdagger.commands.{module}") HANDLERS)))

(defn ctx-of [argv env [cwd None]]
  "(:dag D :diagnostics CODES) of make-ctx; with CWD run from that directory and add :root, the suite root found."
  (setv ns (.parse-args (cli.global-parser) argv) old (os.getcwd))
  (when cwd (os.chdir cwd))
  (try (setv [ctx diags] (cli.make-ctx ns env))
       (finally (os.chdir old)))
  (| {"dag" ctx.dag "diagnostics" (lfor d diags d.code)} (if cwd {"root" ctx.root} {})))

(defn emit-of [[exit 0] [data None] [diags #()] [out False] [raw None]]
  "emit of Result(EXIT, DATA, DIAGS as (code severity) pairs with message m); OUT is the s-expression flag. (:exit N :text STDOUT :err STDERR); RAW goes straight to emit."
  (setv stdout (io.StringIO))
  (if (is-not raw None)
      (cli.emit raw out None stdout (io.StringIO))
      (do (setv err (io.StringIO)
                r (cli.Result exit data (tuple (gfor [c s] diags (Diagnostic c s "m"))))
                code (cli.emit r out None stdout err))
          {"exit" code "text" (.getvalue stdout) "err" (.getvalue err)})))
