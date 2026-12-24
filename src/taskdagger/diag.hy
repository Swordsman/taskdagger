"The one finding record every check returns, and its renderings."

(import dataclasses [dataclass]
        typing [Any Optional])

(setv SEVERITIES #("error" "warning" "info"))

(defclass [(dataclass :frozen True)] Diagnostic []
  "A finding: code, severity, message, optional pos, subject and hint."
  #^ str code
  #^ str severity
  #^ str message
  (setv #^ Any pos None)
  (setv #^ (get Optional str) subject None)
  (setv #^ (get Optional str) hint None)
  (defn __post-init__ [self]
    (when (not (in self.severity SEVERITIES))
      (raise (ValueError f"severity must be one of {SEVERITIES}, got {self.severity !r}")))))

(defn check-list [diags]
  "DIAGS as a list, or TypeError when it is not a list or tuple of Diagnostics."
  (when (not (isinstance diags #(list tuple)))
    (raise (TypeError f"expected a list of Diagnostic, got {(. (type diags) __name__)}")))
  (for [d diags] (check-diag d))
  (list diags))

(defn check-diag [d]
  (when (not (isinstance d Diagnostic))
    (raise (TypeError f"expected a Diagnostic, got {(. (type d) __name__)}")))
  d)

(defn has-errors [diags]
  "True when any diagnostic has severity error."
  (any (gfor d (check-list diags) (= d.severity "error"))))

(defn location [d]
  "'origin:line:col' for D; without a pos its subject, so a diagnostic always names what it is about; else '-'."
  (cond (is-not d.pos None) f"{d.pos.origin}:{d.pos.line}:{d.pos.col}"
        d.subject (str d.subject)
        True "-"))

(defn format-text [d]
  "'origin:line:col: severity CODE: message' plus ' (hint: H)' when hinted."
  (check-diag d)
  (+ f"{(location d)}: {d.severity} {d.code}: {d.message}"
     (if (is d.hint None) "" f" (hint: {d.hint})")))

(defn to-plist [d]
  "Dict of code, severity, message and, when set, origin, line, col, subject, hint."
  (check-diag d)
  (setv out {"code" d.code "severity" d.severity "message" d.message})
  (when (is-not d.pos None)
    (.update out {"origin" d.pos.origin "line" d.pos.line "col" d.pos.col}))
  (for [k ["subject" "hint"]]
    (when (is-not (getattr d k) None)
      (setv (get out k) (getattr d k))))
  out)


(defn summary [diags]
  "Counts per severity, every severity present."
  (setv counts (dfor s SEVERITIES s 0))
  (for [d (check-list diags)]
    (+= (get counts d.severity) 1))
  counts)

(defn sort-key [d]
  (if (is d.pos None)
      #(0 "" 0 0 d.code)
      #(1 d.pos.origin d.pos.line d.pos.col d.code)))

(defn sort-diags [diags]
  "New stably sorted list: by origin, line, col, code; pos-less first."
  (sorted (check-list diags) :key sort-key))
