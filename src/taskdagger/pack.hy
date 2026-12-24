"Pack the tree the root reaches into one canonical s-expression file holding every member's source text and run records verbatim, and unpack both byte for byte."

(import os
        taskdagger.diag [Diagnostic]
        taskdagger.nodes [SList Sym Kw Str Int]
        taskdagger.reader [read-text]
        taskdagger.writer [write-canonical WriteError]
        taskdagger.fsutil [atomic-write]
        taskdagger.tree [read-root reached-files records-dir])

(setv VERSION 2)

(defclass PackError [Exception]
  "P001 a file the pack cannot carry byte for byte, P002 not one pack form, P003 bad file path, P004 out-dir not empty, P005 root error."
  (defn __init__ [self code message [subject None]]
    (.__init__ (super) f"{code}: {message}")
    (setv self.code code self.subject subject)))

(defn read-file [path]
  (with [f (open path :encoding "utf-8" :newline "")] (.read f)))

;; ---------- pack

(defn root-info [root vocab]
  (when (not (os.path.isdir root))
    (raise (FileNotFoundError f"suite root {root} does not exist")))
  (setv [info diags] (read-root root vocab)
        errs (lfor d diags :if (= d.severity "error") d))
  (when (or errs (is info None))
    (setv code (if errs (. (get errs 0) code) "M003")
          why (if errs (. (get errs 0) message) "no root"))
    (raise (PackError "P005" f"root error {code}: {why}" code)))
  info)

(defn member-texts [root info]
  "[(path, text)] of every reached file, in load order, each read as it is on disk."
  (lfor p (reached-files info) #(p (read-file (os.path.join root p)))))

(defn carried? [text]
  "True when TEXT survives a canonical string literal: every character but newline and tab is printable."
  (try (write-canonical (Str text)) True
       (except [WriteError] False)))

(defn file-node [path text]
  "(file PATH TEXT); PackError P001 when TEXT holds a control character a canonical string cannot carry."
  (when (not (carried? text))
    (raise (PackError "P001" f"{path} holds a control character the pack cannot carry" path)))
  (SList [(Sym "file") (Str path) (Str text)]))

(setv RECORD-EXT ".tdg")

(defn record-entries [root]
  "[(path text)] of every run record (a .tdg file) under ROOT's records dir, root-relative paths sorted, texts verbatim:
  the freeze record holds the maturity of every frozen contract, so a pack without it would unfreeze the tree (dc-fix6-D, r6d-10)."
  (setv rec (records-dir root) base (os.path.join root rec) out [])
  (for [[d dirs fs] (os.walk base)]
    (.sort dirs)
    (for [f (sorted fs) :if (.endswith f RECORD-EXT)]
      (setv full (os.path.join d f))
      (.append out #((.replace (os.path.relpath full root) os.sep "/") (read-file full)))))
  (sorted out))

(defn pack-tree [root [vocab None]]
  "Canonical pack text of the tree reached from ROOT, then its run records as (record PATH TEXT).
  Member TEXT is each reached file's source exactly as read, so any syntax the root's reader takes packs."
  (setv info (root-info root vocab)
        files (lfor [p text] (member-texts root info) (file-node p text))
        records (lfor [p t] (record-entries root) (SList [(Sym "record") (Str p) (Str t)])))
  (+ (write-canonical (SList (+ [(Sym "taskdagger-pack") (Kw "version") (Int VERSION) (Kw "root") (Sym info.id)] files records))) "\n"))

;; ---------- unpack

(defn pack-form [text]
  "The one taskdagger-pack form in TEXT; PackError P002 otherwise."
  (setv nodes (read-text text "<pack>"))
  (when (or (!= (len nodes) 1) (not (isinstance (get nodes 0) SList)) (not (get nodes 0))
            (!= (get (get nodes 0) 0) (Sym "taskdagger-pack")))
    (raise (PackError "P002" "text is not exactly one taskdagger-pack form")))
  (get nodes 0))

(defn entries [form head]
  (lfor x (cut form 1 None) :if (and (isinstance x SList) x (= (get x 0) (Sym head))) x))

(defn file-entry [x]
  "#(path text) of a (file PATH TEXT) node, else None."
  (when (and (isinstance x SList) (= (len x) 3) (= (get x 0) (Sym "file"))
             (isinstance (get x 1) Str) (isinstance (get x 2) Str))
    #((str (get x 1)) (str (get x 2)))))

(defn pack-files [text]
  "[(path, text)] of the member files of the one taskdagger-pack form in TEXT; P002 for a malformed file entry."
  (lfor x (entries (pack-form text) "file")
        (if (is None (file-entry x))
            (raise (PackError "P002" "a file entry is not (file PATH TEXT)"))
            (file-entry x))))

(defn pack-records [text]
  "[(path, text)] of the run records of the one taskdagger-pack form in TEXT; P002 for a record that is not (record PATH TEXT)."
  (lfor x (entries (pack-form text) "record")
        (if (and (= (len x) 3) (isinstance (get x 1) Str) (isinstance (get x 2) Str))
            #((str (get x 1)) (str (get x 2)))
            (raise (PackError "P002" "a record entry is not (record PATH TEXT)")))))

(defn pack-texts [text]
  "{path: text} of the member files of pack TEXT, excluding run records."
  (dict (pack-files text)))

(defn check-paths [files]
  (setv seen (set))
  (for [[p _] files]
    (setv norm (os.path.normpath p))
    (when (or (os.path.isabs p) (= norm "..") (.startswith norm (+ ".." os.sep)) (in norm seen))
      (raise (PackError "P003" f"file path {p} is absolute, escapes the out-dir or repeats" p)))
    (.add seen norm)))

(defn unpack-tree [text out-dir]
  "Write each packed file, then each run record verbatim, under OUT-DIR; the written paths in pack order."
  (setv files (pack-files text) records (pack-records text))
  (check-paths (+ files records))
  (when (and (os.path.exists out-dir) (or (not (os.path.isdir out-dir)) (os.listdir out-dir)))
    (raise (PackError "P004" f"out-dir {out-dir} exists and is not empty" out-dir)))
  (for [[p body] (+ files records)]
    (setv target (os.path.join out-dir p))
    (os.makedirs (os.path.dirname (os.path.abspath target)) :exist-ok True)
    (atomic-write target body))
  (lfor [p _] (+ files records) p))

;; ---------- check

(defn pack-check [root]
  "P010 (warning, subject the path) for each reached file the pack cannot carry byte for byte."
  (setv info (root-info root None))
  (lfor [p text] (member-texts root info)
        :if (not (carried? text))
        (Diagnostic "P010" "warning" f"{p} holds a control character the pack cannot carry" :subject p)))
