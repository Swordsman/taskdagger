"The suite's root form: what it reaches, in load order, and its records directory. Membership is reachability, never a glob."

(import os
        dataclasses [dataclass]
        pathlib [PurePosixPath]
        taskdagger.diag [Diagnostic]
        taskdagger.nodes [SList Sym Kw]
        taskdagger.reader [read-file ReadError]
        taskdagger.fsutil [find-suite-files]
        taskdagger.vocab [load-vocab check-form])

(setv ROOT-FILE "suite.tdg"
      DEFAULT-RECORDS ".taskdagger"
      DEFAULT-EXPANSION "expanded"
      DEFAULT-READER "hy"
      FREEZE-FILE "freezes.tdg")

(defclass [(dataclass :frozen True)] Root []
  "A suite root: its id, member files in load order, records dir, (path, render) views, expansion dir and source reader."
  #^ str id
  #^ tuple contains
  #^ str records-dir
  #^ tuple views
  (setv #^ str expansion-dir DEFAULT-EXPANSION)
  (setv #^ str reader DEFAULT-READER))

(defn error [code message subject [pos None]]
  (Diagnostic code "error" message :pos pos :subject subject))

(defn headed? [node head]
  (and (isinstance node SList) node (isinstance (get node 0) Sym) (= (str (get node 0)) head)))

(defn keyword-pairs [node]
  "Keyword -> value of NODE's keyword-value tail (first occurrence wins)."
  (setv out {} items (list node) i 1)
  (while (< i (len items))
    (setv x (get items i))
    (if (and (isinstance x Kw) (< (+ i 1) (len items)))
        (do (when (not-in (str x) out) (setv (get out (str x)) (get items (+ i 1))))
            (+= i 2))
        (+= i 1)))
  out)

(defn bad-path? [root rel seen]
  "True when REL is absolute, escapes ROOT, names the root file or repeats an entry of SEEN."
  (setv p (PurePosixPath rel))
  (or (.is-absolute p) (os.path.isabs rel)
      (= (os.path.normpath rel) ROOT-FILE)
      (in (os.path.normpath rel) seen)
      (do (setv base (os.path.normpath (os.path.abspath root))
                full (os.path.normpath (os.path.join base rel)))
          (!= (os.path.commonpath [base full]) base))))

(defn checked-paths [root items [must-exist False] [rel-root None]]
  "Kept paths and the M008/M009 diagnostics for ITEMS, a list of (rel, payload); paths are relative to REL-ROOT (default ROOT) and may not escape ROOT.
  Views pass the package root (ROOT's parent) as ROOT, so a view path may climb to it, as c-views allows."
  (setv kept [] diags [] seen #{} rel-root (or rel-root root))
  (for [[rel payload] items]
    (cond (bad-path? root (os.path.relpath (os.path.join rel-root rel) root) seen)
          (.append diags (error "M009" f"root path {rel} is absolute, escapes the root, is {ROOT-FILE} or repeats" rel))
          (and must-exist (not (os.path.isfile (os.path.join root rel))))
          (do (.add seen (os.path.normpath rel))
              (.append diags (error "M008" f"member {rel} names no file" rel)))
          True
          (do (.add seen (os.path.normpath rel))
              (.append kept #(rel payload)))))
  #(kept diags))

(defn string-items [node]
  (if (isinstance node SList) (lfor x node :if (isinstance x str) #((str x) None)) []))

(defn view-items [node]
  "(path, render) for each (view PATH :render R ...) in NODE."
  (if (isinstance node SList)
      (lfor v node :if (and (headed? v "view") (> (len v) 1))
            #((str (get v 1)) (str (.get (keyword-pairs v) "render" ""))))
      []))

(defn dir-of [suite field default]
  "The :dir of SUITE's (FIELD :dir D) sub-form, else DEFAULT."
  (setv sub (.get (keyword-pairs suite) field))
  (if (and (headed? sub field) (isinstance (.get (keyword-pairs sub) "dir") str))
      (str (get (keyword-pairs sub) "dir"))
      default))

(defn records-of [suite] (dir-of suite "records" DEFAULT-RECORDS))

(defn reader-of [suite]
  "The suite form's :reader as text: canonical when it says so, else hy."
  (if (= (str (.get (keyword-pairs suite) "reader" DEFAULT-READER)) "canonical") "canonical" DEFAULT-READER))

(defn bad-dir? [root rel reached]
  "True when the generated or records dir REL is absolute, escapes ROOT, is ROOT itself, or is or holds a REACHED file:
  output written there could overwrite or delete source."
  (setv base (os.path.normpath (os.path.abspath root))
        full (os.path.normpath (os.path.join base rel))
        d (os.path.normpath rel))
  (or (.is-absolute (PurePosixPath rel)) (os.path.isabs rel)
      (!= (os.path.commonpath [base full]) base)
      (= full base)
      (any (gfor f reached (under? (os.path.normpath f) d)))))

(defn checked-dirs [root suite contains]
  "#(records-dir expansion-dir diagnostics): the declared dirs, each replaced by its default with M012 when bad-dir?."
  (setv reached (+ [ROOT-FILE] (list contains)) diags [] out [])
  (for [[field default] [["records" DEFAULT-RECORDS] ["expansion" DEFAULT-EXPANSION]]]
    (setv d (dir-of suite field default))
    (if (bad-dir? root d reached)
        (do (.append diags (error "M012" f"{field} dir {d} is absolute, escapes the root, is the root or holds a source file" d))
            (.append out default))
        (.append out d)))
  #(#* out diags))
(defn form-id [node]
  (if (> (len node) 1) (str (get node 1)) "suite"))

(defn form-head [node]
  (if (and (isinstance node SList) node) (str (get node 0)) (str node)))

(defn root-of [root suite]
  "Root and path diagnostics for the suite form SUITE."
  (setv kw (keyword-pairs suite)
        [contains c-diags] (checked-paths root (string-items (.get kw "contains")) True)
        [views v-diags] (checked-paths (os.path.dirname (os.path.normpath (os.path.abspath root)))
                                       (view-items (.get kw "views")) False root)
        files (tuple (gfor [p _] contains p))
        [records expansion d-diags] (checked-dirs root suite files))
  #((Root (form-id suite) files records (tuple (gfor [p r] views #(p r))) expansion (reader-of suite))
    (+ c-diags v-diags d-diags)))

(defn read-root [root [vocab None]]
  "Root (or None) and diagnostics for ROOT/suite.tdg; FileNotFoundError when ROOT is not a directory."
  (when (not (isinstance root str))
    (raise (TypeError f"root must be str, got {(. (type root) __name__)}")))
  (when (not (os.path.isdir root))
    (raise (FileNotFoundError f"suite root not found: {root}")))
  (setv path (os.path.join root ROOT-FILE))
  (when (not (os.path.isfile path))
    (return #(None [(error "M003" f"no root: {ROOT-FILE} is missing" None)])))
  (try (setv nodes (read-file path))
       (except [e ReadError]
         (return #(None [(error e.code e.message ROOT-FILE e.pos)]))))
  (setv suites (lfor n nodes :if (headed? n "suite") n))
  (when (not suites)
    (return #(None [(error "M003" f"no root: {ROOT-FILE} holds no suite form" None)])))
  (setv voc (if (is vocab None) (load-vocab) vocab)
        diags (lfor s (cut suites 1 None) (error "M004" "more than one suite form" (form-id s) s.pos)))
  (for [n nodes :if (not (headed? n "suite"))]
    (.append diags (error "M007" f"{ROOT-FILE} holds a form other than its suite form" (form-head n) (getattr n "pos" None))))
  (.extend diags (check-form voc (get suites 0)))
  (setv [info p-diags] (root-of root (get suites 0)))
  #(info (+ diags p-diags)))

(defn reached-files [root-info]
  "The suite's load order: the root file, then each member."
  (when (not (isinstance root-info Root))
    (raise (TypeError f"reached-files needs a Root, got {(. (type root-info) __name__)}")))
  (+ [ROOT-FILE] (list root-info.contains)))

(defn under? [rel dir]
  (setv d (.rstrip (os.path.normpath dir) "/"))
  (or (= rel d) (.startswith rel (+ d "/"))))

(defn orphans [root root-info]
  "M010 for each suite file under ROOT that the root does not reach and that is neither a record nor expansion output."
  (setv files (find-suite-files root)
        reached (set (gfor p (reached-files root-info) (os.path.normpath p))))
  (lfor f files :if (not (or (in (os.path.normpath f) reached) (under? f root-info.records-dir)
                             (under? f root-info.expansion-dir)))
        (error "M010" f"{f} is not reached from the root" f)))

(defn freeze-record [root [root-info None]]
  "#(record diagnostics): the freeze record ROOT/RECORDS/freezes.tdg as contract id -> {field: value} (values as read),
  one entry per (freeze ID ...) form; {} when the file is absent. M013 (error, subject the file) for a file that does
  not read or holds a form that is not (freeze ID ... :hash H ...); such a file gives {}."
  (setv info (or root-info (get (read-root root) 0))
        rel (os.path.join (if info info.records-dir DEFAULT-RECORDS) FREEZE-FILE)
        path (os.path.join root rel))
  (when (not (os.path.isfile path)) (return #({} [])))
  (try (setv nodes (read-file path))
       (except [e ReadError] (return #({} [(error "M013" f"freeze record does not read: {e.message}" rel e.pos)]))))
  (setv out {})
  (for [n nodes]
    (setv kw (keyword-pairs n))
    (when (not (and (headed? n "freeze") (> (len n) 1) (isinstance (get n 1) #(Sym str)) (not (isinstance (get n 1) Kw))
                    (isinstance (.get kw "hash") str)))
      (return #({} [(error "M013" "freeze record holds a form that is not (freeze ID ... :hash H)" rel (getattr n "pos" None))])))
    (setv (get out (str (get n 1))) kw))
  #(out []))

(defn records-dir [root]
  "The root's records dir, or .taskdagger when suite.tdg is missing or unreadable."
  (when (not (isinstance root str))
    (raise (TypeError f"root must be str, got {(. (type root) __name__)}")))
  (try (setv [info _] (read-root root))
       (except [FileNotFoundError] (return DEFAULT-RECORDS)))
  (if info info.records-dir DEFAULT-RECORDS))
