"The freeze gate: runs every check, applies the operating mode, records the hash, explains failures."

(import dataclasses [dataclass replace]
        typing [Any Optional]
        taskdagger.diag [Diagnostic sort-diags]
        taskdagger.freeze-fields :as ff
        taskdagger.freeze-context :as fc
        taskdagger.expand [expanded]
        taskdagger.base [base-env run-check]
        taskdagger.lint-checks [interface-checks]
        taskdagger.freeze-assembly [check-assembly freeze-hash])

(setv MODES #("spec-only" "validated" "enforced")
      ENFORCED-TO-ERROR #("C260" "C271"))

;; code -> #(title remediation); {field} is the subject text after ':'
(setv EXPLAIN
  {"C101" #("illegal maturity transition" "use a legal move: observed->provisional|frozen(promote)|discarded, provisional->frozen, frozen->broken, broken->provisional.")
   "C102" #("no-op transition" "drop the request; the contract already has that maturity.")
   "C103" #("freeze without passing gate" "fix every freeze-gate error, then freeze again.")
   "C104" #("break without reason" "give the reason the frozen contract is broken.")
   "C110" #("promote from non-observed" "promote only observed contracts; use the freeze gate for provisional ones.")
   "C111" #("fixture evidence empty or failing" "run the fixtures and make every one pass before promoting.")
   "C112" #("ratification without rationale or reviewer" "name the reviewer and give the rationale.")
   "C120" #("touched parameter untyped" "annotate the named parameter in the skeleton signature.")
   "C201" #("no signature" "add :signature to the interface.")
   "C202" #("no description" "add :description to the interface.")
   "C203" #("no side-effects" "add :side-effects to the interface, (none) when there are none.")
   "C204" #("no happy fixture" "add a fixture with :expected-output.")
   "C205" #("no error fixture" "add a fixture with :expected-error.")
   "C206" #("not freezable from current maturity" "it is frozen already; to change it, break it (renegotiation) and freeze it again.")
   "C209" #("field checks skipped (string signature)" "write the signature as a (bundle ...) or (-> IN OUT) form to enable field checks.")
   "C210" #("cross-reference target unknown" "point the invariant at an existing contract id.")
   "C211" #("field differs from the identical-to target" "make {field} match the target or list it after minus.")
   "C220" #("abc check skipped (no registry)" "pass the category registry to check attested categories.")
   "C221" #("abstract method missing from signature" "add the named method to the signature or drop the attests invariant.")
   "C222" #("attested name not in registry" "register the category or fix the attests invariant.")
   "C230" #("required field not in field set" "add {field} to the signature's output bundle or drop the invariant.")
   "C240" #("fixture input not a plist" "write :input as a keyword plist, () for no arguments.")
   "C241" #("fixture needs exactly one expectation" "give the fixture either :expected-output or :expected-error.")
   "C242" #("malformed expected-error" "write :expected-error as a class symbol or (Class \"CODE\").")
   "C250" #("filter declares no accepts set" "add an 'accepts F1 F2 ...' invariant to the filter contract.")
   "C251" #("produced field outside the accept set" "add {field} to the filter's accepts set or stop producing it.")
   "C255" #("bound port not in the bundle" "bind an existing port or add {field} to the bundle.")
   "C260" #("external library unpinned" "add (library NAME :version V :verified-at DATE); on divergence report stuck, never shim.")
   "C270" #("fixture evidence failing" "fix the fixture or the implementation until it passes.")
   "C271" #("fixtures not executed" "run the contract's fixtures and pass the evidence.")
   "C280" #("no second-party review" "have a consuming party review it and record :review.")
   "C281" #("review by the provider itself" "have a consuming party, not the provider, review it.")
   "C290" #("convention applies to an unknown contract" "fix the convention's :applies-to ids.")
   "C291" #("convention applies" "follow the convention.")
   "C296" #("required field vanishes mid-chain" "carry {field} through every intermediate output bundle.")
   "C297" #("transient field used as an invariant" "stop requiring {field} or make the producer keep it.")
   "C285" #("check does not hold" "make the contract meet its check, or fix the check's predicate.")
   "C286" #("check predicate raises" "fix the check's predicate so it runs over the model and node.")
   "C299" #("frozen contract and convention conflict" "escalate to a human to settle the conflict.")})

(defclass [(dataclass :frozen True)] FreezeReport []
  "Outcome of the freeze gate for one contract."
  #^ str contract
  #^ bool ok
  #^ str mode
  #^ tuple diagnostics
  #^ Any hash)

;; ---------------------------------------------------------------- f-apply-mode

(defn mode-severity [d mode]
  (cond (and (= mode "enforced") (in d.code ENFORCED-TO-ERROR)) "error"
        (and (= mode "spec-only") (= d.severity "error") (!= d.code "C206")) "warning"
        True d.severity))

(defn apply-mode [diagnostics mode]
  "DIAGNOSTICS with severities adjusted for MODE; ValueError for an unknown mode."
  (when (not-in mode MODES) (raise (ValueError f"unknown mode {mode !r}")))
  (lfor d diagnostics
        :setv s (mode-severity d mode)
        (if (= s d.severity) d (replace d :severity s))))

;; ---------------------------------------------------------------- f-freeze-check

(defn own-subject? [d cid]
  (and d.subject (or (= d.subject cid) (.startswith d.subject (+ cid " ")))))

(defn one-c209 [diags]
  (setv seen False out [])
  (for [d diags]
    (when (= d.code "C209")
      (when seen (continue))
      (setv seen True))
    (.append out d))
  out)

(defn check-own-checks [model form]
  "C285 for each of FORM's :checks that does not hold, C286 for one whose predicate raises (c-base run-check X020): a
  contract's runnable predicates gate its freeze (dc-fix6-A)."
  (setv checks (interface-checks form))
  (when (not checks) (return []))
  (setv env (base-env) out [])
  (for [c checks]
    (setv r (run-check c model env))
    (cond (isinstance r Diagnostic)
          (.append out (Diagnostic "C286" "error" r.message :subject f"{form.id} {r.subject}"))
          (not (get r "held"))
          (.append out (Diagnostic "C285" "error" f"check {(get r "name")} does not hold" :subject f"{form.id} check {(get r "name")}"))))
  out)

(defn run-checks [model form evidence registry [legacy-object None]]
  "Every freeze check in gate order."
  (+ (ff.check-preconditions model form)
     (ff.check-cross-ref model form)
     (fc.check-abc model form registry)
     (ff.check-field-backing model form)
     (ff.check-fixture-form model form legacy-object)
     (ff.check-filter model form)
     (ff.check-ports model form)
     (fc.check-libraries model form)
     (fc.check-conventions model form)
     (fc.check-review model form)
     (fc.check-satisfiable model form evidence)
     (check-own-checks model form)
     (lfor d (check-assembly model) :if (own-subject? d form.id) d)))

(defn freeze-check [model contract-id [evidence None] [registry None] [mode "validated"] [legacy-object None]]
  "FreezeReport for CONTRACT-ID: all checks over the expanded model, MODE applied, the freeze hash of the expanded
  contract when no error remains. Never changes maturity."
  (when (not-in mode MODES) (raise (ValueError f"unknown mode {mode !r}")))
  (setv pair (expanded model)
        xmodel (get pair 0)
        form (ff.contract-form xmodel contract-id)
        diags (sort-diags (apply-mode (one-c209 (run-checks xmodel form evidence registry legacy-object)) mode))
        ok (not (any (gfor d diags (= d.severity "error")))))
  (FreezeReport form.id ok mode (tuple diags)
                (when ok (freeze-hash model form.id pair))))

;; ---------------------------------------------------------------- f-explain

(defn explain-line [d]
  (setv [title fix] (get EXPLAIN d.code)
        subject (or d.subject "")
        fld (if (in ":" subject) (get (.split subject ":" 1) 1) ""))
  (+ f"{subject}: {d.code} {title}. Fix: " (.replace fix "{field}" fld)))

(defn explain [diagnostics]
  "One 'SUBJECT: CODE TITLE. Fix: REMEDIATION' line per non-info diagnostic, sort-diags order; KeyError for an unknown code."
  (.join "\n" (lfor d (sort-diags diagnostics) :if (!= d.severity "info") (explain-line d))))
