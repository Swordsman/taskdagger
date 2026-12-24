"Hand-edit check for generated output: re-expand the tree and compare every output file byte for byte."

(import os
        taskdagger.diag [Diagnostic]
        taskdagger.nodes [SList Kw Sym]
        taskdagger.loader [load-suite]
        taskdagger.tree [read-root]
        taskdagger.model [field plist]
        taskdagger.expand [collect-macros expand-tree expansion-dir root-record])

(setv CORE-GENERATOR "c-expand"
      VIEWS-PATH ":views")

(defn err [code message subject]
  (Diagnostic code "error" message :subject subject))

(defn norm [p]
  (os.path.normpath p))

(defn under? [path dir]
  "True when root-relative PATH is DIR or lies under it."
  (setv p (norm path) d (norm dir))
  (or (= p d) (.startswith p (+ d os.sep))))

;; ---------------------------------------------------------------- the :outputs table

(defn row-fields [row]
  "Name and keyword fields of one (output NAME :k v ...) row."
  (setv out {} i 2)
  (while (< (+ i 1) (len row))
    (when (isinstance (get row i) Kw)
      (setv (get out (str (get row i))) (get row (+ i 1))))
    (+= i 2))
  out)

(defn output-rows [model]
  "Fields of every :outputs row of the root suite form."
  (setv suite (next (gfor f model.forms :if (and (= f.head "suite") (is f.parent None)) f) None)
        rows (when suite (field suite "outputs")))
  (if (isinstance rows SList)
      (lfor r rows :if (and (isinstance r SList) r (= (str (get r 0)) "output")) (row-fields r))
      []))

(defn interim? [row]
  (is-not (.get row "interim") None))

(defn row-dirs [rows]
  "Real paths of the rows (VIEWS-PATH is a placeholder, not a directory)."
  (lfor r rows :if (and (is-not (.get r "path") None) (!= (str (get r "path")) VIEWS-PATH)) (norm (str (get r "path")))))

(defn record? [row]
  "True for a record row (:record true): written by a command, not expansion output."
  (= (str (.get row "record" "")) "true"))

(defn skipped? [path exp rows]
  "True when PATH belongs to a row that an interim tool still checks or to a record row: its :path holds PATH, or PATH
  is core output under EXP and the c-expand row is interim."
  (any (gfor r rows :if (or (interim? r) (record? r))
             (or (and (!= (str (.get r "path" "")) VIEWS-PATH) (under? path (str (get r "path"))))
                 (and (= (str (.get r "generator" "")) CORE-GENERATOR) (under? path exp))))))

;; ---------------------------------------------------------------- files on disk

(defn files-under [root dir]
  "Root-relative paths of every file under ROOT/DIR (none when DIR is not a directory)."
  (setv base (os.path.join root dir) out [])
  (when (os.path.isdir base)
    (for [[d _ names] (os.walk base)]
      (for [n names]
        (.append out (norm (os.path.relpath (os.path.join d n) root))))))
  (when (os.path.isfile base) (.append out (norm dir)))
  out)

(defn read-bytes [path]
  (with [h (open path "rb")] (.read h)))

;; ---------------------------------------------------------------- comparison

(defn compare-outputs [root outputs]
  "L601 for a differing file, L602 for a missing one."
  (setv out [])
  (for [p (sorted outputs)]
    (setv full (os.path.join root p))
    (cond (not (os.path.isfile full)) (.append out (err "L602" "output the expansion produces is missing" p))
          (!= (read-bytes full) (.encode (get outputs p) "utf-8"))
          (.append out (err "L601" "file differs from re-expansion (edited by hand or stale)" p))))
  out)

(defn strays [root dirs outputs]
  "L603 for each file under DIRS that the expansion does not produce."
  (setv made (sfor p outputs (norm p)) seen #{} out [])
  (for [d dirs f (files-under root d)]
    (when (and (not-in f made) (not-in f seen))
      (.add seen f)
      (.append out (err "L603" "file the expansion does not produce" f))))
  out)

(defn mixed-sources [model exp]
  "L604 for each reached file that lies under EXP."
  (lfor f model.files :if (under? f exp)
        (err "L604" "source file lies under the expansion dir" f)))

(defn unsafe-targets [root model outputs]
  "c-tree's M012 for a bad expansion or records dir, and L605 for an output path that is a reached source file: expand
  writes none of them (dc-fix6-A)."
  (setv reached (sfor f model.files (norm f)))
  (+ (lfor d (get (read-root root) 1) :if (= d.code "M012") d)
     (lfor p (sorted outputs) :if (in (norm p) reached)
           (err "L605" "an output the expansion produces is a source file" p))))

(defn expected-outputs [root [generators #()]]
  "#(model exp outputs dirs): ROOT's source model, its expansion dir, the outputs (root-relative path -> text) of a fresh
  expansion run with GENERATORS that no interim row owns, and the directories scanned for strays (EXP, plus every row
  directory when GENERATORS are given). check-expansion compares exactly these, and the CLI expand command writes them."
  (when (not (os.path.isdir root))
    (raise (FileNotFoundError f"suite root not found: {root}")))
  (setv [model _] (load-suite root)
        [table _] (collect-macros model)
        [record _] (root-record root)
        expansion (expand-tree model table (tuple generators) record)
        exp (norm (expansion-dir model))
        rows (output-rows model)
        outputs (dfor [p t] (.items expansion.outputs) :if (not (skipped? p exp rows)) (norm p) t)
        scanned (+ [exp] (if generators (row-dirs rows) [])))
  #(model exp outputs (lfor d scanned :if (not (skipped? d exp rows)) d)))

(defn check-expansion [root [generators #()]]
  "Diagnostics comparing ROOT's files with a fresh expansion run with GENERATORS; row directories are scanned only when GENERATORS are given."
  (setv [model exp outputs dirs] (expected-outputs root generators))
  (+ (unsafe-targets root model outputs) (mixed-sources model exp) (compare-outputs root outputs) (strays root dirs outputs)))

(defn check [model [root None] [generators #()]]
  "c-lint entry: check-expansion of ROOT; [] when ROOT is None (the one rule set that reads files)."
  (if (is root None) [] (check-expansion root generators)))
