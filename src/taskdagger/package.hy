"Builds the skill bundle (NAME.skill zip plus NAME.aimpack) from skill/, refuses anything non-portable or reserved, and reflects it into the plugin copy."

(import base64
        dataclasses [dataclass]
        datetime
        hashlib
        os
        re
        tempfile
        zipfile
        taskdagger.diag [Diagnostic has-errors]
        taskdagger.nodes [Sym Kw Str SList]
        taskdagger.writer [write-canonical])

(setv DEFAULT-TERMS {"chl" "CHL companion"}
      TOKEN-RE (re.compile r"[A-Za-z0-9]+")
      BASE64-RE (re.compile r"[A-Za-z0-9+/=]{200,}")
      HOME-RE (re.compile r"/home/[^/\s]+/|/root/|/Users/[^/\s]+/|C:[\\/]Users[\\/]")
      ZIP-TIME #(1980 1 1 0 0 0)
      SKIP-DIRS #("__pycache__" ".git")
      TOOL-SUFFIXES #(".py" ".hy"))

(defclass [(dataclass :frozen True)] Bundle []
  "A written bundle: zip path, the skill files it holds, its manifest."
  #^ str path
  #^ tuple files
  #^ dict manifest)

(defn err [code message subject]
  (Diagnostic code "error" message :subject subject))

;; ---------------------------------------------------------------- scans (pure)

(defn tokens [s]
  (set (gfor t (TOKEN-RE.findall s) (.lower t))))

(defn scan-reserved [name text terms]
  "PK002 per reserved term among NAME's tokens; PK001 per term among TEXT's tokens (TEXT None: binary, name only)."
  (when (not (isinstance terms dict)) (raise (TypeError "terms must be a dict")))
  (when (not (or (is text None) (isinstance text str))) (raise (TypeError "text must be a str or None")))
  (setv keys (sorted (gfor t terms (.lower t))) in-name (tokens name)
        in-text (if (is text None) (set) (tokens text)))
  (+ (lfor t keys :if (in t in-name) (err "PK002" f"reserved term {t} in file name" name))
     (lfor t keys :if (in t in-text) (err "PK001" f"reserved term {t} in content" f"{name}:{t}"))))

(defn as-text [data]
  "DATA decoded as UTF-8 when it is text (decodes, no NUL byte), else None."
  (when (not (isinstance data #(bytes bytearray))) (raise (TypeError "data must be bytes")))
  (when (in b"\x00" data) (return None))
  (try (.decode data "utf-8") (except [UnicodeDecodeError] None)))

(defn scan-base64 [name data]
  "PK003 when text DATA holds a run of 200 or more base64 characters; binary data returns []."
  (setv text (as-text data))
  (if (and text (BASE64-RE.search text)) [(err "PK003" "base64 payload in a text file" name)] []))

(defn scan-home-paths [name text]
  "PK004 when TEXT holds a hard-coded home path."
  (when (not (isinstance text str)) (raise (TypeError "text must be a str")))
  (if (HOME-RE.search text) [(err "PK004" "hard-coded home path" name)] []))

(defn list-tools [files]
  "The sorted files under references/ ending .py or .hy."
  (when (not (isinstance files #(list tuple))) (raise (TypeError "files must be a list")))
  (sorted (gfor f files :if (and (.startswith f "references/") (.endswith f TOOL-SUFFIXES)) f)))

;; ---------------------------------------------------------------- skill reading

(defn skill-files [skill-dir]
  "Relative POSIX paths of every file under SKILL-DIR, sorted; cache dirs skipped."
  (setv out [])
  (for [[d dirs fs] (os.walk skill-dir)]
    (setv (cut dirs) (sorted (gfor x dirs :if (not-in x SKIP-DIRS) x)))
    (for [f fs]
      (.append out (.replace (os.path.relpath (os.path.join d f) skill-dir) os.sep "/"))))
  (sorted out))

(defn read-bytes [skill-dir rel]
  (with [f (open (os.path.join skill-dir rel) "rb")] (.read f)))

(defn frontmatter [text]
  "dict of key: value lines between a leading --- pair, or None."
  (setv lines (.splitlines (or text "")))
  (when (or (not lines) (!= (.strip (get lines 0)) "---")) (return None))
  (setv out {})
  (for [l (cut lines 1 None)]
    (when (= (.strip l) "---") (return out))
    (when (in ":" l)
      (setv [k v] (.split l ":" 1) (get out (.strip k)) (.strip v))))
  None)

(defn skill-meta [contents]
  "#(meta diags): name and description from SKILL.md frontmatter, or PK005."
  (setv fm (frontmatter (.get contents "SKILL.md")))
  (if (and fm (.get fm "name") (.get fm "description"))
      #({"name" (get fm "name") "description" (get fm "description")} [])
      #(None [(err "PK005" "SKILL.md missing or without name/description frontmatter" "SKILL.md")])))

(defn scan-file [rel data terms]
  (setv text (as-text data))
  (+ (scan-reserved rel text terms)
     (scan-base64 rel data)
     (if (is text None) [] (scan-home-paths rel text))))

;; ---------------------------------------------------------------- zip

(defn zip-bytes [entries]
  "Deterministic zip of ENTRIES (name -> bytes): sorted names, fixed timestamps and modes."
  (setv buf (tempfile.SpooledTemporaryFile))
  (with [z (zipfile.ZipFile buf "w" zipfile.ZIP-DEFLATED)]
    (for [name (sorted entries)]
      (setv info (zipfile.ZipInfo name :date-time ZIP-TIME))
      (setv info.compress-type zipfile.ZIP-DEFLATED info.external-attr (<< 0o644 16))
      (.writestr z info (get entries name))))
  (.seek buf 0)
  (.read buf))

(defn write-atomic-bytes [path data]
  (os.makedirs (or (os.path.dirname path) ".") :exist-ok True)
  (setv tmp (+ path ".tmp"))
  (with [f (open tmp "wb")] (.write f data))
  (os.replace tmp path))

(defn default-out [skill-dir name]
  "NAME.skill beside SKILL-DIR."
  (os.path.join (os.path.dirname (os.path.abspath skill-dir)) f"{name}.skill"))

;; ---------------------------------------------------------------- aimpack (dc-aimpack)

(defn aimpack-boundary [bodies]
  "aimpack- plus 16 hex of the joined bodies, suffixed -N until no body contains it."
  (setv base (+ "aimpack-" (cut (.hexdigest (hashlib.sha256 (.encode (.join "" bodies) "utf-8"))) 16))
        b base n 0)
  (while (any (gfor t bodies (in b t)))
    (+= n 1)
    (setv b f"{base}-{n}"))
  b)

(defn aimpack-part [rel raw now]
  "#(headers body) of one file part: text/plain for text, base64 for binary."
  (setv text (as-text raw)
        common [f"Content-Disposition: attachment; filename=\"{rel}\""
                f"X-Sha256: {(.hexdigest (hashlib.sha256 raw))}" f"X-Timestamp: {now}" "X-Author: taskdagger"])
  (if (is text None)
      #((+ ["Content-Type: application/octet-stream" "Content-Transfer-Encoding: base64"] common)
        (.decode (base64.encodebytes raw) "ascii"))
      #((+ ["Content-Type: text/plain; charset=utf-8"] common) text)))

(defn aimpack-text [entries now]
  "One multipart/mixed MIME text (the aimpack format) holding ENTRIES (name -> bytes) in sorted order."
  (setv parts (lfor n (sorted entries) (aimpack-part n (get entries n) now))
        b (aimpack-boundary (lfor [_ body] parts body))
        out ["MIME-Version: 1.0" f"Content-Type: multipart/mixed; boundary=\"{b}\"" ""])
  (for [[headers body] parts]
    (.extend out [f"--{b}" #* headers "" (if (.endswith body "\n") (cut body 0 -1) body)]))
  (.append out f"--{b}--")
  (+ (.join "\n" out) "\n"))

(defn utc-now []
  (.strftime (datetime.datetime.now datetime.timezone.utc) "%Y-%m-%dT%H:%M:%SZ"))

(defn write-aimpack [out-path entries]
  "NAME.aimpack beside OUT-PATH and NAME.aimpack.txt as a hardlink to it; returns the aimpack path."
  (setv pack (+ (get (os.path.splitext out-path) 0) ".aimpack") txt (+ pack ".txt"))
  (write-atomic-bytes pack (.encode (aimpack-text entries (utc-now)) "utf-8"))
  (when (os.path.lexists txt) (os.remove txt))
  (os.link pack txt)
  pack)

;; ---------------------------------------------------------------- entry

(defn manifest-text [manifest]
  "The bundle manifest as one canonical s-expression (skill-manifest :name :description :files :tools); no JSON."
  (write-canonical
    (SList [(Sym "skill-manifest")
            (Kw "name") (Str (str (get manifest "name"))) (Kw "description") (Str (str (get manifest "description")))
            (Kw "files") (SList (lfor f (get manifest "files") (Str f))) (Kw "tools") (SList (lfor f (get manifest "tools") (Str f)))])))

(defn build-bundle [skill-dir [out-path None] [reserved-terms None] [check False]]
  "#(diagnostics Bundle-or-None). Every scan runs before any write; errors or CHECK mean nothing is written."
  (when (not (isinstance skill-dir str)) (raise (TypeError "skill-dir must be a str")))
  (setv terms (if (is reserved-terms None) DEFAULT-TERMS reserved-terms))
  (when (not (isinstance terms dict)) (raise (TypeError "reserved-terms must be a dict")))
  (when (not (os.path.isdir skill-dir))
    (return #([(err "PK006" "skill dir missing" skill-dir)] None)))
  (setv files (skill-files skill-dir)
        data (dfor f files f (read-bytes skill-dir f))
        texts (dfor [f b] (.items data) f (as-text b))
        [meta mdiags] (skill-meta texts)
        diags (+ mdiags (lfor f files d (scan-file f (get data f) terms) d)))
  (when (or check (has-errors diags)) (return #(diags None)))
  (setv manifest {"name" (get meta "name") "description" (get meta "description")
                  "files" files "tools" (list-tools files)}
        path (or out-path (default-out skill-dir (get meta "name")))
        entries (dict data))
  (setv (get entries "manifest.tdg") (.encode (manifest-text manifest) "utf-8"))
  (write-atomic-bytes path (zip-bytes entries))
  (write-aimpack path entries)
  #(diags (Bundle path (tuple files) manifest)))

;; ---------------------------------------------------------------- plugin copy

(defn bundle-contents [bundle]
  "The skill files a written BUNDLE holds (name -> bytes), its manifest excluded."
  (with [z (zipfile.ZipFile bundle.path)]
    (dfor f bundle.files f (.read z f))))

(defn plugin-differences [want plugin-dir]
  "Sorted relative paths that differ between WANT (name -> bytes) and PLUGIN-DIR: changed, missing or extra."
  (setv have (set (skill-files plugin-dir)))
  (sorted (+ (lfor f want :if (or (not-in f have) (!= (read-bytes plugin-dir f) (get want f))) f)
             (lfor f have :if (not-in f want) f))))

(defn remove-empty-dirs [root]
  "Delete directories under ROOT left empty, deepest first; ROOT itself stays."
  (for [[d dirs fs] (os.walk root :topdown False)]
    (when (and (!= (os.path.abspath d) (os.path.abspath root)) (not (os.listdir d)))
      (os.rmdir d))))

(defn reflect-plugin [bundle plugin-dir [check False]]
  "Write BUNDLE's files into PLUGIN-DIR and remove files it no longer holds; the plugin copy is never a source.
  With CHECK, write nothing and return one PK010 per differing, missing or extra path."
  (when (not (isinstance plugin-dir str)) (raise (TypeError "plugin-dir must be a str")))
  (when (not (os.path.isdir plugin-dir)) (raise (FileNotFoundError plugin-dir)))
  (setv want (bundle-contents bundle) diff (plugin-differences want plugin-dir))
  (when check
    (return (lfor p diff (err "PK010" "plugin copy differs from the bundle" p))))
  (for [p diff]
    (setv target (os.path.join plugin-dir p))
    (if (in p want) (write-atomic-bytes target (get want p)) (os.remove target)))
  (remove-empty-dirs plugin-dir)
  [])
