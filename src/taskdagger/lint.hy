"Runs the lint rule sets over one Model and computes the integrity report."

(import collections [Counter]
        dataclasses [dataclass]
        taskdagger.diag [sort-diags]
        taskdagger.model [Model field ids]
        taskdagger [lint-refs lint-layers lint-terms lint-contract lint-coverage lint-provenance lint-rules lint-checks lint-comments lint-expansion])

(defclass LintError [ValueError]
  "A lint usage error carrying a code."
  (defn __init__ [self code message]
    (.__init__ (super) message)
    (setv self.code code)))

(defclass [(dataclass :frozen True)] LintReport []
  "Integrity counts of one lint run; dict fields hold only non-zero counts."
  #^ int unsafe-refs
  #^ int orphans
  #^ int cycles
  #^ int grammar-violations
  #^ int forward-refs
  #^ dict categories
  #^ dict tags
  #^ dict by-rule)

(setv RULE-SETS {"refs" (fn [m ctx] (lint-refs.check m))
                 "layers" (fn [m ctx] (lint-layers.check m))
                 "terms" (fn [m ctx] (lint-terms.check m (get ctx "reserved")))
                 "contract" (fn [m ctx] (lint-contract.check m))
                 "coverage" (fn [m ctx] (lint-coverage.check m))
                 "provenance" (fn [m ctx] (lint-provenance.check m))
                 "rules" (fn [m ctx] (lint-rules.check m))
                 "checks" (fn [m ctx] (lint-checks.check m (get ctx "effects")))
                 "comments" (fn [m ctx] (lint-comments.check m))
                 "expansion" (fn [m ctx] (lint-expansion.check m (get ctx "root") (get ctx "generators")))}
      ;; longest prefix wins: L52, L53, L54 and L55 sit inside the L5 range of coverage
      CODE-PREFIX {"L1" "refs" "L2" "layers" "L3" "terms" "L4" "contract" "L5" "coverage"
                   "L52" "provenance" "L53" "rules" "L54" "checks" "L55" "comments" "L6" "expansion"})

(defn rule-set-of [code]
  "The rule set owning CODE, by its longest known prefix."
  (or (.get CODE-PREFIX (cut code 0 3)) (.get CODE-PREFIX (cut code 0 2)) "other"))

(defn select-rules [rules]
  "Rule-set names to run, in RULE-SETS order; LintError L001 for an unknown name."
  (when (is rules None) (return (list RULE-SETS)))
  (setv names (lfor r rules (str r)))
  (for [n names]
    (when (not-in n RULE-SETS)
      (raise (LintError "L001" f"unknown rule set: {n}"))))
  (lfor n RULE-SETS :if (in n names) n))

(defn nonzero [counter]
  (dfor [k v] (sorted (.items counter)) :if v k v))

(defn term-counts [model name]
  "Counter of a term field's values (one symbol or a list) over declared terms."
  (setv c (Counter))
  (for [f (.values model.terms)]
    (for [x (try (ids (field f name)) (except [TypeError] []))] (+= (get c x) 1)))
  c)

(defn integrity [diagnostics model load-diagnostics]
  "LintReport over the DIAGNOSTICS of a lint run on MODEL and the loader's LOAD-DIAGNOSTICS."
  (setv n (Counter (gfor d diagnostics d.code)))
  (LintReport :unsafe-refs (get n "L101") :orphans (get n "L104") :cycles (get n "L408")
              :grammar-violations (sum (gfor d load-diagnostics (bool (and d.code (in (get d.code 0) "RVM")))))
              :forward-refs (get n "L103")
              :categories (nonzero (term-counts model "cat"))
              :tags (nonzero (term-counts model "tags"))
              :by-rule (nonzero (Counter (gfor d diagnostics (rule-set-of d.code))))))

(defn lint [model [rules None] [reserved #("chl")] [load-diagnostics #()] [root None] [generators #()] [effects None]]
  "Run the selected rule sets; return (LintReport, sorted diagnostics). expansion runs only with a ROOT; checks runs
  every check predicate, and the cites its injected EFFECTS reach."
  (when (not (isinstance model Model))
    (raise (TypeError f"lint needs a Model, got {(. (type model) __name__)}")))
  (setv names (lfor n (select-rules rules) :if (or (not-in n #("expansion" "comments")) (is-not root None)) n)
        ctx {"reserved" (tuple reserved) "root" root "generators" (tuple generators) "effects" (dict (or effects {}))}
        diags (sort-diags (lfor n names d ((get RULE-SETS n) model ctx) d)))
  #((integrity diags model (list load-diagnostics)) diags))
