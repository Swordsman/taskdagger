"Freeze checks against what surrounds a contract: category registry, pinned libraries, conventions, review and fixture evidence. Never executes project code."

(import re
        taskdagger.diag [Diagnostic]
        taskdagger.nodes [Sym Kw Str SList]
        taskdagger.model [Form field ids of-head headed?])

(setv TOKEN (re.compile r"[A-Za-z0-9_?!*<>=+/.-]+"))

;; ---------------------------------------------------------------- shared helpers

(defn diag [code severity message subject]
  (Diagnostic code severity message :subject subject))

(defn contract-form [model contract]
  "The contract Form for CONTRACT (a Form or an id); KeyError when unknown, TypeError when not a contract."
  (setv form (if (isinstance contract Form) contract (get model.index (str contract))))
  (when (!= form.head "contract")
    (raise (TypeError f"not a contract: {form.id} is a {form.head}")))
  form)

(defn iface-field [form name]
  "Field NAME of FORM's (interface ...), else None."
  (setv i (field form "interface"))
  (when (not (headed? i)) (return None))
  (setv i (cut i 1 None) n 0)
  (while (< (+ n 1) (len i))
    (when (and (isinstance (get i n) Kw) (= (str (get i n)) name))
      (return (get i (+ n 1))))
    (+= n 1))
  None)

(defn invariants [form]
  "FORM's interface invariants as plain strs."
  (setv v (iface-field form "invariants"))
  (if (isinstance v SList) (lfor x v :if (isinstance x str) (str x)) []))

(defn phrase-names [form prefix]
  "NAME of every invariant that is exactly 'PREFIX NAME' (one word)."
  (lfor s (invariants form)
        :setv parts (.split s " ")
        :if (and (= (len parts) 2) (= (get parts 0) prefix) (get parts 1))
        (get parts 1)))

(defn sub-fields [node]
  "Keyword fields of a headed NODE as a dict of strs to nodes."
  (setv out {} i 1)
  (while (< (+ i 1) (len node))
    (if (isinstance (get node i) Kw)
        (do (setv (get out (str (get node i))) (get node (+ i 1))) (+= i 2))
        (+= i 1)))
  out)

;; ---------------------------------------------------------------- f-check-abc

(defn signature-names [node]
  "Every symbol, keyword and word token anywhere in a signature node."
  (cond (is node None) (set)
        (isinstance node SList) (.union (set) #* (lfor x node (signature-names x)))
        (isinstance node Str) (set (.findall TOKEN node))
        (isinstance node #(Sym Kw)) #{(str node)}
        True (set)))

(defn check-registry-type [registry]
  (when (not (or (is registry None)
                 (and (isinstance registry dict)
                      (all (gfor v (.values registry) (and (isinstance v #(list tuple)) (not (isinstance v str))))))))
    (raise (TypeError f"registry must be dict[str, list[str]] or None, got {(. (type registry) __name__)}"))))

(defn check-abc [model contract [registry None]]
  "C220/C221/C222 for every 'attests NAME' invariant against the category REGISTRY."
  (check-registry-type registry)
  (setv form (contract-form model contract)
        cid form.id
        names (signature-names (iface-field form "signature"))
        out [])
  (for [cat (phrase-names form "attests")]
    (cond (is registry None)
          (.append out (diag "C220" "info" f"no category registry; abstract-method check for {cat} skipped" f"{cid} {cat}"))
          (not-in cat registry)
          (.append out (diag "C222" "error" f"attested category {cat} is not in the registry" f"{cid} {cat}"))
          True
          (for [m (get registry cat) :if (not-in (str m) names)]
            (.append out (diag "C221" "error" f"abstract method {m} of {cat} is missing from the signature" f"{cid} {m}")))))
  out)

;; ---------------------------------------------------------------- f-check-libraries

(defn pinned-libraries [form]
  "Names of (library NAME :version V :verified-at T) entries that carry both pins."
  (setv libs (field form "libraries"))
  (if (isinstance libs SList)
      (sfor l libs
            :if (and (headed? l) (= (str (get l 0)) "library") (> (len l) 1)
                     (isinstance (get l 1) str)
                     (do (setv fs (sub-fields l)) (and (in "version" fs) (in "verified-at" fs))))
            (str (get l 1)))
      (set)))

(defn check-libraries [model contract]
  "C260 warning for every 'external NAME' invariant without a pinned library entry."
  (setv form (contract-form model contract)
        pins (pinned-libraries form))
  (lfor name (phrase-names form "external")
        :if (not-in name pins)
        (diag "C260" "warning"
              (+ f"external library {name} is not pinned (library \"{name}\" :version :verified-at); "
                 "the first consumer must report stuck on any divergence and never shim it")
              f"{form.id} {name}")))

;; ---------------------------------------------------------------- f-check-conventions

(defn applies-to [conv]
  "Ids in a convention's :applies-to, [] when malformed."
  (try (ids (field conv "applies-to")) (except [TypeError] [])))

(defn resolves-to-contract? [model cid]
  (setv f (.get model.index cid))
  (and f (= f.head "contract")))

(defn check-conventions [model contract]
  "C290 per applying convention with an unresolved applies-to id, C291 info per applying convention."
  (setv form (contract-form model contract) out [])
  (for [conv (of-head model "convention")]
    (setv targets (applies-to conv))
    (when (in form.id targets)
      (setv subject f"{form.id} {conv.id}")
      (setv dangling (lfor t targets :if (not (resolves-to-contract? model t)) t))
      (setv names (.join ", " dangling) rule (field conv "rule" ""))
      (when dangling
        (.append out (diag "C290" "error" f"convention {conv.id} applies to unknown contracts: {names}" subject)))
      (.append out (diag "C291" "info" f"convention {conv.id} applies: {rule}" subject))))
  out)

;; ---------------------------------------------------------------- f-check-review

(defn provider-of [form]
  "The :meta :parties :provider of FORM as str, else None."
  (setv m (field form "meta"))
  (when (not (headed? m)) (return None))
  (setv p (.get (sub-fields m) "parties"))
  (when (not (headed? p)) (return None))
  (setv v (.get (sub-fields p) "provider"))
  (if (is v None) None (str v)))

(defn check-review [model contract]
  "C280 without a :review, C281 when the reviewer is the provider itself."
  (setv form (contract-form model contract)
        r (field form "review"))
  (when (not (headed? r))
    (return [(diag "C280" "error" "no second-party review; a consuming party must review before freeze" form.id)]))
  (setv by (.get (sub-fields r) "by") provider (provider-of form))
  (if (and (is-not by None) (is-not provider None) (= (str by) provider))
      [(diag "C281" "error" f"reviewed by its own provider {provider}; a consuming party must review" form.id)]
      []))

;; ---------------------------------------------------------------- f-check-satisfiable

(defn check-satisfiable [model contract [evidence None]]
  "C271 info when fixtures were not executed, C270 per failing evidence item of this contract."
  (setv form (contract-form model contract))
  (when (is evidence None)
    (return [(diag "C271" "info" "fixtures not executed; satisfiability unproven" form.id)]))
  (when (or (isinstance evidence str) (not (isinstance evidence #(list tuple))))
    (raise (TypeError f"evidence must be a list of Evidence or None, got {(. (type evidence) __name__)}")))
  (lfor e evidence
        :if (and (= e.contract form.id) (not e.ok))
        (diag "C270" "error" f"fixture {e.label} fails" f"{form.id} fixture {e.label}")))
