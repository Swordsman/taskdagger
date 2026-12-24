"Gloss forms rendered as controlled-English sentences, plus fixed STE checks."

(import re
        hy
        taskdagger.diag [Diagnostic])

(defclass GlossError [ValueError]
  "A gloss that cannot be rendered; .code is GL001, GL002 or GL003."
  (defn __init__ [self code message]
    (.__init__ (super) message)
    (setv self.code code self.message message)))

;; ---------------------------------------------------------------- phrases

(defn phrase [sym [terms None]]
  "Display phrase of SYM: the TERMS entry, else the symbol with - as spaces."
  (setv s (str sym) t (or terms {}))
  (cond (in s t) (str (get t s))
        (in (hy.mangle s) t) (str (get t (hy.mangle s)))
        True (.replace s "-" " ")))

(defn capitalise [text]
  (if text (+ (.upper (get text 0)) (cut text 1 None)) text))

;; ---------------------------------------------------------------- verb generators

(defn verb-default [verb]
  "Generator giving 'VERB OBJECT'."
  (fn [obj] f"{verb} {obj}"))

(setv CORE-VERBS #("defines" "enforces" "provides" "constrains" "enables" "gates" "dispatches"
                   "serializes" "journals" "evolves" "contains" "maps" "compresses" "isolates"
                   "surfaces" "mediates" "bounds" "tracks" "imports" "exports" "checks" "derives"
                   "renders" "parses" "hashes" "stores" "schedules" "generates" "verifies" "records"))

(setv GENERATORS
      (dict (lfor v CORE-VERBS [v (verb-default v)])))
(setv (get GENERATORS "contains") (fn [obj] f"contains {obj}")
      (get GENERATORS "gates") (fn [obj] f"gates {obj}")
      (get GENERATORS "maps") (fn [obj] f"maps {obj}"))

(setv QUALIFIERS {"via" "through {}" "for" "for {}" "when" "when {} holds" "unless" "unless {} holds"
                  "from" "from {}" "to" "to {}" "within" "within {}" "at" "at {}"})

(defn shipped-table []
  "A copy of the shipped verb dispatch table."
  (dict GENERATORS))

;; ---------------------------------------------------------------- render

(defn sym? [x]
  (and (isinstance x str) (= (. (type x) __name__) "Sym")))

(defn kw? [x]
  (and (isinstance x str) (= (. (type x) __name__) "Kw")))

(defn split-gloss [gloss]
  "[verb object pairs] of GLOSS, or GlossError GL003."
  (when (or (not (isinstance gloss list)) (< (len gloss) 2)
            (not (sym? (get gloss 0))) (not (sym? (get gloss 1)))
            (% (- (len gloss) 2) 2))
    (raise (GlossError "GL003" f"malformed gloss: {gloss !r}")))
  (setv rest (cut gloss 2 None)
        pairs (lfor i (range 0 (len rest) 2) #((get rest i) (get rest (+ i 1)))))
  (for [[k v] pairs]
    (when (or (not (kw? k)) (not (sym? v)))
      (raise (GlossError "GL003" f"malformed gloss qualifier pair {k !r} {v !r}"))))
  [(str (get gloss 0)) (get gloss 1) pairs])

(defn qualifier-phrase [key value terms]
  (when (not-in (str key) QUALIFIERS)
    (raise (GlossError "GL002" f"unknown gloss qualifier :{key}")))
  (.format (get QUALIFIERS (str key)) (phrase value terms)))

(defn render-gloss [gloss subject [terms None]]
  "One sentence for GLOSS about SUBJECT; TERMS maps symbols to display phrases."
  (setv [verb obj pairs] (split-gloss gloss))
  (when (not-in verb GENERATORS)
    (raise (GlossError "GL001" f"unknown gloss verb {verb}")))
  (setv parts (+ [(capitalise (phrase subject terms))
                  ((get GENERATORS verb) (phrase obj terms))]
                 (lfor [k v] pairs (qualifier-phrase k v terms))))
  (+ (.join " " parts) "."))

;; ---------------------------------------------------------------- table check

(defn check-table [vocab [table None]]
  "GL004 for every vocab verb without a generator and every generator without a vocab verb."
  (setv t (if (is table None) GENERATORS table))
  (when (not (isinstance t dict))
    (raise (TypeError f"table must be a dict, got {(. (type t) __name__)}")))
  (setv verbs (set (map str vocab.gloss-verbs)) gens (set (map str t)))
  (+ (lfor v (sorted (- verbs gens))
           (Diagnostic "GL004" "error" f"gloss verb {v} has no generator" :subject v))
     (lfor v (sorted (- gens verbs))
           (Diagnostic "GL004" "error" f"generator {v} has no vocab verb" :subject v))))

;; ---------------------------------------------------------------- STE

(setv BE-WORDS (frozenset ["is" "are" "was" "were" "be" "been" "being"])
      IRREGULAR (frozenset (.split "built done made given taken written known shown sent kept held run set read found chosen frozen drawn broken seen"))
      VAGUE (frozenset (.split "various etc appropriate some several stuff things properly relevant simply just basically"))
      MAX-WORDS 20)

(defn words-of [sentence]
  "Lower-cased words of SENTENCE with edge punctuation stripped; empty words dropped."
  (lfor w (.split sentence) :setv c (.lower (re.sub r"^\W+|\W+$" "" w)) :if c c))

(defn passive? [words]
  (any (gfor i (range (- (len words) 1))
             :setv nxt (get words (+ i 1))
             (and (in (get words i) BE-WORDS)
                  (or (.endswith nxt "ed") (in nxt IRREGULAR))))))

(defn ambiguous? [words meanings]
  (any (gfor w words (>= (len (set (.get meanings w []))) 2))))

(defn sentence-diags [sentence subject meanings]
  (setv words (words-of sentence) out [])
  (when (> (len (.split sentence)) MAX-WORDS)
    (.append out (Diagnostic "GL010" "warning" f"more than {MAX-WORDS} words" :subject subject)))
  (when (passive? words)
    (.append out (Diagnostic "GL011" "warning" "passive voice" :subject subject)))
  (when (any (gfor w words (in w VAGUE)))
    (.append out (Diagnostic "GL012" "warning" "vague word" :subject subject)))
  (when (ambiguous? words meanings)
    (.append out (Diagnostic "GL013" "error" "word with two or more meanings" :subject subject)))
  out)

(defn ste-check [sentences [meanings None]]
  "STE diagnostics for SENTENCES; subjects are s1, s2 ... by position."
  (when (not (isinstance sentences #(list tuple)))
    (raise (TypeError f"sentences must be a list, got {(. (type sentences) __name__)}")))
  (setv m (dfor [k v] (.items (or meanings {})) (.lower (str k)) (lfor x v (str x))))
  (lfor [i s] (enumerate sentences 1) d (sentence-diags (str s) f"s{i}" m) d))
