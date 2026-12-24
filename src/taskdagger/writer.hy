"Canonical and pretty serialisation of nodes, and node identity."

(import functools
        hashlib
        hy
        hy.models [Symbol]
        taskdagger.nodes [node-kind]
        taskdagger.reader [SYMBOL-CHARS NUMERIC-RE])

(setv ESCAPES {"\\" "\\\\" "\"" "\\\"" "\n" "\\n" "\t" "\\t"})

(defclass WriteError [ValueError]
  "A node cannot be written canonically (W001 control character in a string, W002 Sym or Kw text that would not read back, W003 Hy-only source syntax)."
  (defn __init__ [self code message]
    (.__init__ (super) f"{code}: {message}")
    (setv self.code code)))

(defn escape-char [c]
  (cond (in c ESCAPES) (get ESCAPES c)
        (or (< (ord c) 0x20) (= (ord c) 0x7f))
          (raise (WriteError "W001" f"control character U+{(ord c) :04X} in string"))
        True c))

(defn quote-str [s]
  (+ "\"" (.join "" (map escape-char s)) "\""))

(defn [(functools.lru-cache :maxsize None)] hy-symbol? [t]
  "True when Hy reads T as a symbol (Hy reads +1, NaN, Inf, 1e5 and .5 as numbers)."
  (try (isinstance (hy.read t) Symbol) (except [Exception] False)))

(defn symbol-text [node kind]
  "NODE's text, or WriteError W002 when it would not read back as the same Sym or Kw, by the in-house reader or by Hy."
  (setv t (str.__str__ node))
  (when (or (not t) (not (all (gfor c t (in c SYMBOL-CHARS))))
            (and (= kind "sym") (or (.match NUMERIC-RE t) (not (hy-symbol? t)))))
    (raise (WriteError "W002" f"{kind} text {t !r} would not read back")))
  t)

(defn write-atom [node kind]
  (cond (= kind "sym") (symbol-text node kind)
        (= kind "kw") (+ ":" (symbol-text node kind))
        (= kind "int") (str (int node))
        (= kind "str") (quote-str node)
        (= kind "code") (raise (WriteError "W003" f"Hy-only source syntax has no canonical form: {node.text !r}"))))

(defn write-canonical [node]
  "Single-line canonical text of NODE, independent of positions and layout."
  (setv kind (node-kind node))
  (if (= kind "list")
      (+ "(" (.join " " (map write-canonical node)) ")")
      (write-atom node kind)))

(defn write-source [node]
  "Single-line text of a source NODE for identity: write-canonical, except that Hy-only syntax (Code: a bracket list,
  a dict, a float) is written as hy.repr of its Hy model, which is layout-free too. Never for expanded output, which is
  canonical (W003)."
  (setv kind (node-kind node))
  (cond (= kind "list") (+ "(" (.join " " (map write-source node)) ")")
        (= kind "code") (hy.repr node.model)
        True (write-atom node kind)))

(defn sha256-hex [text]
  (.hexdigest (hashlib.sha256 (.encode text "utf-8"))))

(defn digest [node]
  "Full lowercase hex SHA-256 of NODE's canonical UTF-8 bytes."
  (sha256-hex (write-canonical node)))

(defn digest-forms [nodes]
  "SHA-256 of the canonical forms of NODES joined by single newlines."
  (when (not (isinstance nodes #(list tuple)))
    (raise (TypeError f"digest-forms needs a list or tuple, got {(. (type nodes) __name__)}")))
  (sha256-hex (.join "\n" (map write-canonical nodes))))

(defn kw? [node]
  (= (node-kind node) "kw"))

(defn group-fields [items]
  "Rows for ITEMS: a keyword with its following value, or a lone item."
  (setv rows [] i 0)
  (while (< i (len items))
    (setv item (get items i))
    (if (and (kw? item) (< (+ i 1) (len items)) (not (kw? (get items (+ i 1)))))
        (do (.append rows [item (get items (+ i 1))]) (+= i 2))
        (do (.append rows [item]) (+= i 1))))
  rows)

(defn pretty-row [row col width]
  "A row of one or two nodes starting at COL."
  (if (= (len row) 1)
      (pretty (get row 0) col width)
      (do (setv head (write-canonical (get row 0)))
          (+ head " " (pretty (get row 1) (+ col (len head) 1) width)))))

(defn pretty [node col width]
  "NODE laid out from column COL (0-based); continuation lines are indented."
  (setv flat (write-canonical node))
  (if (or (<= (+ col (len flat)) width) (!= (node-kind node) "list") (< (len node) 2))
      flat
      (do (setv lead (if (and (> (len node) 1) (not (kw? (get node 1)))) 2 1)
                first-row (cut node 0 lead)
                first (pretty-row first-row (+ col 1) width)
                pad (* " " (+ col 2))
                rest (lfor row (group-fields (cut node lead None))
                           (+ "\n" pad (pretty-row row (+ col 2) width))))
          (+ "(" first (.join "" rest) ")"))))

(defn write-pretty [nodes [width 100]]
  "Readable text of NODES: forms separated by a blank line, one trailing newline."
  (when (or (isinstance width bool) (not (isinstance width int)) (< width 1))
    (raise (ValueError f"width must be a positive int, got {width !r}")))
  (when (not (isinstance nodes #(list tuple)))
    (raise (TypeError f"write-pretty needs a list or tuple, got {(. (type nodes) __name__)}")))
  (+ (.join "\n\n" (gfor n nodes (pretty n 0 width))) "\n"))
