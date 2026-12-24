(import os
        shutil
        tempfile
        hashlib
        email
        taskdagger.render :as r
        taskdagger.loader [load-texts])

(defn render-docs-of-text [text want [audience "human"]]
  (setv model (get (load-texts {"s.tdg" text}) 0)
        docs (r.render-docs model audience))
  (cond (= want "paths") (sorted docs)
        (= want "glossary") (.join "\n" (cut (.split (get docs "glossary.md") "\n") 2 None))
        (= want "header") (= (get (.split (get docs "mission.md") "\n") 0)
                             (r.header (r.suite-digest model)))
        True (raise (ValueError f"unknown want {want}"))))

(defn copied [root tmp]
  "ROOT copied into TMP/suite (missing ROOT stays missing)."
  (setv dst (os.path.join tmp "suite"))
  (when (os.path.isdir root) (shutil.copytree root dst))
  dst)

(defn write-docs-tmp [root]
  (with [tmp (tempfile.TemporaryDirectory)]
    (setv s (copied root tmp))
    (r.write-docs s (os.path.join s "OUT"))))

(defn apply-mutation [out mutate]
  (when (is mutate None) (return))
  (setv op (str (get mutate 0)) rel (str (get mutate 1)) path (os.path.join out rel))
  (cond (= op "delete") (os.remove path)
        (= op "edit") (with [f (open path "a" :encoding "utf-8")] (.write f "tampered\n"))
        (= op "add") (with [f (open path "w" :encoding "utf-8")] (.write f "extra\n"))
        (= op "file-as-out") (do (shutil.rmtree out)
                                 (with [f (open out "w" :encoding "utf-8")] (.write f "not a dir\n")))
        True (raise (ValueError f"unknown mutation {op}"))))

(defn check-docs-tmp [root [mutate None]]
  (with [tmp (tempfile.TemporaryDirectory)]
    (setv s (copied root tmp) out (os.path.join s "OUT"))
    (r.write-docs s out)
    (apply-mutation out mutate)
    (r.check-docs s out)))

(defn part-sha-ok [part]
  (setv body (.get-payload part :decode True)
        want (.get part "X-Sha256"))
  (or (= (.hexdigest (hashlib.sha256 body)) want)
      (= (.hexdigest (hashlib.sha256 (+ body b"\n"))) want)))

(defn pack-part-paths [root]
  (setv text (r.pack-suite root :now "2026-01-01T00:00:00Z")
        msg (email.message-from-string text)
        parts (.get-payload msg)
        b (.get-boundary msg))
  {"paths" (lfor p parts (.get-filename p))
   "boundary-absent" (not (any (gfor p parts (in b (.get-payload p)))))
   "headers" (sorted (.keys (get parts 0)))
   "sha-ok" (all (gfor p parts (part-sha-ok p)))})
