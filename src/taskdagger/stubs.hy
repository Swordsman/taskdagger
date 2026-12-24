"Generates a stand-in callable per contract from its signature and fixtures so dependants can build against it."

(import os
        re
        hy
        taskdagger.nodes [Sym Kw Str Int SList]
        taskdagger.reader [read-text]
        taskdagger.writer [write-canonical]
        taskdagger.model [field plist]
        taskdagger.fixtures [from-data entry-of expand-fixtures]
        taskdagger.hashing [hash-input-from-form signature-hash]
        taskdagger.manifest [defaults get-setting records-path]
        taskdagger.fsutil [resolve-in-root atomic-write])

(setv LANGUAGES {"python" ".py" "hy" ".hy"}
      HASH-RE (re.compile r"signature-hash ([0-9a-f]{16})"))

(defclass StubError [ValueError]
  "K001 no :entry, K002 unsupported language, K003 no output fixture."
  (defn __init__ [self code message]
    (.__init__ (super) f"{code}: {message}")
    (setv self.code code)))

;; ---------------------------------------------------------------- contract facts

(defn output-fixtures [model contract]
  "[(input-node, output-node)] of CONTRACT's fixtures that carry :expected-output."
  (lfor fx (expand-fixtures model contract)
        :setv p (plist (SList (cut fx 2 None)))
        :if (in "expected-output" p)
        #((.get p "input" (SList [])) (get p "expected-output"))))

(defn param-names [pairs]
  "Mangled input keys of PAIRS in first-seen order."
  (setv out [])
  (for [[inp _] pairs :if (isinstance inp SList) k (cut inp None None 2)
        :if (and (isinstance k Kw) (not-in (hy.mangle (str k)) out))]
    (.append out (hy.mangle (str k))))
  out)

(defn stub-facts [model contract-id language]
  "{id name params pairs hash} for CONTRACT-ID, or StubError."
  (setv contract (get model.index contract-id))
  (when (not-in language LANGUAGES)
    (raise (StubError "K002" f"unsupported stub language {language !r}")))
  (setv entry (entry-of contract))
  (when (is entry None)
    (raise (StubError "K001" f"contract {contract-id} has no :entry")))
  (setv pairs (output-fixtures model contract))
  (when (not pairs)
    (raise (StubError "K003" f"contract {contract-id} has no output fixture")))
  {"id" contract-id "name" (hy.mangle (get (.partition entry ":") 2)) "pairs" pairs
   "params" (param-names pairs)
   "hash" (. (signature-hash (hash-input-from-form model contract) 2) short)})

(defn header [facts]
  f"taskdagger stub for {(get facts "id")} signature-hash {(get facts "hash")}")

;; ---------------------------------------------------------------- python

(defn plain [x]
  "X with node atoms turned into plain Python values, for repr."
  (cond (isinstance x dict) (dfor [k v] (.items x) (str k) (plain v))
        (isinstance x list) (lfor y x (plain y))
        (isinstance x Int) (int x)
        (isinstance x #(Sym Kw Str)) (str x)
        True x))

(defn full-input [params inp]
  (setv d (from-data inp) d (if (isinstance d dict) d {}))
  (dfor p params p (plain (.get d p))))

(defn python-stub [facts]
  (setv ps (get facts "params")
        table (lfor [i o] (get facts "pairs") #((full-input ps i) (plain (from-data o))))
        sig (.join ", " (+ (if ps ["*"] []) (lfor p ps f"{p}=None")))
        args (.join ", " (lfor p ps f"{p !r}: {p}")))
  (.join "\n" [f"# {(header facts)}"
               f"def {(get facts "name")}({sig}):"
               f"    args = {{{args}}}"
               f"    for inp, out in {table !r}:"
               "        if args == inp:"
               "            return out"
               f"    raise NotImplementedError({(+ (get facts "id") ": no fixture matches these arguments") !r})"
               ""]))

;; ---------------------------------------------------------------- hy

(defn quote-hy [s]
  (+ "\"" (.replace (.replace (.replace s "\\" "\\\\") "\"" "\\\"") "\n" "\\n") "\""))

(defn hy-literal [x]
  "Hy source text of a plain Python value (None, bool, int, str, list, dict)."
  (cond (is x None) "None"
        (isinstance x bool) (if x "True" "False")
        (isinstance x int) (str x)
        (isinstance x str) (quote-hy x)
        (isinstance x list) (+ "[" (.join " " (map hy-literal x)) "]")
        (isinstance x dict) (+ "{" (.join " " (lfor [k v] (.items x) (+ (quote-hy k) " " (hy-literal v)))) "}")
        True (raise (TypeError f"hy stub: unsupported value {x !r}"))))

(defn hy-stub [facts]
  "Self-contained Hy defn answering from a literal fixture table."
  (setv ps (get facts "params")
        table (lfor [i o] (get facts "pairs") [(full-input ps i) (plain (from-data o))])
        sig (if ps (+ "[* " (.join " " (lfor p ps f"[{p} None]")) "]") "[]")
        args (+ "{" (.join " " (lfor p ps f"{(quote-hy p)} {p}")) "}"))
  (.join "\n" [f";; {(header facts)}"
               f"(defn {(get facts "name")} {sig}"
               f"  (setv args {args})"
               f"  (for [[inp out] {(hy-literal table)}]"
               "    (when (= args inp) (return out)))"
               f"  (raise (NotImplementedError {(quote-hy (+ (get facts "id") ": no fixture matches these arguments"))})))"
               ""]))

;; ---------------------------------------------------------------- public

(defn generate-stub [model contract-id [language "python"]]
  "Stub source text for CONTRACT-ID in LANGUAGE."
  (setv facts (stub-facts model contract-id language))
  (if (= language "python") (python-stub facts) (hy-stub facts)))

(defn existing-hash [path]
  (when (os.path.isfile path)
    (with [f (open path :encoding "utf-8")]
      (setv m (.search HASH-RE (.readline f))))
    (when m (.group m 1))))

(defn should-write? [policy path new-hash]
  (cond (not (os.path.exists path)) True
        (= policy "always") True
        (= policy "never") False
        (= policy "if-contract-changed") (!= (existing-hash path) new-hash)
        True (raise (ValueError f"unknown stubs.overwrite policy {policy !r}"))))

(defn write-stub [root model contract-id [language "python"] [manifest None]]
  "Write the stub under ROOT/STUB-BASE/; root-relative path, or None when the overwrite policy skips it."
  (setv text (generate-stub model contract-id language)
        m (or manifest (defaults))
        rel (+ (records-path root (get-setting m "stubs.output-path")) "/" contract-id (get LANGUAGES language))
        full (resolve-in-root root rel))
  (when (not (should-write? (get-setting m "stubs.overwrite") full (.group (.search HASH-RE text) 1)))
    (return None))
  (os.makedirs (os.path.dirname full) :exist-ok True)
  (atomic-write full text)
  rel)
