"i-t4-docs: each integration step runs on a temp copy of a real suite (design/)."

(import os
        re
        shutil
        tempfile
        importlib
        pathlib [Path]
        taskdagger.render :as r
        taskdagger.cite [verify-claims]
        taskdagger.gloss [render-gloss ste-check]
        taskdagger.schema-export [export-schema validate-form validate-legacy]
        taskdagger.derive [check-views]
        taskdagger.expand [load-expanded]
        taskdagger.model [field]
        taskdagger.reader [read-text]
        taskdagger.vocab [load-vocab]
        taskdagger.nodes [Sym Kw Str Int SList])

(setv ID-RE "[a-z][a-z0-9]*-[a-z0-9][a-z0-9-]*")

;; ---------------------------------------------------------------- helpers

(defn copy-root [root tmp]
  (setv dst (os.path.join tmp "suite"))
  (shutil.copytree root dst)
  dst)

(defn model-of [root] (get (load-expanded root) 0))

;; ---------------------------------------------------------------- steps

(defn render-check [s]
  (r.write-docs s (os.path.join s "docs"))
  (r.check-docs s (os.path.join s "docs")))

(defn render-twice-equal [s]
  (setv out (os.path.join s "docs") a (r.write-docs s out)
        first (dfor p a p (.read-bytes (/ (Path out) p))))
  (r.write-docs s out)
  (and (= a (r.write-docs s out))
       (= first (dfor p a p (.read-bytes (/ (Path out) p))))
       (= (r.render-docs (model-of s)) (r.render-docs (model-of s)))))

(defn tamper [s file]
  (setv out (os.path.join s "docs"))
  (r.write-docs s out)
  (with [f (open (os.path.join out file) "a" :encoding "utf-8")] (.write f "tampered\n"))
  (r.check-docs s out))

(defn schema-sample [sample]
  (validate-form (export-schema (load-vocab)) (get (read-text sample) 0)))

(defn schema-dag [s]
  "Needs c-bridge (t4-legacy): tree-to-json of the suite (decoded data, never JSON text) checked with validate-legacy."
  (setv bridge (importlib.import-module "taskdagger.bridge"))
  (validate-legacy (export-schema (load-vocab)) (bridge.tree-to-json (model-of s))))

(defn views-check [root tmp]
  "check-views over a temp copy of ROOT placed beside copies of the package files its views climb to (../skill, ../src, ../README.md)."
  (setv pkg (os.path.dirname (os.path.abspath root)) dst (os.path.join tmp "pkg" "design"))
  (shutil.copytree root dst)
  (for [name ["skill" "src" "README.md"]]
    (setv src (os.path.join pkg name) to (os.path.join tmp "pkg" name))
    (cond (os.path.isdir src) (shutil.copytree src to)
          (os.path.isfile src) (shutil.copy2 src to)))
  (check-views dst))

(defn refuse-fetch [url]
  (raise (OSError f"integration cite-local must not fetch {url}")))

(defn cite-local [s]
  (get (verify-claims (model-of s) refuse-fetch) 1))

(defn own-sentences [model]
  (lfor f model.forms :setv g (field f "gloss") :if (is-not g None)
        (render-gloss g (str (field f "term" (or f.id f.head))))))

(defn ste-own [s]
  (lfor d (ste-check (own-sentences (model-of s))) :if (= d.severity "error") d))

(defn cited-ids [text]
  "Ids a prose section cites: parenthesised id lists, bold ids and first table cells."
  (+ (lfor g (re.findall r"\(([^()\n]*)\)" text)
           :setv parts (lfor x (.split g ",") (.strip x))
           :if (all (gfor x parts (re.fullmatch ID-RE x)))
           x parts x)
     (re.findall (+ r"\*\*(" ID-RE r")\*\*") text)
     (re.findall (+ r"(?m)^\| *(" ID-RE r") *\|") text)))

(defn known-names [model]
  "Ids in the tree plus vocabulary head names and their plurals (section labels such as why-nots)."
  (setv heads (set model.vocab.forms))
  (| (set model.index) heads (sfor h heads (+ h "s"))))

(defn prose-check [s]
  "One line 'FILE: cites unknown id X' per id a design/prose section cites that the tree lacks."
  (setv model (model-of s) known (known-names model) prose (/ (Path s) "prose") out [])
  (for [p (sorted (.rglob prose "*.md"))]
    (setv rel (.as-posix (.relative-to p prose)))
    (for [x (sorted (set (cited-ids (.read-text p :encoding "utf-8"))))]
      (when (not-in x known) (.append out f"{rel}: cites unknown id {x}"))))
  out)

;; ---------------------------------------------------------------- entry

(defn integration [step [root None] [file None] [sample None]]
  (when (= step "schema-sample") (return (schema-sample sample)))
  (when (= step "views-check")
    (with [tmp (tempfile.TemporaryDirectory)] (return (views-check root tmp))))
  (with [tmp (tempfile.TemporaryDirectory)]
    (setv s (copy-root root tmp))
    (cond (= step "render-check") (render-check s)
          (= step "render-twice-equal") (render-twice-equal s)
          (= step "tamper") (tamper s file)
          (= step "schema-dag") (schema-dag s)
          (= step "cite-local") (cite-local s)
          (= step "ste-own") (ste-own s)
          (= step "prose-check") (prose-check s)
          True (raise (ValueError f"unknown step {step}")))))
