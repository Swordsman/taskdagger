;; c-multiedit fixture adapters: each runs the tool in a fresh temp dir and returns plain data.
(import contextlib
        hashlib
        io
        os
        re
        subprocess
        sys
        tempfile
        taskdagger.multiedit :as me)

(setv TOOL (os.path.abspath (os.path.join (os.path.dirname me.__file__) "multiedit.py")))

(defn write-file [path text]
  (with [f (open path "w" :encoding "utf-8" :newline "")] (.write f text)))

(defn read-file [path]
  (with [f (open path :encoding "utf-8" :newline "")] (.read f)))

(defn [contextlib.contextmanager] in-temp-dir []
  "Run the body with cwd in a fresh temp dir, restoring cwd after."
  (setv old (os.getcwd))
  (with [tmp (tempfile.TemporaryDirectory)]
    (os.chdir tmp)
    (try (yield tmp) (finally (os.chdir old)))))

(defn stage-edits [m edits]
  (for [[idx subidx start end text] edits]
    (.edit m idx subidx start text end)))

(defn me-edit [text edits]
  (with [_ (in-temp-dir)]
    (write-file "f.txt" text)
    (setv m (me.MultiEdit :granularity 10))
    (.read m "f.txt")
    (stage-edits m edits)
    (.apply m)
    (read-file "f.txt")))

(defn diff-lines [diff]
  (lfor l (.splitlines diff)
        :if (and (re.match r"^[+-]" l) (not (re.match r"^(\+\+\+|---) " l)))
        l))

(defn me-dry-run [text edits]
  (with [_ (in-temp-dir)]
    (write-file "f.txt" text)
    (setv m (me.MultiEdit :granularity 10))
    (.read m "f.txt")
    (stage-edits m edits)
    (setv report (.apply m :dry-run True))
    {"unchanged" (= (read-file "f.txt") text)
     "diff-lines" (diff-lines report.diff)
     "near" []}))

(defn order-text [path digest]
  (.join "\n" ["# Work order: x" "" "## Files" "| path | lines | anchor | sha256 | short | modified (UTC) |"
               "|---|---|---|---|---|---|" f"| {path} | 1-1 | start | {digest} | {(cut digest 0 16)} | t |" ""]))

(defn stderr-code [text]
  (setv m (re.search r"\bME\d{3}\b" text))
  (if m (.group m 0) None))

(defn run-main [argv stdin]
  "Call me.main in process with stdin text; returns (exit, stdout, stderr)."
  (setv out (io.StringIO) err (io.StringIO) saved sys.stdin)
  (setv sys.stdin (io.StringIO stdin))
  (try
    (with [_ (contextlib.redirect-stdout out) __ (contextlib.redirect-stderr err)]
      (setv code (me.main argv)))
    (finally (setv sys.stdin saved)))
  #(code (.getvalue out) (.getvalue err)))

(defn me-work-order [hash file [no-order False] [api False]]
  (with [_ (in-temp-dir)]
    (write-file "a.txt" "a\n")
    (setv digest (if (= (str hash) "actual")
                     (me.sha256-file "a.txt")
                     (.hexdigest (hashlib.sha256 b"zzz"))))
    (setv order (if no-order "absent-order.md" "order.md"))
    (when (not no-order) (write-file order (order-text "a.txt" digest)))
    (if api
        (do (setv m (me.MultiEdit)) (.use-work-order m order) None)
        (do (setv [code _ err] (run-main ["edit" "--work-order" order (str file)]
                                         "(edits (edit :block 0 :start \"a\" :text \"A\"))"))
            {"exit" code "code" (stderr-code err)}))))

(defn op-of [items]
  (setv [kind #* rest] items)
  (if (= kind "edit")
      (do (setv [path idx subidx start end text] rest)
          (me.Op "edit" path :subidx subidx :start start :end end :text text))
      (me.Op kind #* rest)))

(defn tree-pairs [root]
  (sorted (gfor [d _ files] (os.walk root) f files
                :if (not (in ".multiedit" d))
                (do (setv p (os.path.relpath (os.path.join d f) root))
                    [p (read-file (os.path.join d f))]))))

(defn me-transact [ops]
  (with [tmp (in-temp-dir)]
    (write-file "a.txt" "a\n")
    (me.transact (lfor o ops (op-of o)))
    (tree-pairs ".")))

(defn me-session [touch cmd]
  (with [_ (in-temp-dir)]
    (write-file "a.txt" "a\n")
    (setv m (me.MultiEdit :session "s1"))
    (.read m "a.txt")
    (when touch (write-file "a.txt" "changed\n"))
    (if (= (str cmd) "edit")
        (do (.edit m 0 0 "a" "A") [])
        (do (setv [_ out __] (run-main ["stale" "--session" "s1"] ""))
            (.splitlines out)))))

(defn me-pipe [[lines 0] [missing False] [raw-argv None]]
  (when (is-not raw-argv None) (return (me.main raw-argv)))
  (with [_ (in-temp-dir)]
    (when (not missing) (write-file "big.txt" (* (+ (* "x" 99) "\n") lines)))
    (setv proc (subprocess.Popen [sys.executable TOOL "read" "big.txt"]
                                 :stdout subprocess.PIPE :stderr subprocess.PIPE)
          head (subprocess.Popen ["head" "-n" "1"] :stdin proc.stdout :stdout subprocess.PIPE))
    (.close proc.stdout)
    (.communicate head :timeout 60)
    (setv err (.decode (.read proc.stderr)))
    (.close proc.stderr)
    {"exit" (.wait proc :timeout 60)
     "stderr-lines" (len (.splitlines err))
     "code" (stderr-code err)}))

(defn pytest-file [path]
  (when (not (os.path.isfile path)) (raise (FileNotFoundError path)))
  (setv r (subprocess.run [sys.executable "-m" "pytest" "-q" "-p" "no:cacheprovider" path]
                          :capture-output True :text True))
  (setv m (re.search r"(\d+) failed" r.stdout))
  {"failed" (cond m (int (.group m 1)) (= r.returncode 0) 0 True 1)})
