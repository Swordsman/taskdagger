"Freeze checks on a contract's own shape: preconditions, fixture form, cross-references, field backing, filter subsets and bound ports. Never executes project code."

(import taskdagger.diag [Diagnostic]
        taskdagger.nodes [Sym Kw Str SList]
        taskdagger.model [Form field headed?]
        taskdagger.lint-contract [bundle-fields fixture-kinds])

(setv FREEZABLE-FROM #("provisional" "observed" "broken"))

;; ---------------------------------------------------------------- shared helpers

(defn diag [code severity message subject]
  (Diagnostic code severity message :subject subject))

(defn contract-form [model contract]
  "The contract Form for CONTRACT (a Form or an id); KeyError when unknown, TypeError when not a contract."
  (setv form (if (isinstance contract Form) contract (get model.index (str contract))))
  (when (!= form.head "contract")
    (raise (TypeError f"not a contract: {form.id} is a {form.head}")))
  form)

(defn head-of [node]
  (when (headed? node) (str (get node 0))))

(defn kw-fields [node]
  "Keyword fields of a headed NODE (first value wins)."
  (setv out {} i 1)
  (while (< (+ i 1) (len node))
    (if (isinstance (get node i) Kw)
        (do (when (not-in (str (get node i)) out)
              (setv (get out (str (get node i))) (get node (+ i 1))))
            (+= i 2))
        (+= i 1)))
  out)

(defn iface [form]
  "FORM's interface fields as a dict, {} without an interface."
  (setv i (field form "interface"))
  (if (headed? i) (kw-fields i) {}))

(defn invariants [form]
  (setv v (.get (iface form) "invariants"))
  (if (isinstance v SList) (lfor x v :if (isinstance x str) (str x)) []))

(defn phrases [form prefix]
  "Word lists after PREFIX for every invariant that starts with exactly 'PREFIX '."
  (setv p (+ prefix " "))
  (lfor s (invariants form) :if (.startswith s p) (.split (cut s (len p) None))))

;; ---------------------------------------------------------------- field sets

(defn bare-bundle-fields [sig]
  "Keywords of a bare (bundle ...) up to the row variable."
  (setv out [])
  (for [x (cut sig 1 None)]
    (when (and (isinstance x Sym) (= x "|")) (break))
    (when (isinstance x Kw) (.append out (str x))))
  out)

(defn side-fields [contract side]
  "IN or OUT field set of CONTRACT's signature; a bare bundle serves both sides; None otherwise."
  (setv sig (.get (iface contract) "signature"))
  (cond (= (head-of sig) "->") (bundle-fields sig side)
        (= (head-of sig) "bundle") (bare-bundle-fields sig)
        True None))

(defn field-set [contract]
  "OUT keywords of an (-> IN OUT) signature or of a bare (bundle ...); None for a string or missing signature."
  (side-fields contract "out"))

(defn string-signature? [form]
  (isinstance (.get (iface form) "signature") Str))

(defn skipped [form]
  (diag "C209" "info" "string signature: field checks skipped" f"{form.id} :signature"))

(defn contract-target [model tid]
  (setv f (.get model.index tid))
  (when (and f (= f.head "contract")) f))

;; ---------------------------------------------------------------- f-check-preconditions

(defn fixture-items [form]
  (setv fx (field form "fixtures"))
  (if (isinstance fx SList) (lfor x fx :if (= (head-of x) "fixture") x) []))

(defn check-preconditions [model contract]
  "C201-C205 for missing interface parts and fixture kinds, C206 when maturity is not freezable."
  (setv form (contract-form model contract)
        i (iface form)
        [has-out has-err] (fixture-kinds form)
        out [])
  (for [[name code] [["signature" "C201"] ["description" "C202"] ["side-effects" "C203"]]]
    (when (not-in name i)
      (.append out (diag code "error" f"interface has no :{name}" f"{form.id} :{name}"))))
  (when (not has-out)
    (.append out (diag "C204" "error" "no happy-path fixture (expected-output)" form.id)))
  (when (not has-err)
    (.append out (diag "C205" "error" "no error fixture (expected-error)" form.id)))
  (setv m (str (field form "maturity" "")))
  (when (not-in m FREEZABLE-FROM)
    (.append out (diag "C206" "error" f"cannot freeze from maturity {m}" form.id)))
  out)

;; ---------------------------------------------------------------- f-check-fixture-form

(defn plist-node? [node]
  (and (isinstance node SList) (= (% (len node) 2) 0)
       (all (gfor k (cut node None None 2) (isinstance k Kw)))))

(defn error-spec? [node]
  (or (isinstance node Sym)
      (and (isinstance node SList) (= (len node) 2)
           (isinstance (get node 0) Sym) (isinstance (get node 1) Str))))

(defn input-form-ok? [node [legacy-object? None]]
  "A fixture :input is a keyword plist, or a legacy (json TEXT) carrier that the injected LEGACY-OBJECT? accepts."
  (or (plist-node? node) (and (is-not legacy-object? None) (bool (legacy-object? node)))))

(defn check-fixture-form [model contract [legacy-object? None]]
  "C240 input neither a keyword plist nor a (json OBJECT), C241 both or neither expectation, C242 malformed expected-error; structural only."
  (setv form (contract-form model contract) out [])
  (for [x (fixture-items form)]
    (setv fs (kw-fields x)
          label (if (> (len x) 1) (str (get x 1)) "?")
          subject f"{form.id} fixture {label}")
    (when (not (input-form-ok? (.get fs "input") legacy-object?))
      (.append out (diag "C240" "error" "fixture :input is not a keyword plist" subject)))
    (when (= (in "expected-output" fs) (in "expected-error" fs))
      (.append out (diag "C241" "error" "fixture needs exactly one of :expected-output and :expected-error" subject)))
    (when (and (in "expected-error" fs) (not (error-spec? (get fs "expected-error"))))
      (.append out (diag "C242" "error" "expected-error must be a symbol or (Symbol \"CODE\")" subject))))
  out)

;; ---------------------------------------------------------------- f-check-cross-ref

(defn identical-clause [words]
  "#(target excluded) from the words after 'identical to', else None."
  (cond (= (len words) 1) #((get words 0) #())
        (and (> (len words) 2) (= (get words 1) "minus")) #((get words 0) (tuple (cut words 2 None)))
        True None))

(defn check-cross-ref [model contract]
  "C210 unknown identical-to target, C211 per unexcluded field difference, C209 when the field diff is skipped."
  (setv form (contract-form model contract) out []
        clauses (lfor w (phrases form "identical to") :setv c (identical-clause w) :if c c)
        own (field-set form))
  (when (and clauses (string-signature? form)) (.append out (skipped form)))
  (for [[tid excluded] clauses]
    (setv target (contract-target model tid))
    (if (is target None)
        (.append out (diag "C210" "error" f"identical-to target {tid} is not a known contract" f"{form.id} {tid}"))
        (do (setv theirs (field-set target))
            (when (and (is-not own None) (is-not theirs None))
              (for [f (+ theirs (lfor x own :if (not-in x theirs) x))]
                (when (and (!= (in f own) (in f theirs)) (not-in f excluded))
                  (.append out (diag "C211" "error" f"field {f} differs from {tid} and is not excluded" f"{form.id} :{f}"))))))))
  out)

;; ---------------------------------------------------------------- f-check-field-backing

(defn check-field-backing [model contract]
  "C230 per 'requires field F' whose F is not in the field set; C209 for a string signature."
  (setv form (contract-form model contract)
        wanted (lfor w (phrases form "requires field") :if (= (len w) 1) (get w 0))
        own (field-set form))
  (cond (not wanted) []
        (string-signature? form) [(skipped form)]
        True (lfor f wanted :if (not-in f (or own []))
                   (diag "C230" "error" f"required field {f} is not in the field set" f"{form.id} :{f}"))))

;; ---------------------------------------------------------------- f-check-filter

(defn accepts-set [form]
  "Union of every 'accepts F1 F2 ...' invariant, None when there is none."
  (setv ws (phrases form "accepts"))
  (when ws (sfor w ws f w f)))

(defn check-filter [model contract]
  "For each 'passes filter ID': C210 unknown, C250 no accepts set, C251 per produced field outside it."
  (setv form (contract-form model contract) out []
        targets (lfor w (phrases form "passes filter") :if (= (len w) 1) (get w 0))
        transient (sfor w (phrases form "transient") f w f)
        own (field-set form))
  (when (and targets (string-signature? form)) (.append out (skipped form)))
  (for [tid targets]
    (setv target (contract-target model tid)
          acc (when target (accepts-set target)))
    (cond (is target None)
          (.append out (diag "C210" "error" f"filter {tid} is not a known contract" f"{form.id} {tid}"))
          (is acc None)
          (.append out (diag "C250" "error" f"filter {tid} declares no accepts set" f"{form.id} {tid}"))
          (is-not own None)
          (for [f own :if (and (not-in f acc) (not-in f transient))]
            (.append out (diag "C251" "error" f"field {f} is outside the accept set of {tid}" f"{form.id} :{f}")))))
  out)

;; ---------------------------------------------------------------- f-check-ports

(defn endpoints [node]
  "(head contract-id port) for every from/to inside a refs NODE."
  (cond (and (in (head-of node) #("from" "to")) (> (len node) 1))
        (do (setv p (.get (kw-fields node) "port"))
            (if (is p None) [] [#((head-of node) (str (get node 1)) (str p))]))
        (isinstance node SList) (lfor x node e (endpoints x) e)
        True []))

(defn check-ports [model contract]
  "C255 for every bound port naming this contract that is not in its OUT (from) or IN (to) field set."
  (setv form (contract-form model contract) out [] seen (set))
  (for [c model.forms :if (= c.head "contract")]
    (for [[kind cid port] (endpoints (field c "references"))]
      (when (and (= cid form.id) (not-in #(kind port) seen))
        (.add seen #(kind port))
        (setv fields (side-fields form (if (= kind "from") "out" "in")))
        (cond (and (is fields None) (string-signature? form))
              (when (not (in "C209" (lfor d out d.code))) (.append out (skipped form)))
              (and (is-not fields None) (not-in port fields))
              (.append out (diag "C255" "error" f"{kind} port {port} is not in the bundle" f"{form.id} :{port}"))))))
  out)
