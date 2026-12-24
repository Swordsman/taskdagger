"After-action reports: validation, scaffolding, filing, and compilation of findings into pre-wash checks."

(import dataclasses [dataclass]
        os
        re
        pathlib [Path]
        taskdagger.diag [Diagnostic]
        taskdagger.reader [read-text ReadError]
        taskdagger.nodes [Sym Kw Str Int SList]
        taskdagger.writer [write-canonical]
        taskdagger.vocab [load-vocab check-form]
        taskdagger.fsutil [find-suite-files resolve-in-root atomic-write utc-now]
        taskdagger.manifest [records-path])

(setv AAR-TYPES ["session" "milestone" "failure" "abandonment" "completion"]
      AAR-DIR ".taskdagger/aar"
      PLACEHOLDER "TODO"
      COUNT-FIELDS ["total-tasks" "completed" "skipped" "failed-then-recovered"
                    "total-contracts" "contracts-held" "contracts-renegotiated"])

(defclass [(dataclass :frozen True)] Check []
  "A compiled finding: a regular expression matched per line over suite files."
  #^ str finding
  #^ str pattern
  #^ str severity
  #^ tuple files)

;; ---------------------------------------------------------------- form access

(defn aar-head? [node]
  (and (isinstance node SList) node (isinstance (get node 0) Sym)
       (.startswith (str (get node 0)) "aar-")))

(defn finding? [node]
  (and (isinstance node SList) node (= (get node 0) "finding")))

(defn form-id [node]
  "First positional item as str, or None."
  (when (and (> (len node) 1) (not (isinstance (get node 1) Kw)))
    (str (get node 1))))

(defn field [node name [default None]]
  "Value of keyword field NAME in NODE (first occurrence), else DEFAULT."
  (for [i (range 1 (- (len node) 1))]
    (when (and (isinstance (get node i) Kw) (= (str (get node i)) name))
      (return (get node (+ i 1)))))
  default)

(defn int-field [node name]
  (setv v (field node name))
  (when (isinstance v Int) (int v)))

(defn resolve-clock [now]
  "NOW as a time string: None -> utc-now(), callable -> its result."
  (cond (is now None) (utc-now)
        (callable now) (now)
        True (str now)))

;; ---------------------------------------------------------------- validation

(defn err [code message subject]
  (Diagnostic code "error" message :subject subject))

(defn allowed-heads [vocab]
  (frozenset (gfor h vocab.forms :if (or (.startswith h "aar-") (= h "finding")) h)))

(defn check-count [name nodes]
  (setv n (len (lfor x nodes :if (aar-head? x) x)))
  (if (= n 1) []
      [(err "E001" f"{name} holds {n} aar-* forms, expected exactly one" name)]))

(defn check-findings-refs [nodes]
  (setv known (sfor x nodes :if (finding? x) (form-id x)) out [])
  (for [r (filter aar-head? nodes)]
    (setv refs (field r "findings"))
    (when (isinstance refs SList)
      (for [f refs :if (not-in (str f) known)]
        (.append out (err "E002" f"finding {f} is not defined in the same file" (str f))))))
  out)

(defn check-coverage [node]
  (setv cov (field node "coverage"))
  (when (not (isinstance cov SList)) (return []))
  (setv total (int-field cov "pools-total") a (int-field cov "tests-pass-only")
        b (int-field cov "verified-in-composition"))
  (if (and (is-not total None) (is-not a None) (is-not b None) (> (+ a b) total))
      [(err "E003" f"coverage {a} + {b} exceeds pools-total {total}" (form-id node))]
      []))

(defn check-milestone [node]
  (setv done (int-field node "completed") total (int-field node "total-tasks"))
  (if (and (is-not done None) (is-not total None) (> done total))
      [(err "E005" f"completed {done} exceeds total-tasks {total}" (form-id node))]
      []))

(defn regex-error [pattern]
  "None when PATTERN compiles, else the error text."
  (try (do (re.compile pattern) None)
       (except [e re.error] (str e))))

(defn check-detectors [nodes]
  (setv out [])
  (for [f (filter finding? nodes)]
    (setv d (field f "detector"))
    (when (isinstance d Str)
      (setv e (regex-error (str d)))
      (when e (.append out (err "E004" f"detector of {(form-id f)} is not a valid regex: {e}" (form-id f))))))
  out)

(defn placeholder? [v]
  "True when V is the scaffold placeholder, as a string, an id, or an item of a list."
  (cond (isinstance v SList) (any (gfor x v (and (isinstance x #(Str Sym)) (= (str x) PLACEHOLDER))))
        (isinstance v #(Str Sym)) (= (str v) PLACEHOLDER)
        True False))

(defn check-placeholders [nodes]
  "E006 for each field of a report still holding the scaffold placeholder."
  (lfor n nodes :if (aar-head? n)
        i (range 1 (- (len n) 1))
        :if (and (isinstance (get n i) Kw) (placeholder? (get n (+ i 1))))
        :setv subject f"{(form-id n)} {(str (get n i))}"
        (err "E006" f"field {subject} is still the scaffold placeholder" subject)))

(defn check-unnamed-findings [nodes]
  "E007 for a finding defined in a file whose report names it in no :findings, so a report files only the findings it
  states (dc-fix6-D, r6d-20); a file with no report is E001's case."
  (setv reports (lfor x nodes :if (aar-head? x) x)
        named (sfor r reports :setv refs (field r "findings") :if (isinstance refs SList) f refs (str f)))
  (if (not reports) []
      (lfor x nodes :if (and (finding? x) (not-in (form-id x) named))
            (err "E007" f"finding {(form-id x)} is not named in the report's :findings" (form-id x)))))

(defn semantic-checks [name nodes]
  (+ (check-count name nodes)
     (check-placeholders nodes)
     (check-findings-refs nodes)
     (check-unnamed-findings nodes)
     (lfor n nodes :if (= (get n 0) "aar-completion") d (check-coverage n) d)
     (lfor n nodes :if (= (get n 0) "aar-milestone") d (check-milestone n) d)
     (check-detectors nodes)))

(defn validate-one [vocab name text]
  (try (setv nodes (read-text text name))
       (except [e ReadError]
         (return [(Diagnostic e.code "error" e.message :pos e.pos :subject name)])))
  (setv allowed (allowed-heads vocab))
  (+ (lfor n nodes d (check-form vocab n allowed) d)
     (semantic-checks name (lfor n nodes :if (and (isinstance n SList) n) n))))

(defn validate-aar [texts [vocab None]]
  "V diagnostics plus E001-E005 for every AAR text in TEXTS {name: text}."
  (when (not (isinstance texts dict))
    (raise (TypeError f"texts must be a dict, got {(. (type texts) __name__)}")))
  (setv vocab (or vocab (load-vocab)))
  (lfor [name text] (.items texts) d (validate-one vocab name text) d))

;; ---------------------------------------------------------------- scaffolding

(defn placeholder [vocab type]
  "A node satisfying TYPE with a neutral value."
  (setv k (get type 0))
  (cond (= k "int") (Int 0)
        (= k "list") (if (= (get (get type 1) 0) "str") (SList [(Str PLACEHOLDER)]) (SList []))
        (= k "id") (Sym PLACEHOLDER)
        (= k "sym") (Sym PLACEHOLDER)
        (= k "enum") (Sym (get (get type 1) 0))
        (= k "bool") (Sym "false")
        (= k "form") (required-form vocab (get (get type 1) 0) [])
        True (Str PLACEHOLDER)))

(defn required-form [vocab head args [given None]]
  "(HEAD ARGS... :field value ...) with every required field, GIVEN values first."
  (setv items [(Sym head) #* args])
  (for [fs (.values (. (get vocab.forms head) fields)) :if fs.required]
    (.extend items [(Kw fs.name) (.get (or given {}) fs.name (placeholder vocab fs.type))]))
  (SList items))

(defn renegotiated-ids [state]
  "Contract ids that a break-contract event named."
  (sfor e (.get state "events" []) :if (= (.get e "kind") "break-contract") (.get e "contract")))

(defn state-counts [state]
  "The AAR count fields computed from a run state dict."
  (setv ts (list (.values (.get state "tasks" {}))) cs (.get state "contracts" {})
        reneg (& (renegotiated-ids state) (set cs)))
  {"total-tasks" (len ts)
   "completed" (sum (gfor t ts (= (get t "status") "completed")))
   "skipped" (sum (gfor t ts (= (get t "status") "skipped")))
   "failed-then-recovered" (sum (gfor t ts (and (= (get t "status") "completed") (> (.get t "attempts" 0) 1))))
   "total-contracts" (len cs)
   "chunks-total" (len (.get state "chunks" {}))
   "chunks-verified" (sum (gfor c (.values (.get state "chunks" {})) (= (.get c "status") "verified")))
   "contracts-held" (sum (gfor [i c] (.items cs) (and (= (.get c "maturity") "frozen") (not-in i reneg))))
   "contracts-renegotiated" (len reneg)})

(defn scaffold-aar [type id harness [now None] [vocab None] [state None]]
  "Canonical text of an aar-TYPE form with every required field filled; counts from STATE when given."
  (when (not-in type AAR-TYPES)
    (raise (ValueError f"unknown AAR type {type !r}; expected one of {AAR-TYPES}")))
  (setv vocab (or vocab (load-vocab))
        head f"aar-{type}"
        known (. (get vocab.forms head) fields)
        given {"generated-at" (Str (resolve-clock now)) "harness" (Str harness)})
  (when (is-not state None)
    (for [[k v] (.items (state-counts state)) :if (and (in k known) (= (get (. (get known k) type) 0) "int"))]
      (setv (get given k) (Int v))))
  (write-canonical (required-form vocab head [(Sym id)] given)))

;; ---------------------------------------------------------------- filing

(defn stamp-of [iso]
  "20261222T010203Z from 2026-12-22T01:02:03Z."
  (setv m (re.fullmatch r"(\d{4})-(\d\d)-(\d\d)T(\d\d):(\d\d):(\d\d)Z" iso))
  (when (not m) (raise (ValueError f"not a UTC ISO time: {iso !r}")))
  (.join "" [#* (cut (.groups m) 0 3) "T" #* (cut (.groups m) 3 6) "Z"]))

(defn aar-dir [root]
  "ROOT-relative AAR directory: AAR-DIR with .taskdagger read as the root's records dir (cv-records)."
  (records-path root AAR-DIR))

(defn file-aar [root text [now None] [vocab None]]
  "Validate TEXT, write it to ROOT/AAR-DIR/HARNESS/STAMP-ID.tdg, return that relative path."
  (setv diags (validate-aar {"<aar>" text} vocab))
  (when (any (gfor d diags (= d.severity "error")))
    (raise (ValueError (+ "invalid AAR: " (.join "; " (gfor d diags f"{d.code} {d.subject}"))))))
  (setv report (next (filter aar-head? (read-text text "<aar>")))
        rel (.join "/" [(aar-dir root) (str (field report "harness"))
                        f"{(stamp-of (resolve-clock now))}-{(form-id report)}.tdg"])
        full (resolve-in-root root rel))
  (os.makedirs (os.path.dirname full) :exist-ok True)
  (atomic-write full text)
  rel)

;; ---------------------------------------------------------------- findings -> checks

(defn compile-finding [node]
  (setv d (field node "detector"))
  (when (isinstance d Str)
    (setv e (regex-error (str d)))
    (when e (raise (ValueError f"finding {(form-id node)}: invalid detector regex: {e}")))
    (setv files (field node "files"))
    (Check (form-id node) (str d) (str (field node "severity" "warning"))
           (if (isinstance files SList) (tuple (map str files)) #()))))

(defn compile-findings [texts]
  "One Check per finding with a :detector, file then position order, first id wins."
  (when (not (isinstance texts dict))
    (raise (TypeError f"texts must be a dict, got {(. (type texts) __name__)}")))
  (setv out [] seen (set))
  (for [[name text] (.items texts) node (read-text text name) :if (finding? node)]
    (setv fid (form-id node))
    (when (not-in fid seen)
      (.add seen fid)
      (setv c (compile-finding node))
      (when c (.append out c))))
  out)

(defn glob-files [root patterns]
  "Sorted root-relative POSIX paths of files under ROOT matching any of PATTERNS."
  (setv base (Path root))
  (sorted (sfor p patterns f (.glob base p) :if (.is-file f) (.as-posix (.relative-to f base)))))

(defn in-aar-dir? [root rel]
  (setv d (aar-dir root))
  (or (= rel d) (.startswith rel (+ d "/"))))

(defn check-files [check root]
  "Files CHECK selects under ROOT, never those under AAR-DIR."
  (lfor rel (if check.files (glob-files root check.files) (find-suite-files root))
        :if (not (in-aar-dir? root rel)) rel))

(defn match-file [check root rel]
  (setv rx (re.compile check.pattern) out [])
  (with [f (open (os.path.join root rel) :encoding "utf-8")]
    (for [[i line] (enumerate f 1) :if (.search rx line)]
      (.append out (Diagnostic "E010" check.severity f"finding {check.finding} matches {rel}:{i}"
                               :subject f"{check.finding} {rel}:{i}"))))
  out)

(defn run-checks [checks root]
  "E010 per matching line of each check over the files it selects under ROOT."
  (when (not (os.path.isdir root))
    (raise (FileNotFoundError f"suite root not found: {root}")))
  (lfor c checks rel (check-files c root) d (match-file c root rel) d))
