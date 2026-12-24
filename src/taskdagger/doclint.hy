"Lints one skill document: required headings, references, reserved terms, word budget, repeated lines, truncation."

(import os
        re
        taskdagger.diag [Diagnostic]
        taskdagger.package [scan-reserved DEFAULT-TERMS])

(setv HEADING-RE (re.compile r"^#{1,6}\s+(.*?)\s*#*\s*$")
      FENCE-RE (re.compile r"^\s*(```|~~~)")
      LINK-RE (re.compile r"\[[^\]]*\]\(([^)\s]+)[^)]*\)")
      TICK-RE (re.compile r"`([^`\s]+)`")
      REF-PREFIXES #("references/" "scripts/"))

(defn diag [code message subject]
  (Diagnostic code "error" message :subject subject))

(defn check-args [path headings budget]
  (when (not (isinstance path str)) (raise (TypeError "path must be a str")))
  (when (not (isinstance headings list)) (raise (TypeError "headings must be a list")))
  (when (not (or (is budget None) (and (isinstance budget int) (not (isinstance budget bool)))))
    (raise (TypeError "budget must be an int or None"))))

(defn read-doc [path]
  (with [f (open path :encoding "utf-8" :newline "")] (.read f)))

(defn fence-flags [lines]
  "For each line, True when it lies inside or on a code fence; and whether a fence is left open."
  (setv flags [] open? False)
  (for [l lines]
    (if (FENCE-RE.match l)
        (do (.append flags True) (setv open? (not open?)))
        (.append flags open?)))
  #(flags open?))

(defn prose-lines [lines flags]
  (lfor [l f] (zip lines flags) :if (not f) l))

(defn doc-headings [prose]
  (lfor l prose :setv m (HEADING-RE.match l) :if m (.group m 1)))

(defn reference-target [target]
  (get (.split target "#") 0))

(defn doc-references [prose]
  "References as written, in order, without duplicates."
  (setv seen [])
  (for [l prose
        t (+ (LINK-RE.findall l) (TICK-RE.findall l))]
    (setv r (reference-target t))
    (when (and (.startswith r REF-PREFIXES) (not (in r seen)))
      (.append seen r)))
  seen)

(defn missing-headings [prose headings]
  (setv have (set (doc-headings prose)))
  (lfor h headings :if (not (in h have)) (diag "DL001" f"required heading missing: {h}" h)))

(defn dangling-references [prose skill-root]
  (lfor r (doc-references prose)
        :if (not (os.path.exists (os.path.join skill-root r)))
        (diag "DL002" f"referenced file missing: {r}" r)))

(defn reserved-terms [path text terms]
  (setv hits (scan-reserved path text (if (is terms None) DEFAULT-TERMS terms)))
  (lfor d hits :if (= d.code "PK001")
        :setv term (get (.rsplit d.subject ":" 1) -1)
        (diag "DL003" f"reserved term: {term}" term)))

(defn word-count [prose]
  (sum (gfor l prose (len (.split l)))))

(defn over-budget [path prose budget]
  (setv n (word-count prose))
  (if (and (is-not budget None) (> n budget))
      [(diag "DL004" f"{n} words, budget {budget}" path)]
      []))

(defn punctuation-only? [line]
  (not (re.search r"[A-Za-z0-9]" line)))

(defn repeated-lines [path lines flags]
  "DL005 for each non-blank prose line equal to the previous non-blank prose line."
  (setv out [] prev None)
  (for [[n l f] (zip (range 1 (+ 1 (len lines))) lines flags)]
    (when (and (not f) (.strip l))
      (when (and (= l prev) (not (punctuation-only? l)))
        (.append out (diag "DL005" f"line {n} repeats the previous line" f"{path}:{n}")))
      (setv prev l)))
  out)

(defn truncated [path text open?]
  (if (or open? (and text (not (.endswith text "\n"))) (not text))
      [(diag "DL006" "document truncated: no trailing newline or an unclosed code fence" path)]
      []))

(defn doc-lint [path headings budget [skill-root "skill"] [terms None]]
  "Every DL001-DL006 finding for the document at PATH."
  (check-args path headings budget)
  (setv text (read-doc path)
        lines (.splitlines text)
        [flags open?] (fence-flags lines)
        prose (prose-lines lines flags))
  (+ (missing-headings prose headings)
     (dangling-references prose skill-root)
     (reserved-terms path text terms)
     (over-budget path prose budget)
     (repeated-lines path lines flags)
     (truncated path text open?)))
