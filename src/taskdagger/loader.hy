"Loads a suite by walking from its root: checks every form against the vocabulary, indexes ids and terms; never stops at the first error."

(import os
        taskdagger.diag [Diagnostic]
        taskdagger.reader [read-text ReadError]
        taskdagger.nodes [SList Sym Kw]
        taskdagger.hyreader [read-hy-source dual-check]
        taskdagger.tree [read-root reached-files orphans reader-of]
        taskdagger.vocab [load-vocab check-form]
        taskdagger.model [collect-forms make-model headed?])

(setv TOP-LEVEL-META (frozenset ["suite" "term" "phase" "open-question" "scenario" "walk" "convention" "feature" "inventory-decision" "macro" "template" "trace"]))

(defn error [code message subject [pos None]]
  (Diagnostic code "error" message :pos pos :subject subject))

(defn misplaced-meta? [vocab node]
  "True for a top-level form whose layer is meta and whose head may only appear nested."
  (setv spec (and (headed? node) (.get vocab.forms (str (get node 0)))))
  (and spec (= spec.layer "meta") (not-in spec.head TOP-LEVEL-META)))

(defn macro-names [named]
  "NAME of every top-level (macro NAME ...) form in NAMED (dc-reneg-build1)."
  (sfor [_ nodes] (.items named) node nodes
        :if (and (headed? node) (= (str (get node 0)) "macro") (> (len node) 1))
        (str (get node 1))))

(defn macro-call? [vocab macros node]
  "True for a top-level call of a project macro whose head is not a base head."
  (and (headed? node) (in (str (get node 0)) macros) (not-in (str (get node 0)) vocab.forms)))

(defn check-file [vocab name nodes [macros #{}]]
  "Top-level nodes kept for indexing and the file's vocabulary diagnostics; project macro calls are left to c-expand."
  (setv kept [] diags [])
  (for [node nodes]
    (cond (macro-call? vocab macros node) (.append kept node)
          (misplaced-meta? vocab node)
        (.append diags (error "M005" f"({(get node 0)} ...) may only appear nested" (str (get node 0)) node.pos))
        True (do (.extend diags (check-form vocab node))
                 (.append kept node))))
  #(kept diags))

(defn duplicate-ids [forms]
  "M001 for every addressable form whose id was seen before."
  (setv seen {} out [])
  (for [f forms :if f.id]
    (if (in f.id seen)
        (.append out (error "M001" f"duplicate id {f.id} in {(get seen f.id)} and {f.file}" f.id f.node.pos))
        (setv (get seen f.id) f.file)))
  out)

(defn duplicate-terms [forms]
  "M002 for every term declared before."
  (setv seen {} out [])
  (for [f forms :if (and (= f.head "term") f.args)]
    (setv t (str (get f.args 0)))
    (if (in t seen)
        (.append out (error "M002" f"duplicate term {t} in {(get seen t)} and {f.file}" t f.node.pos))
        (setv (get seen t) f.file)))
  out)

(defn header-checks [forms]
  "M003 without a suite header, M004 for each header after the first."
  (setv headers (lfor f forms :if (and (= f.head "suite") (is f.parent None)) f))
  (if (not headers)
      [(error "M003" "no suite header" None)]
      (lfor f (cut headers 1 None)
            (error "M004" "more than one suite header" (or f.id "suite") f.node.pos))))

(defn index-forms [named root vocab]
  "Model and form diagnostics for NAMED; no root or reachability checks."
  (setv voc (if (is vocab None) (load-vocab) vocab) forms [] diags [] macros (macro-names named))
  (for [[name nodes] (.items named)]
    (setv [kept found] (check-file voc name nodes macros))
    (.extend diags found)
    (.extend forms (collect-forms voc name kept)))
  (+= diags (+ (duplicate-ids forms) (duplicate-terms forms)))
  #((make-model root (list named) forms voc) diags))

(defn suite-node? [node]
  (and (isinstance node SList) node (isinstance (get node 0) Sym) (= (str (get node 0)) "suite")))

(defn root-entry [named]
  "Name of the in-memory root: suite.tdg, else the first entry holding a suite form, else None."
  (if (in "suite.tdg" named)
      "suite.tdg"
      (next (gfor [n nodes] (.items named) :if (any (map suite-node? nodes)) n) None)))

(defn listed-contains [nodes]
  "The :contains strings of the first suite form in NODES, or None when it has none."
  (for [n nodes :if (suite-node? n)]
    (setv items (list n))
    (for [i (range 1 (- (len items) 1))]
      (when (and (isinstance (get items i) Kw) (= (str (get items i)) "contains"))
        (setv v (get items (+ i 1)))
        (return (if (isinstance v SList) (lfor x v :if (isinstance x str) (str x)) []))))
    (return None))
  None)

(defn closure-checks [named]
  "M010 for in-memory entries the root's :contains does not list, M008 for listed names that are absent."
  (setv root (root-entry named)
        listed (if root (listed-contains (get named root)) None))
  (if (is listed None)
      []
      (+ (lfor n named :if (not (or (= n root) (in n listed))) (error "M010" f"{n} is not reached from the root" n))
         (lfor n listed :if (not-in n named) (error "M008" f"member {n} names no file" n)))))

(defn load-forms [named [root "."] [vocab None]]
  "Model and diagnostics for NAMED (file name -> top-level nodes), an in-memory file set closed by construction."
  (when (not (isinstance named dict))
    (raise (TypeError f"load-forms needs a dict, got {(. (type named) __name__)}")))
  (setv [model diags] (index-forms named root vocab))
  #(model (+ diags (header-checks model.forms) (closure-checks named))))

(defn hy-read-code [text name]
  "The ReadError code the in-house reader gives TEXT, else R001."
  (try (read-text text name) "R001"
       (except [e ReadError] e.code)))

(defn read-source [text name reader]
  "Nodes of TEXT by READER ('hy' or 'canonical') and any read or grammar diagnostics; nodes None on a read error."
  (if (= reader "canonical")
      (try (setv nodes (read-text text name))
           (return #(nodes (lfor d (dual-check text name)
                                 (error "M011" f"{name} leaves the canonical grammar: {d.message}" name d.pos))))
           (except [e ReadError] (return #(None [(error e.code e.message name e.pos)]))))
      (try (return #((read-hy-source text name) []))
           (except [e Exception]
             (return #(None [(error (hy-read-code text name) (str e) name)]))))))

(defn read-named [texts [reader "hy"]]
  "Nodes per name and the read diagnostics; a file that fails to read is left out."
  (setv named {} diags [])
  (for [[name text] (.items texts)]
    (setv [nodes found] (read-source text name reader))
    (.extend diags found)
    (when (is-not nodes None) (setv (get named name) nodes)))
  #(named diags))

(defn texts-reader [texts]
  "The :reader of the in-memory root's suite form, read from its parsed form (c-tree reader-of); hy when there is no
  readable root entry. The root entry is read with Hy first: a suite form is plain, so both readers agree on it."
  (setv nodes-of (fn [name] (try (read-hy-source (get texts name) name) (except [Exception] [])))
        root (if (in "suite.tdg" texts) "suite.tdg"
                 (next (gfor n texts :if (any (map suite-node? (nodes-of n))) n) None)))
  (if (is root None)
      "hy"
      (next (gfor n (nodes-of root) :if (suite-node? n) (reader-of n)) "hy")))

(defn load-texts [texts [vocab None]]
  "load-forms over TEXTS (name -> text), reading each; a file that fails to read gives one diagnostic."
  (when (not (isinstance texts dict))
    (raise (TypeError f"load-texts needs a dict, got {(. (type texts) __name__)}")))
  (setv [named read-diags] (read-named texts (texts-reader texts))
        [model diags] (load-forms named "." vocab))
  #(model (+ read-diags diags)))

(defn read-file-text [path]
  (with [f (open path :encoding "utf-8")] (.read f)))

(defn load-suite [root [vocab None]]
  "Model and diagnostics for the suite reached from ROOT/suite.tdg; FileNotFoundError when ROOT is missing."
  (setv voc (if (is vocab None) (load-vocab) vocab)
        [info root-diags] (read-root root voc)
        root-diags (lfor d root-diags :if (not (.startswith d.code "V")) d))
  (when (is info None)
    (return #((make-model root [] [] voc) root-diags)))
  (setv files (reached-files info)
        texts (dfor f files f (read-file-text (os.path.join root f)))
        [named read-diags] (read-named texts info.reader)
        [model diags] (index-forms named root voc))
  #((make-model root files model.forms voc) (+ root-diags read-diags diags (orphans root info))))
