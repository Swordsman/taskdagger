;; c-package fixture adapters.
(import os
        shutil
        tempfile
        zipfile
        taskdagger.package [build-bundle reflect-plugin scan-base64])

(defn bundle-of [skill-dir [check False] [manifest False]]
  "(:codes C :written B): build-bundle into a temp out-path; C the sorted diagnostic codes, B whether a file was written. With MANIFEST, the bundle's manifest.tdg text."
  (with [d (tempfile.TemporaryDirectory)]
    (setv out (os.path.join d "b.zip")
          [diags bundle] (build-bundle skill-dir out :check check))
    (if manifest
        (with [z (zipfile.ZipFile out)] (.decode (.read z "manifest.tdg") "utf-8"))
        {"codes" (sorted (gfor x diags x.code)) "written" (os.path.exists out)})))

(setv NO-RAW (object))

(defn scan-base64-of [name [run 0] [binary False] [raw NO-RAW]]
  "scan-base64 on RUN 'A' characters (NUL-prefixed when BINARY), or on RAW passed straight through."
  (if (is-not raw NO-RAW)
      (scan-base64 name raw)
      (scan-base64 name (+ (if binary b"\x00" b"") (.encode (* "A" run) "utf-8")))))

(defn reflect-of [skill-dir plugin-dir [check False]]
  "(:codes C :subjects S) of reflect-plugin over a temp copy of PLUGIN-DIR; without CHECK, reflect then rerun with check true."
  (with [d (tempfile.TemporaryDirectory)]
    (setv [_ bundle] (build-bundle skill-dir (os.path.join d "b.skill"))
          plugin (os.path.join d "plugin"))
    (when (os.path.isdir plugin-dir) (shutil.copytree plugin-dir plugin))
    (setv diags (reflect-plugin bundle plugin :check check))
    (when (not check) (setv diags (reflect-plugin bundle plugin :check True)))
    {"codes" (lfor x diags x.code) "subjects" (lfor x diags x.subject)}))
