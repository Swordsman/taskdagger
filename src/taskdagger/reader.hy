"In-house reader for the one grammar: lists, symbols, strings, integers, keywords, ; comments."

(import re
        taskdagger.nodes [Pos Sym Kw Str Int SList])

(setv SYMBOL-CHARS (frozenset "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_+*/<>=!?|%&$^")
      WHITESPACE (frozenset " \t\n\r")
      DELIMITERS (frozenset " \t\n\r()\";")
      FORBIDDEN (frozenset "[]{}'`,#~@.")
      INT-RE (re.compile r"-?(0|[1-9][0-9]*)")
      NUMERIC-RE (re.compile r"-?[0-9]")
      ESCAPES {"\"" "\"" "\\" "\\" "n" "\n" "t" "\t"})

(defclass ReadError [Exception]
  "A syntax error: code R001..R007, message, and the Pos where it was found."
  (defn __init__ [self code message pos]
    (.__init__ (super) (+ (if pos f"{pos.origin}:{pos.line}:{pos.col}: " "") f"{code}: {message}"))
    (setv self.code code
          self.message message
          self.pos pos)))

(defclass Scanner []
  "Cursor over source text that tracks 1-based line and column."
  (defn __init__ [self text origin]
    (setv self.text text self.origin origin self.i 0 self.line 1 self.col 1))
  (defn peek [self]
    (if (< self.i (len self.text)) (get self.text self.i) None))
  (defn pos [self]
    (Pos self.origin self.line self.col))
  (defn advance [self]
    (setv c (get self.text self.i))
    (+= self.i 1)
    (if (= c "\n")
        (setv self.line (+ self.line 1) self.col 1)
        (+= self.col 1))
    c)
  (defn fail [self code message [pos None]]
    (raise (ReadError code message (or pos (.pos self))))))

(defn skip-blank [sc]
  "Skip whitespace and ; comments."
  (while True
    (setv c (.peek sc))
    (cond (and c (in c WHITESPACE)) (.advance sc)
          (= c ";") (while (and (.peek sc) (!= (.peek sc) "\n")) (.advance sc))
          True (break))))

(defn read-string [sc]
  "A Str from an opening quote; R003 unterminated, R004 bad escape."
  (setv start (.pos sc) out [])
  (.advance sc)
  (while True
    (setv c (.peek sc))
    (cond (is c None) (.fail sc "R003" "unterminated string" start)
          (= c "\"") (do (.advance sc) (return (Str (.join "" out) start)))
          (= c "\\") (do (setv epos (.pos sc))
                         (.advance sc)
                         (setv e (.peek sc))
                         (when (is e None)
                           (.fail sc "R003" "unterminated string" start))
                         (when (not (in e ESCAPES))
                           (.fail sc "R004" (+ "bad escape \\" e) epos))
                         (.advance sc)
                         (.append out (get ESCAPES e)))
          True (.append out (.advance sc)))))

(defn read-token [sc]
  "[text pos [char-positions]] of the run of non-delimiter characters at the cursor."
  (setv start (.pos sc) chars [])
  (while (and (.peek sc) (not (in (.peek sc) DELIMITERS)))
    (.append chars #((.peek sc) (.pos sc)))
    (.advance sc))
  #((.join "" (gfor [c _] chars c)) start chars))

(defn check-symbol-chars [sc chars]
  "R006 at the first character that is not a symbol character."
  (for [[c p] chars :if (not (in c SYMBOL-CHARS))]
    (.fail sc "R006" f"forbidden character {c !r}" p)))

(defn check-forbidden [sc chars]
  "R006 at the first forbidden or non-ASCII character, checked before numeric classification; a dot stays R005 (decimal point)."
  (for [[c p] chars :if (and (!= c ".") (or (in c FORBIDDEN) (> (ord c) 127)))]
    (.fail sc "R006" f"forbidden character {c !r}" p)))

(defn atom-of [sc text start chars]
  "Classify a token as Kw, Int or Sym."
  (cond (.startswith text ":")
          (do (when (or (= text ":") (not (in (get text 1) SYMBOL-CHARS)))
                (.fail sc "R007" "bare colon or empty keyword" start))
              (check-symbol-chars sc (cut chars 1 None))
              (Kw (cut text 1 None) start))
        (.match NUMERIC-RE text)
          (do (check-forbidden sc chars)
              (if (.fullmatch INT-RE text)
              (Int (int text) start)
                  (.fail sc "R005" f"bad number {text !r}" start)))
        True
          (do (check-symbol-chars sc chars)
              (Sym text start))))

(defn read-form [sc]
  "One node at the cursor (blank already skipped)."
  (setv c (.peek sc))
  (cond (= c "(") (read-list sc)
        (= c ")") (.fail sc "R002" "unexpected )")
        (= c "\"") (read-string sc)
        True (atom-of sc #* (read-token sc))))

(defn read-list [sc]
  "An SList from an opening paren; R001 when it never closes."
  (setv start (.pos sc) items [])
  (.advance sc)
  (while True
    (skip-blank sc)
    (setv c (.peek sc))
    (cond (is c None) (.fail sc "R001" "unclosed list" start)
          (= c ")") (do (.advance sc) (return (SList items start)))
          True (.append items (read-form sc)))))

(defn read-text [text [origin "<text>"]]
  "Every top-level node in TEXT; nothing is evaluated."
  (setv sc (Scanner text origin) nodes [])
  (while True
    (skip-blank sc)
    (when (is (.peek sc) None) (return nodes))
    (.append nodes (read-form sc))))

(defn read-file [path]
  "read-text of the UTF-8 file at PATH, with PATH as origin."
  (with [f (open path :encoding "utf-8")]
    (read-text (.read f) path)))
