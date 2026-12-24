"Loads vocab/*.tdg into a registry and checks nodes against vocabulary types."

(import dataclasses [dataclass]
        pathlib [Path]
        typing [Any Optional]
        taskdagger.nodes [Sym Kw Str Int SList]
        taskdagger.reader [read-file]
        taskdagger.diag [Diagnostic])

(setv VOCAB-DIR (/ (. (Path __file__) parent) "vocab")
      ATOM-TYPES (frozenset ["sym" "str" "int" "bool" "kw" "any" "id" "sexpr" "gloss"])
      HEAD-TYPES (frozenset ["enum" "ref" "form" "or"])
      FORM-KEYS (frozenset ["layer" "doc" "args" "rest" "fields"])
      FIELD-KEYS (frozenset ["type" "required" "doc"]))

(defclass VocabError [Exception]
  "A malformed vocabulary file: a tool bug, never a user diagnostic."
  (defn __init__ [self message [origin None]]
    (.__init__ (super) (if origin f"{origin}: {message}" message))
    (setv self.code "VOCAB" self.message message self.origin origin)))

(defclass [(dataclass :frozen True)] FieldSpec []
  "One keyword field of a form."
  #^ str name
  #^ tuple type
  #^ bool required
  (setv #^ (get Optional str) doc None))

(defclass [(dataclass :frozen True)] FormSpec []
  "What one HEAD form may hold."
  #^ str head
  #^ str layer
  #^ (get Optional str) doc
  #^ tuple args
  #^ Any rest
  #^ dict fields)

(defclass [(dataclass :frozen True)] Vocab []
  "The closed vocabulary: forms by head plus the gloss grammar."
  #^ (get Optional str) version
  #^ dict forms
  #^ frozenset gloss-verbs
  #^ frozenset gloss-qualifiers)

;; ---------------------------------------------------------------- parsing vocab files

(defn split-items [node origin]
  "Positional items and a strict keyword dict of NODE (head excluded); VocabError on bad shape."
  (setv pos [] kws {} items (list (cut node 1 None)) i 0)
  (while (< i (len items))
    (setv x (get items i))
    (if (isinstance x Kw)
        (do (when (or (in (str x) kws) (>= (+ i 1) (len items)))
              (raise (VocabError f"bad or duplicate keyword :{x} in ({(get node 0)} ...)" origin)))
            (setv (get kws (str x)) (get items (+ i 1)))
            (+= i 2))
        (do (when kws
              (raise (VocabError f"positional item after a keyword in ({(get node 0)} ...)" origin)))
            (.append pos x)
            (+= i 1))))
  #(pos kws))

(defn sym-names [items origin what]
  "Tuple of plain strs for ITEMS, each a symbol."
  (when (or (not items) (not (all (gfor x items (isinstance x Sym)))))
    (raise (VocabError f"{what} needs one or more symbols" origin)))
  (tuple (gfor x items (str x))))

(defn parse-type [node origin]
  "A type tuple from a vocab type node."
  (cond (isinstance node Sym)
        (if (in (str node) ATOM-TYPES)
            #((str node))
            (raise (VocabError f"unknown type {node}" origin)))
        (and (isinstance node SList) node (isinstance (get node 0) Sym))
        (do (setv k (str (get node 0)) rest (list (cut node 1 None)))
            (cond (in k #("enum" "ref" "form")) #(k (sym-names rest origin k))
                  (= k "list") (if (= (len rest) 1)
                                   #("list" (parse-type (get rest 0) origin))
                                   (raise (VocabError "list takes one type" origin)))
                  (= k "or") (if rest
                                 #("or" (tuple (gfor t rest (parse-type t origin))))
                                 (raise (VocabError "or takes one or more types" origin)))
                  True (raise (VocabError f"unknown type head {k}" origin))))
        True (raise (VocabError f"malformed type {node !r}" origin))))

(defn opt-str [kws key origin]
  "The Str at KEY as a plain str, None when absent."
  (setv v (.get kws key))
  (cond (is v None) None
        (isinstance v Str) (str v)
        True (raise (VocabError f":{key} must be a string" origin))))

(defn parse-field [node origin]
  "FieldSpec from (field NAME :type T [:required true] [:doc S])."
  (when (not (and (isinstance node SList) node (= (get node 0) "field")))
    (raise (VocabError f"expected (field ...), got {node !r}" origin)))
  (setv [pos kws] (split-items node origin))
  (when (or (!= (len pos) 1) (not (isinstance (get pos 0) Sym)))
    (raise (VocabError "field needs exactly one name symbol" origin)))
  (check-keys kws FIELD-KEYS origin)
  (when (not-in "type" kws)
    (raise (VocabError f"field {(get pos 0)} has no :type" origin)))
  (setv req (.get kws "required" (Sym "false")))
  (when (not (and (isinstance req Sym) (in req #("true" "false"))))
    (raise (VocabError ":required must be true or false" origin)))
  (FieldSpec (str (get pos 0)) (parse-type (get kws "type") origin) (= req "true")
             (opt-str kws "doc" origin)))

(defn check-keys [kws allowed origin]
  (for [k kws]
    (when (not-in k allowed)
      (raise (VocabError f"unknown vocab key :{k}" origin)))))

(defn list-of [kws key origin]
  "The SList at KEY as a list, [] when absent."
  (setv v (.get kws key))
  (cond (is v None) []
        (isinstance v SList) (list v)
        True (raise (VocabError f":{key} must be a list" origin))))

(defn parse-form-spec [node origin]
  "FormSpec from (form HEAD :layer L ...)."
  (setv [pos kws] (split-items node origin))
  (when (or (!= (len pos) 1) (not (isinstance (get pos 0) Sym)))
    (raise (VocabError "form needs exactly one head symbol" origin)))
  (check-keys kws FORM-KEYS origin)
  (setv layer (.get kws "layer"))
  (when (not (isinstance layer Sym))
    (raise (VocabError f"form {(get pos 0)} needs a :layer symbol" origin)))
  (setv fields {})
  (for [f (list-of kws "fields" origin)]
    (setv spec (parse-field f origin))
    (when (in spec.name fields)
      (raise (VocabError f"duplicate field {spec.name} in form {(get pos 0)}" origin)))
    (setv (get fields spec.name) spec))
  (FormSpec (str (get pos 0)) (str layer) (opt-str kws "doc" origin)
            (tuple (gfor a (list-of kws "args" origin) (parse-type a origin)))
            (if (in "rest" kws) (parse-type (get kws "rest") origin) None)
            fields))

(defn add-entry [acc node origin]
  "Fold one top-level vocab NODE into ACC (a dict of version, forms, verbs, quals)."
  (when (not (and (isinstance node SList) node (isinstance (get node 0) Sym)))
    (raise (VocabError f"expected a form, got {node !r}" origin)))
  (setv head (str (get node 0)))
  (cond (= head "form")
        (do (setv spec (parse-form-spec node origin))
            (when (in spec.head (get acc "forms"))
              (raise (VocabError f"form {spec.head} declared twice" origin)))
            (setv (get acc "forms" spec.head) spec))
        (= head "vocab")
        (do (setv [_ kws] (split-items node origin))
            (when (is (get acc "version") None)
              (setv (get acc "version") (opt-str kws "version" origin))))
        (= head "gloss-verbs")
        (.update (get acc "verbs") (sym-names (cut node 1 None) origin head))
        (= head "gloss-qualifiers")
        (.update (get acc "quals") (sym-names (cut node 1 None) origin head))
        True (raise (VocabError f"unknown vocab form {head}" origin))))

(defn read-vocab-file [path]
  "Nodes of one vocab file; read errors become VocabError."
  (try (read-file path)
       (except [e Exception]
         (raise (VocabError f"cannot read vocab: {e}" (str path))))))

(defn load-vocab [[paths None]]
  "Vocab from PATHS, or from every *.tdg in the package vocab directory when None."
  (setv files (if (is paths None) (sorted (.glob VOCAB-DIR "*.tdg")) paths)
        acc {"version" None "forms" {} "verbs" (set) "quals" (set)})
  (for [p files]
    (for [node (read-vocab-file (str p))]
      (add-entry acc node (str p))))
  (Vocab (get acc "version") (get acc "forms")
         (frozenset (get acc "verbs")) (frozenset (get acc "quals"))))

;; ---------------------------------------------------------------- checking nodes

(defn diag [code message node subject]
  "An error Diagnostic at NODE's position."
  (Diagnostic code "error" message :pos (getattr node "pos" None) :subject subject))

(defn headed? [node]
  (and (isinstance node SList) (> (len node) 0) (isinstance (get node 0) Sym)))

(defn id-node? [node]
  (or (isinstance node Sym) (isinstance node Str)))

(defn type-text [t]
  "Readable text of a type tuple."
  (setv k (get t 0))
  (cond (= (len t) 1) k
        (in k #("enum" "ref" "form")) (+ "(" k " " (.join " " (get t 1)) ")")
        (= k "list") (+ "(list " (type-text (get t 1)) ")")
        True (+ "(or " (.join " " (gfor x (get t 1) (type-text x))) ")")))

(defn mismatch [t node path]
  [(diag "V005" f"expected {(type-text t)}" node path)])

(setv ATOM-CHECKS
  {"sym" (fn [n] (isinstance n Sym))
   "str" (fn [n] (isinstance n Str))
   "int" (fn [n] (isinstance n Int))
   "kw" (fn [n] (isinstance n Kw))
   "bool" (fn [n] (and (isinstance n Sym) (in n #("true" "false"))))
   "id" id-node?
   "any" (fn [n] True)
   "sexpr" (fn [n] True)})

(defn check-gloss [vocab node path]
  "Diagnostics for a gloss (VERB OBJECT [:QUALIFIER SYMBOL]*)."
  (when (not (and (headed? node) (>= (len node) 2) (isinstance (get node 1) Sym)
                  (= (% (- (len node) 2) 2) 0)))
    (return (mismatch #("gloss") node path)))
  (setv out [])
  (when (not-in (str (get node 0)) vocab.gloss-verbs)
    (.append out (diag "V010" f"unknown gloss verb {(get node 0)}" node path)))
  (for [i (range 2 (len node) 2)]
    (setv q (get node i) v (get node (+ i 1)))
    (cond (not (and (isinstance q Kw) (isinstance v Sym)))
          (.extend out (mismatch #("gloss") node path))
          (not-in (str q) vocab.gloss-qualifiers)
          (.append out (diag "V011" f"unknown gloss qualifier :{q}" q path))))
  out)

(defn check-form-type [vocab heads node path]
  "Diagnostics for a nested form restricted to HEADS."
  (if (headed? node)
      (check-form vocab node (frozenset heads) path)
      (mismatch #("form" heads) node path)))

(defn check-or [vocab alts node path]
  "Diagnostics for an (or ...) type: the form alternative naming NODE's head, else any clean alternative."
  (setv form-heads (lfor t alts :if (= (get t 0) "form") h (get t 1) h))
  (when (and (headed? node) (in (str (get node 0)) form-heads))
    (return (check-form vocab node (frozenset form-heads) path)))
  (for [t alts :if (!= (get t 0) "form")]
    (when (not (check-value vocab t node path))
      (return [])))
  (if (and (headed? node) form-heads)
      [(diag "V013" f"form ({(get node 0)} ...) not allowed here" node path)]
      (mismatch #("or" (tuple alts)) node path)))

(defn check-value [vocab type node path]
  "Diagnostics for NODE against TYPE; PATH is the subject of every finding here."
  (setv k (get type 0))
  (cond (in k ATOM-CHECKS) (if ((get ATOM-CHECKS k) node) [] (mismatch type node path))
        (= k "enum") (if (and (isinstance node Sym) (in (str node) (get type 1))) [] (mismatch type node path))
        (= k "ref") (if (id-node? node) [] (mismatch type node path))
        (= k "list") (if (isinstance node SList)
                         (lfor x node d (check-value vocab (get type 1) x path) d)
                         (mismatch type node path))
        (= k "form") (check-form-type vocab (get type 1) node path)
        (= k "or") (check-or vocab (get type 1) node path)
        (= k "gloss") (check-gloss vocab node path)
        True (raise (ValueError f"unknown type {type !r}"))))

(defn split-form [node base [body-ok False]]
  "Positional items, ordered [(Kw, value)] pairs and structural diagnostics (V007 V008 V012).
  With BODY-OK (a form whose spec has :rest sexpr, e.g. template and macro bodies) items after the fields are body items, kept positional."
  (setv pos [] pairs [] seen (set) out [] i 1)
  (while (< i (len node))
    (setv x (get node i))
    (cond (and (not pairs) (not seen) (not (isinstance x Kw)))
          (do (.append pos x) (+= i 1))
          (and body-ok (not (isinstance x Kw)))
          (do (.append pos x) (+= i 1))
          (not (isinstance x Kw))
          (do (.append out (diag "V012" "positional item after a keyword" x base)) (+= i 1))
          (or (>= (+ i 1) (len node)) (isinstance (get node (+ i 1)) Kw))
          (do (.append out (diag "V008" f"keyword :{x} has no value" x f"{base} :{x}"))
              (.add seen (str x)) (+= i 1))
          (in (str x) seen)
          (do (.append out (diag "V007" f"duplicate field :{x}" x f"{base} :{x}")) (+= i 2))
          True
          (do (.append pairs #(x (get node (+ i 1)))) (.add seen (str x)) (+= i 2))))
  #(pos pairs (frozenset seen) out))

(defn form-id [spec pos]
  "The id text of a form whose first arg is an id or symbol, else None."
  (when (and spec.args pos (in (get spec.args 0) #(#("id") #("sym"))) (id-node? (get pos 0)))
    (str (get pos 0))))

(defn subject-base [head fid path]
  (cond fid f"{head} {fid}"
        path f"{path} ({head})"
        True head))

(defn check-positionals [vocab spec pos node base]
  (setv out [])
  (when (< (len pos) (len spec.args))
    (.append out (diag "V003" f"missing positional item {(+ (len pos) 1)}" node base)))
  (for [[i x] (enumerate pos)]
    (setv t (if (< i (len spec.args)) (get spec.args i) spec.rest))
    (if (is t None)
        (.append out (diag "V004" f"extra positional item {(+ i 1)}" x base))
        (.extend out (check-value vocab t x base))))
  out)

(defn check-fields [vocab spec pairs seen node base]
  (setv out [])
  (for [[k v] pairs]
    (setv fs (.get spec.fields (str k)))
    (if (is fs None)
        (.append out (diag "V006" f"unknown field :{k}" k f"{base} :{k}"))
        (.extend out (check-value vocab fs.type v f"{base} :{k}"))))
  (for [fs (.values spec.fields)]
    (when (and fs.required (not-in fs.name seen))
      (.append out (diag "V009" f"required field :{fs.name} missing" node f"{base} :{fs.name}"))))
  out)

(defn check-form [vocab node [allowed None] [path ""]]
  "Diagnostics for NODE as a vocabulary form; ALLOWED limits its head."
  (when (not (headed? node))
    (return [(diag "V002" "not a non-empty list with a symbol head" node
                   (if (and (isinstance node SList) node) (str (get node 0)) None))]))
  (setv head (str (get node 0)))
  (when (and (is-not allowed None) (not-in head allowed))
    (return [(diag "V013" f"form ({head} ...) not allowed here" node (or path head))]))
  (setv spec (.get vocab.forms head))
  (when (is spec None)
    (return [(diag "V001" f"unknown head {head}" node head)]))
  (setv base-guess (subject-base head None path)
        body-ok (= spec.rest #("sexpr"))
        [pos pairs seen structural] (split-form node base-guess body-ok)
        base (subject-base head (form-id spec pos) path))
  (when (!= base base-guess)
    (setv [pos pairs seen structural] (split-form node base body-ok)))
  (+ structural
     (check-positionals vocab spec pos node base)
     (check-fields vocab spec pairs seen node base)))
