"Pure maturity rules: the legal transition table, promotion of observed contracts, staleness, observed skeletons, seam retirement."

(import ast
        taskdagger.diag [Diagnostic]
        taskdagger.nodes [Sym Kw Str Int SList]
        taskdagger.hashing [hash-v2 short-hash])

(setv MATURITIES #("observed" "provisional" "frozen" "broken")
      TARGETS (+ MATURITIES #("discarded"))
      LEGAL #{#("observed" "provisional") #("observed" "frozen") #("observed" "discarded")
              #("provisional" "frozen") #("frozen" "broken") #("broken" "provisional")}
      VIAS #("fixtures" "ratification")
      EXTRACTOR "taskdagger.maturity:extract-skeleton")

(defn err [code message subject [severity "error"]]
  (Diagnostic code severity message :subject subject))

;; ---------------------------------------------------------------- f-transition

(defn transition [current target subject [gate-ok False] [reason None] [via-promote False]]
  "(new-maturity, diagnostics) for moving CURRENT to TARGET; on any error new-maturity is CURRENT."
  (when (not-in current MATURITIES) (raise (ValueError f"unknown maturity {current !r}")))
  (when (not-in target TARGETS) (raise (ValueError f"unknown target maturity {target !r}")))
  (setv fail (fn [code msg [sev "error"]] #(current [(err code msg subject sev)])))
  (cond (= current target) (fail "C102" f"already {current}" "warning")
        (not-in #(current target) LEGAL) (fail "C101" f"illegal transition {current} -> {target}")
        (and (= current "observed") (= target "frozen") (not via-promote))
        (fail "C101" "observed contracts reach frozen only by promote")
        (and (= current "provisional") (= target "frozen") (not gate-ok))
        (fail "C103" "freeze needs a passing freeze gate")
        (and (= target "broken") (not reason)) (fail "C104" "breaking a frozen contract needs a reason")
        True #(target [])))

;; ---------------------------------------------------------------- f-promote

(defn promote [current subject via [evidence None] [rationale None] [by None]]
  "(maturity, provenance record, diagnostics) for promoting an observed contract via fixtures or ratification."
  (when (not-in via VIAS) (raise (ValueError f"unknown via {via !r}")))
  (setv items (list (or evidence []))
        record {"via" via "by" by "rationale" rationale "evidence-count" (len items)})
  (setv problem
        (cond (!= current "observed") (err "C110" f"only observed contracts are promoted, not {current}" subject)
              (and (= via "fixtures") (or (not items) (not (all (gfor e items e.ok)))))
              (err "C111" "fixture evidence is empty or failing" subject)
              (and (= via "ratification") (not (and rationale by)))
              (err "C112" "ratification needs a rationale and a reviewer" subject)
              True None))
  (if problem
      #(current record [problem])
      (do (setv [m diags] (transition current "frozen" subject :via-promote True))
          #(m record diags))))

;; ---------------------------------------------------------------- f-is-stale

(defn is-stale [recorded-full current]
  "True when the recorded v2 full hash differs from hash-v2 of CURRENT; ValueError for a malformed record."
  (short-hash recorded-full)
  (!= recorded-full (. (hash-v2 current) full)))

;; ---------------------------------------------------------------- skeletons

(defn find-function [tree name]
  (for [n (ast.walk tree)]
    (when (and (isinstance n #(ast.FunctionDef ast.AsyncFunctionDef)) (= n.name name))
      (return n)))
  (raise (KeyError f"function {name} not defined in source")))

(defn signature-text [fn-node]
  (+ fn-node.name "(" (ast.unparse fn-node.args) ")"
     (if fn-node.returns (+ " -> " (ast.unparse fn-node.returns)) "")))

(defn extract-skeleton [source name source-file commit at]
  "Observed contract node for Python function NAME in SOURCE; KeyError when absent, SyntaxError for bad source."
  (setv f (find-function (ast.parse source) name))
  (SList [(Sym "contract") (Sym (+ "f-" (.replace name "_" "-")))
          (Kw "level") (Sym "function") (Kw "maturity") (Sym "observed")
          (Kw "interface") (SList [(Sym "interface") (Kw "signature") (Str (signature-text f))
                                   (Kw "side-effects") (SList [(Sym "unknown")])])
          (Kw "provenance") (SList [(Sym "provenance") (Kw "source-file") (Str source-file) (Kw "commit") (Str commit)
                                    (Kw "extractor") (Str EXTRACTOR) (Kw "extracted-at") (Str at)])]))

(defn annotations [signature]
  "Parameter name (and 'return') -> annotated? for a 'name(args) -> ret' signature string."
  (setv f (get (. (ast.parse f"def {signature}: pass") body) 0)
        a f.args
        params (+ a.posonlyargs a.args (if a.vararg [a.vararg] []) a.kwonlyargs (if a.kwarg [a.kwarg] [])))
  (| (dfor p params p.arg (is-not p.annotation None)) {"return" (is-not f.returns None)}))

(defn skeleton-complete [signature subject touched]
  "C120 per touched parameter (or 'return') that is unannotated; KeyError for an unknown name."
  (setv typed (annotations signature))
  (lfor t touched :if (not (get typed (str t)))
        (err "C120" f"touched parameter {t} has no type" f"{subject} {t}")))

;; ---------------------------------------------------------------- f-retire-seam

(defn retire-seam [model contract-id merged-into reason]
  "The how-not node recording that seam CONTRACT-ID was merged into MERGED-INTO and why."
  (for [cid [contract-id merged-into]]
    (setv f (get model.index cid))
    (when (!= f.head "contract") (raise (KeyError f"not a contract: {cid}"))))
  (SList [(Sym "how-not") (Sym f"hn-retired-{contract-id}") (Kw "term") (Sym "retired-seam")
          (Kw "reason") (Str f"{contract-id} merged into {merged-into}: {reason}")
          (Kw "revisit-when") (Str f"{merged-into} splits again")
          (Kw "of") (Sym merged-into)]))
