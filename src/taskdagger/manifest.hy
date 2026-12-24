"Loads manifest layers from .taskdagger, merges them over defaults, validates them, answers per-task settings and gates."

(import copy
        hy
        fnmatch [fnmatchcase]
        importlib
        os
        pathlib [Path]
        taskdagger.diag [Diagnostic]
        taskdagger.reader [read-file ReadError]
        taskdagger.nodes [Kw SList]
        taskdagger.tree [records-dir]
        taskdagger.vocab [load-vocab check-form])

(setv CONCAT-KEYS (frozenset ["human-gates" "task-overrides"])
      PATH-SETTINGS ["stubs.output-path" "fixture-runner.report-path" "wash.record-path"]
      ;; (dotted key, minimum, maximum or None) for N003
      RANGES [["concurrency.max-chunks-building" 1 None] ["concurrency.max-tasks-per-chunk" 1 None]
              ["concurrency.global-max-in-progress" 1 None]
              ["retry.max" 0 None] ["retry.backoff-seconds" 0 None] ["retry.max-total-failures" 1 None]
              ["retry.checkpoint-interval" 1 None]
              ["quality.threshold" 0 100]
              ["fixture-runner.timeout-seconds" 1 None] ["fixture-runner.max-retries" 0 None]
              ["design.recursion-depth-limit" 1 None]])

;; ---------------------------------------------------------------- defaults and access

(defn defaults []
  "The default manifest, a fresh dict each call."
  {"version" 3 "environment" "development" "readiness" "parallel"
   "enforcement" {"mode" "validated" "chunk-gate" "contract" "start-on-observed" False
                  "drift-policy" "notify" "per-contract" {}}
   "concurrency" {"max-chunks-building" 4 "max-tasks-per-chunk" 8 "global-max-in-progress" 16}
   "retry" {"max" 3 "backoff-seconds" 30 "max-total-failures" 10 "checkpoint-interval" 1}
   "quality" {"threshold" 50}
   "stubs" {"enabled" False "languages" [] "output-path" ".taskdagger/stubs" "style" "typed-placeholder"
            "include-fixtures" False "overwrite" "if-contract-changed"}
   "fixture-runner" {"runner" "taskdagger" "args" [] "timeout-seconds" 120 "failure-behavior" "fail-chunk"
                     "max-retries" 2 "report-path" ".taskdagger/fixture-reports"}
   ;; the core has no wash budget or counts; those are v2-wash preset options (c-wash-presets).
   "wash" {"design" True "blueprint" True "executor" True "worker" False "record-path" ".taskdagger/wash"
           "slot" ["preset" "v2-wash"] "options" []}
   "design" {"sources" "ask" "recursion-depth-limit" 3 "decomposition-mode" "inline"}
   "drone" {"default-provider" None "providers" {} "eligible-tiers" []}
   "human-gates" []
   "task-overrides" []
   "file-index" {"enabled" False "include" [] "entries" {}}
   "log" {"sink" "records"}
   "secrets" {"resolve" "env"}
   "health-checks" {}
   "notify" {"sink" "none" "on" ["gate" "stuck" "failed"]}})

(setv PROVIDER-DEFAULTS {"requests-per-minute" 0}
      HEALTH-DEFAULTS {"before" "dispatch" "on-fail" "halt"})

(defn get-setting [manifest key]
  "Value at the dotted KEY path of MANIFEST; KeyError for an unknown key."
  (setv v manifest)
  (for [part (.split key ".")]
    (when (not (and (isinstance v dict) (in part v)))
      (raise (KeyError key)))
    (setv v (get v part)))
  v)

(setv RECORDS-PREFIX ".taskdagger")

(defn records-path [root value]
  "ROOT-relative path for the path setting VALUE: a leading .taskdagger means RECORDS (cv-records), the directory
  the root's (records :dir ...) names; any other VALUE is already ROOT-relative and comes back unchanged."
  (when (not (and (isinstance root str) (isinstance value str)))
    (raise (TypeError f"records-path needs str root and value, got {(. (type root) __name__)} and {(. (type value) __name__)}")))
  (setv v (.rstrip value "/"))
  (cond (= v RECORDS-PREFIX) (records-dir root)
        (.startswith v (+ RECORDS-PREFIX "/")) (+ (.rstrip (records-dir root) "/") (cut v (len RECORDS-PREFIX) None))
        True v))

(defn has-setting? [manifest key]
  (try (do (get-setting manifest key) True)
       (except [KeyError] False)))

;; ---------------------------------------------------------------- merging

(defn concat-key? [k]
  "True for the list keys whose layers concatenate (kebab or snake spelling)."
  (and (isinstance k str) (in (.replace k "_" "-") CONCAT-KEYS)))

(defn merge-two [low high]
  "A new dict: HIGH deep-merged over LOW."
  (setv out (copy.deepcopy low))
  (for [[k v] (.items high)]
    (setv old (.get out k))
    (setv (get out k)
          (cond (and (isinstance old dict) (isinstance v dict)) (merge-two old v)
                (and (concat-key? k) (isinstance old list) (isinstance v list)) (+ old (copy.deepcopy v))
                True (copy.deepcopy v))))
  out)

(defn merge-layers [layers]
  "Deep merge of LAYERS, lowest first; lists and scalars replace, gate and override lists concatenate."
  (setv out {})
  (for [layer layers]
    (when (not (isinstance layer dict))
      (raise (TypeError f"manifest layer must be a dict, got {(. (type layer) __name__)}")))
    (setv out (merge-two out layer)))
  out)

;; ---------------------------------------------------------------- node -> dict

(setv KEYED {"contract-mode" (fn [f] (get f "mode"))
             "provider" (fn [f] (| PROVIDER-DEFAULTS f))
             "health-check" (fn [f] (| HEALTH-DEFAULTS f))
             "file-entry" (fn [f] f)})

(defn sexpr-value [node]
  "Plain value of a free s-expression setting: a list becomes a list, a keyword list a dict, an atom a str or int."
  (cond (isinstance node list)
        (if (and node (all (gfor [i x] (enumerate node) (= (isinstance x Kw) (= (% i 2) 0)))))
            (dfor j (range 0 (len node) 2) (str (get node j)) (sexpr-value (get node (+ j 1))))
            (lfor x node (sexpr-value x)))
        (isinstance node int) (int node)
        True (str node)))

(defn form-parts [vocab node]
  "#(args fields) of a vocabulary-clean form NODE, field values converted."
  (setv spec (get vocab.forms (str (get node 0))) args [] fields {} items (cut node 1 None) i 0)
  (while (and (< i (len items)) (not (isinstance (get items i) Kw)))
    (.append args (str (get items i)))
    (+= i 1))
  (for [j (range i (len items) 2)]
    (setv name (str (get items j)))
    (setv (get fields name) (convert vocab (. (get spec.fields name) type) (get items (+ j 1)))))
  #(args fields))

(defn form-value [vocab node]
  (setv [args fields] (form-parts vocab node) head (str (get node 0)))
  (cond (= head "human-gate") (| {"pattern" (get args 0)} fields)
        (= head "task-override") {"pattern" (get args 0) "settings" fields}
        True fields))

(defn convert-list [vocab elem node]
  (if (and (= (get elem 0) "form") (all (gfor h (get elem 1) (in h KEYED))))
      (dfor x node
            :setv [args fields] (form-parts vocab x)
            (get args 0) ((get KEYED (str (get x 0))) fields))
      (lfor x node (convert vocab elem x))))

(defn convert [vocab type node]
  "Python value of NODE for vocabulary TYPE."
  (setv k (get type 0))
  (cond (= k "int") (int node)
        (= k "bool") (= node "true")
        (= k "list") (convert-list vocab (get type 1) node)
        (= k "form") (form-value vocab node)
        (= k "sexpr") (sexpr-value node)
        True (str node)))

;; ---------------------------------------------------------------- loading

(defn manifest-files [root]
  "RECORDS/manifest.tdg then RECORDS/manifests/*.tdg sorted, those that exist (RECORDS = c-tree records-dir)."
  (setv td (/ (Path root) (records-dir root)) one (/ td "manifest.tdg"))
  (+ (if (.is-file one) [one] [])
     (sorted (.glob (/ td "manifests") "*.tdg"))))

(defn read-layers [vocab files]
  "#(layers diags): one {name kind layer pos} per clean manifest form."
  (setv layers [] diags [])
  (for [f files]
    (try (setv nodes (read-file (str f)))
         (except [e ReadError]
           (.append diags (Diagnostic e.code "error" e.message :pos e.pos :subject (str f.name)))
           (continue)))
    (for [n nodes]
      (setv found (check-form vocab n (frozenset ["manifest"])))
      (if found
          (.extend diags found)
          (do (setv [args fields] (form-parts vocab n) kind (.pop fields "kind"))
              (.append layers {"name" (get args 0) "kind" kind "layer" fields "pos" n.pos})))))
  #(layers diags))

(defn select-layers [layers profile]
  "#(chosen diags): base then the selected profile; N001 N002 N005."
  (setv diags [] seen (set) bases (lfor l layers :if (= (get l "kind") "base") l))
  (for [l layers]
    (when (in (get l "name") seen)
      (.append diags (Diagnostic "N005" "error" f"duplicate manifest name {(get l "name")}"
                                 :pos (get l "pos") :subject (get l "name"))))
    (.add seen (get l "name")))
  (for [b (cut bases 1 None)]
    (.append diags (Diagnostic "N002" "error" f"more than one base manifest: {(get b "name")}"
                               :pos (get b "pos") :subject (get b "name"))))
  (setv chosen (lfor b (cut bases None 1) (get b "layer")))
  (when (is-not profile None)
    (setv match (lfor l layers :if (and (= (get l "kind") "profile") (= (get l "name") profile)) l))
    (if match
        (.append chosen (get (get match 0) "layer"))
        (.append diags (Diagnostic "N001" "error" f"profile {profile} not found" :subject profile))))
  #(chosen diags))

(defn load-manifest [root [profile None] [cli None] [vocab None]]
  "#(manifest diags): defaults < base < profile < CLI, then validated. FileNotFoundError when ROOT is missing."
  (when (not (os.path.isdir root))
    (raise (FileNotFoundError f"manifest root not found: {root}")))
  (setv vocab (or vocab (load-vocab))
        [layers read-diags] (read-layers vocab (manifest-files root))
        [chosen select-diags] (select-layers layers profile)
        manifest (merge-layers (+ [(defaults)] chosen [(or cli {})])))
  #(manifest (+ read-diags select-diags (validate-manifest manifest))))

;; ---------------------------------------------------------------- validation

(defn subject-of [key] (.replace key "." " "))

(defn check-ranges [m]
  (setv out [])
  (for [[key lo hi] RANGES :if (has-setting? m key)]
    (setv v (get-setting m key))
    (when (or (isinstance v bool) (not (isinstance v int)) (< v lo) (and (is-not hi None) (> v hi)))
      (.append out (Diagnostic "N003" "error"
                               f"{key} = {v !r} out of range (min {lo}{(if (is hi None) "" f", max {hi}")})"
                               :subject (subject-of key)))))
  out)

(defn check-concurrency [m]
  (setv c (.get m "concurrency" {}) per (.get c "max-tasks-per-chunk") glob (.get c "global-max-in-progress"))
  (if (and (isinstance per int) (isinstance glob int) (> per glob))
      [(Diagnostic "N004" "error" f"max-tasks-per-chunk {per} exceeds global-max-in-progress {glob}"
                   :subject "concurrency")]
      []))

(defn check-patterns [m]
  (lfor key ["human-gates" "task-overrides"]
        [i item] (enumerate (.get m key []))
        :if (not (and (isinstance item dict) (isinstance (.get item "pattern") str) (.get item "pattern")))
        (Diagnostic "N006" "error" f"empty {key} pattern" :subject f"{key}[{i}]")))

(defn check-providers [m]
  (setv d (.get m "drone" {}) known (set (.get d "providers" {})) out [] dp (.get d "default-provider"))
  (when (and (is-not dp None) (not-in dp known))
    (.append out (Diagnostic "N007" "error" f"drone default-provider {dp} not declared" :subject f"drone {dp}")))
  (for [[i o] (enumerate (.get m "task-overrides" [])) :if (isinstance o dict)]
    (setv p (.get (.get o "settings" {}) "drone-provider"))
    (when (and (is-not p None) (not-in p known))
      (.append out (Diagnostic "N007" "error" f"task-override provider {p} not declared"
                               :subject f"task-overrides[{i}] {p}"))))
  out)

(defn bad-path? [p]
  (and (isinstance p str) (or (.startswith p "/") (.startswith p "~") (.startswith p "\\")
                              (and (> (len p) 1) (= (get p 1) ":")))))

(defn check-paths [m]
  (lfor key PATH-SETTINGS
        :if (and (has-setting? m key) (bad-path? (get-setting m key)))
        (Diagnostic "N009" "error" f"{key} is an absolute or home path" :subject (subject-of key))))

(defn entry-string? [x]
  (and (isinstance x str) (= (.count x ":") 1) (all (.split x ":"))))

(defn program-entry [value]
  "The ENTRY of a (program ENTRY) setting value, else None; ... when the value is a malformed program form."
  (when (and (isinstance value list) value (= (get value 0) "program"))
    (return (if (and (= (len value) 2) (entry-string? (get value 1))) (get value 1) ...))))

(defn check-entries [m]
  "N011 for health-check entries and program sinks that are not module:function strings."
  (setv out [])
  (for [[name hc] (.items (.get m "health-checks" {}))]
    (when (not (and (isinstance hc dict) (entry-string? (.get hc "entry"))))
      (.append out (Diagnostic "N011" "error" f"health-check {name} entry is not a module:function string"
                               :subject name))))
  (for [key ["log.sink" "notify.sink" "secrets.resolve"] :if (has-setting? m key)]
    (when (is (program-entry (get-setting m key)) ...)
      (.append out (Diagnostic "N011" "error" f"{key} program is not a module:function string"
                               :subject (get (.split key ".") 0)))))
  out)

(defn importable? [entry]
  (setv [mod fn-name] (.split entry ":"))
  (try (hasattr (importlib.import-module mod) (hy.mangle fn-name))
       (except [Exception] False)))

(defn check-secrets [m]
  "N012 for each provider naming a :key while secrets.resolve is a program that cannot be imported."
  (setv entry (program-entry (.get (.get m "secrets" {}) "resolve")))
  (if (or (is entry None) (is entry ...) (importable? entry))
      []
      (lfor [name p] (.items (.get (.get m "drone" {}) "providers" {}))
            :if (and (isinstance p dict) (.get p "key"))
            (Diagnostic "N012" "error" f"provider {name} names a key but secrets.resolve {entry} cannot be imported"
                        :subject name))))

(defn validate-manifest [manifest]
  "Diagnostics N003 N004 N006 N007 N009 N011 N012 for MANIFEST."
  (when (not (isinstance manifest dict))
    (raise (TypeError f"manifest must be a dict, got {(. (type manifest) __name__)}")))
  (+ (check-ranges manifest) (check-concurrency manifest) (check-patterns manifest)
     (check-providers manifest) (check-paths manifest) (check-entries manifest) (check-secrets manifest)))

;; ---------------------------------------------------------------- per-task answers

(defn provider-rounds [manifest provider]
  (.get (.get (get-setting manifest "drone.providers") provider {}) "max-rounds"))

(defn task-settings [manifest task-id [cli None]]
  "Flat settings for TASK-ID: manifest values, then matching task-overrides in order, then CLI."
  (when (not (isinstance task-id str))
    (raise (TypeError f"task id must be a str, got {(. (type task-id) __name__)}")))
  (setv s {"readiness" (get-setting manifest "readiness")
           "retry-max" (get-setting manifest "retry.max")
           "wash" (get-setting manifest "wash.worker")
           "drone" False
           "drone-provider" (get-setting manifest "drone.default-provider")
           "mode" (.get (get-setting manifest "enforcement.per-contract") task-id
                        (get-setting manifest "enforcement.mode"))}
        layers (+ (lfor o (get-setting manifest "task-overrides")
                        :if (fnmatchcase task-id (get o "pattern")) (.get o "settings" {}))
                  [(or cli {})]))
  (for [l layers] (.update s l))
  (when (not (any (gfor l layers (in "drone-max-rounds" l))))
    (setv (get s "drone-max-rounds") (provider-rounds manifest (get s "drone-provider"))))
  s)

(defn human-gates [manifest task-ids]
  "Sorted ids among TASK-IDS matching any human-gate pattern."
  (when (not (isinstance task-ids #(list tuple)))
    (raise (TypeError f"task ids must be a list, got {(. (type task-ids) __name__)}")))
  (setv pats (lfor g (get-setting manifest "human-gates") (get g "pattern")))
  (sorted (sfor i task-ids :if (any (gfor p pats (fnmatchcase i p))) i)))

;; ---------------------------------------------------------------- file index

(defn tree-files [root]
  "Sorted root-relative posix paths of files under ROOT, skipping hidden and cache directories."
  (setv out [])
  (for [[d dirs files] (os.walk root)]
    (setv (cut dirs) (sorted (gfor x dirs :if (not (or (.startswith x ".") (= x "__pycache__"))) x)))
    (for [f files]
      (.append out (.as-posix (.relative-to (/ (Path d) f) root)))))
  (sorted out))

(defn check-file-index [manifest root]
  "N008 for included files without an entry, N010 for entries naming missing files; () when disabled."
  (setv fi (get-setting manifest "file-index"))
  (when (not (.get fi "enabled" False)) (return []))
  (when (not (os.path.isdir root))
    (raise (FileNotFoundError f"file-index root not found: {root}")))
  (setv entries (.get fi "entries" {}) pats (.get fi "include" []))
  (+ (lfor f (tree-files root)
           :if (and (any (gfor p pats (fnmatchcase f p))) (not-in f entries))
           (Diagnostic "N008" "warning" f"{f} matches file-index include but has no entry" :subject f))
     (lfor p (sorted entries)
           :if (not (os.path.isfile (os.path.join root p)))
           (Diagnostic "N010" "error" f"file-index entry {p} names a missing file" :subject p))))
