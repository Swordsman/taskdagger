"Node value types for parsed s-expressions, each with an optional source position."

(import dataclasses [dataclass])

(defclass [(dataclass :frozen True)] Pos []
  "A 1-based source position."
  #^ str origin
  #^ int line
  #^ int col
  (defn __post-init__ [self]
    (when (not (isinstance self.origin str))
      (raise (ValueError f"Pos origin must be str, got {(. (type self.origin) __name__)}")))
    (for [[name v] [["line" self.line] ["col" self.col]]]
      (when (or (isinstance v bool) (not (isinstance v int)) (< v 1))
        (raise (ValueError f"Pos {name} must be an int >= 1, got {v !r}"))))))

(defn check-pos [pos]
  "POS unchanged when it is a Pos or None, else TypeError."
  (when (not (or (is pos None) (isinstance pos Pos)))
    (raise (TypeError f"pos must be Pos or None, got {(. (type pos) __name__)}")))
  pos)

(defclass TextNode [str]
  "Base of Sym, Kw and Str: equal to plain str and to its own type, never to a sibling type."
  (defn __new__ [cls text [pos None]]
    (when (not (isinstance text str))
      (raise (TypeError f"{(. cls __name__)} needs str text, got {(. (type text) __name__)}")))
    (setv self (.__new__ str cls text)
          self.pos (check-pos pos))
    self)
  (defn __eq__ [self other]
    (if (and (isinstance other TextNode) (is-not (type other) (type self)))
        False
        (.__eq__ str self other)))
  (defn __ne__ [self other]
    (setv r (.__eq__ self other))
    (if (is r NotImplemented) r (not r)))
  (setv __hash__ str.__hash__)
  (defn __repr__ [self]
    f"{(. (type self) __name__)}({(.__repr__ str self)})"))

(defclass Sym [TextNode] "A symbol.")

(defclass Kw [TextNode] "A keyword; text is stored without the leading colon.")

(defclass Str [TextNode]
  "A string literal."
  (defn __repr__ [self] (.__repr__ str self)))

(defclass Int [int]
  "An integer literal; never wraps a bool."
  (defn __new__ [cls value [pos None]]
    (when (or (isinstance value bool) (not (isinstance value int)))
      (raise (TypeError f"Int needs an int, got {(. (type value) __name__)}")))
    (setv self (.__new__ int cls value)
          self.pos (check-pos pos))
    self)
  (defn __repr__ [self] (.__repr__ int self)))

(defclass SList [list]
  "A list form."
  (defn __init__ [self [items #()] [pos None]]
    (.__init__ (super) items)
    (setv self.pos (check-pos pos))))

(defclass Code []
  "Hy-only source syntax (bracket list, dict, float, f-string, ...): its Hy model and source text."
  (defn __init__ [self model text [pos None]]
    (when (not (isinstance text str))
      (raise (TypeError f"Code needs str text, got {(. (type text) __name__)}")))
    (setv self.model model
          self.text text
          self.pos (check-pos pos)))
  (defn __eq__ [self other]
    (if (isinstance other Code) (= self.text other.text) NotImplemented))
  (defn __hash__ [self] (hash #("code" self.text)))
  (defn __repr__ [self] f"Code({self.text !r})"))

(setv KINDS [[SList "list"] [Sym "sym"] [Kw "kw"] [Str "str"] [Int "int"] [Code "code"]])

(defn node-kind [x]
  "'list', 'sym', 'kw', 'str', 'int' or 'code' for a node; TypeError for anything else."
  (for [[cls name] KINDS]
    (when (isinstance x cls) (return name)))
  (raise (TypeError f"not a node: {(. (type x) __name__)}")))
