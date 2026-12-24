"Contract identity: recipe v2, the SHA-256 of the canonical s-expression serialization of the hash-bearing subset (native or through the bridge), signature-only hash, short display hash. No JSON."

(import dataclasses [dataclass]
        hashlib
        re
        typing [Any]
        taskdagger.nodes [Sym Kw Str SList]
        taskdagger.writer [write-canonical]
        taskdagger.reader [read-file]
        taskdagger.fsutil [resolve-in-root]
        taskdagger.model [Form field headed? split-node]
        taskdagger.loader [load-forms])

(setv RECIPES #{2}
      FULL-HEX (re.compile r"[0-9a-f]{64}")
      V2-FIXTURE-KEYS #("expected-error" "expected-output" "input"))

(defclass HashError [ValueError]
  "A hashing input error; .code is H002 or H004 (H001 and H003 retired with recipe 1)."
  (defn __init__ [self code message]
    (.__init__ (super) f"{code}: {message}")
    (setv self.code code)))

(defclass [(dataclass :frozen True)] HashResult []
  "A contract hash: full 64 hex, short 16 hex, recipe number."
  #^ str full
  #^ str short
  #^ int recipe)

(defclass [(dataclass :frozen True)] HashSubset []
  "The neutral hash-bearing subset of a contract (recipe v2)."
  #^ Any signature
  #^ tuple invariants
  #^ tuple side-effects
  #^ tuple fixtures)

;; ---------------------------------------------------------------- shared

(defn short-hash [full]
  "First 16 chars of a 64-lowercase-hex FULL; ValueError otherwise."
  (when (not (and (isinstance full str) (FULL-HEX.fullmatch full)))
    (raise (ValueError f"not a full 64-hex hash: {full !r}")))
  (cut full 0 16))

(defn sha-result [text recipe]
  (setv full (.hexdigest (hashlib.sha256 (.encode text "utf-8"))))
  (HashResult full (short-hash full) recipe))

;; ---------------------------------------------------------------- recipe v2 subset

(defn kw-fields [node]
  "Keyword fields of NODE, split exactly as c-model split-node does."
  (get (split-node node) 1))

(defn atom-text [x]
  "Text of an invariant element: a Sym or Str gives its text, anything else its canonical text."
  (if (isinstance x #(Sym Str)) (str x) (write-canonical x)))

(defn texts [node]
  "Sorted texts of an invariants/side-effects value: absent or (none) is empty, a lone Sym/Str is one element; H002 otherwise."
  (cond (is node None) #()
        (isinstance node #(Sym Str)) #((str node))
        (not (isinstance node SList)) (raise (HashError "H002" f"invariants must be a list, symbol or string, got {(write-canonical node)}"))
        (and (= (len node) 1) (isinstance (get node 0) Sym) (= (get node 0) "none")) #()
        True (tuple (sorted (lfor x node (atom-text x))))))

(defn norm-error [node]
  "E -> Str E; (E \"code\") -> (Str Str); anything else unchanged."
  (cond (isinstance node Sym) (Str (str node))
        (and (isinstance node SList) (= (len node) 2) (isinstance (get node 0) Sym))
        (SList [(Str (str (get node 0))) (Str (str (get node 1)))])
        True node))

(defn fixture-plist [fx]
  "A fixture reduced to its present :expected-error :expected-output :input, keywords sorted."
  (setv fs (kw-fields fx) items [])
  (for [k V2-FIXTURE-KEYS :if (in k fs)]
    (.extend items [(Kw k) (if (= k "expected-error") (norm-error (get fs k)) (get fs k))]))
  (SList items))

(defn fixture-nodes [model contract]
  "Fixture nodes of CONTRACT, fixture-file entries replaced by the fixtures they hold."
  (setv out [])
  (for [fx (or (field contract "fixtures") [])]
    (cond (and (headed? fx) (= (str (get fx 0)) "fixture-file"))
          (.extend out (lfor n (read-file (resolve-in-root model.root (str (get fx 1))))
                             :if (and (headed? n) (= (str (get n 0)) "fixture")) n))
          (and (headed? fx) (= (str (get fx 0)) "fixture")) (.append out fx)))
  out)

(defn hash-input-from-form [model contract]
  "HashSubset of a contract Form; H002 when CONTRACT is not a contract Form."
  (when (not (and (isinstance contract Form) (= contract.head "contract")))
    (raise (HashError "H002" "v2 needs a contract Form")))
  (setv i (field contract "interface")
        ifs (if (headed? i) (kw-fields i) {})
        fixtures (lfor f (fixture-nodes model contract) (fixture-plist f)))
  (HashSubset (.get ifs "signature" (Sym "nil"))
              (texts (.get ifs "invariants"))
              (texts (.get ifs "side-effects"))
              (tuple (sorted fixtures :key write-canonical))))

(defn subset-node [subset [signature-only False]]
  "The (hash-subset ...) node of SUBSET; only :signature when SIGNATURE-ONLY."
  (setv sig [(Kw "signature") subset.signature])
  (SList (+ [(Sym "hash-subset")]
            (if signature-only
                sig
                (+ [(Kw "fixtures") (SList (list subset.fixtures))
                    (Kw "invariants") (SList (lfor s subset.invariants (Str s)))
                    (Kw "side-effects") (SList (lfor s subset.side-effects (Str s)))]
                   sig)))))

(defn hash-input-from-json [contract to-form]
  "HashSubset of a JSON contract via the injected TO-FORM converter; H002 for a non-dict or a conversion error."
  (when (not (isinstance contract dict))
    (raise (HashError "H002" f"json contract must be a dict, got {(. (type contract) __name__)}")))
  (setv c (if (in "id" contract) contract (| contract {"id" "anonymous"}))
        [node diags] (to-form c))
  (when (or (is node None) (any (gfor d diags (= d.severity "error"))))
    (raise (HashError "H002" "contract could not be converted to a form")))
  (setv model (get (load-forms {"<json>" [node]}) 0)
        form (next (gfor f model.forms :if (and (= f.head "contract") (is f.parent None)) f) None))
  (hash-input-from-form model form))

(defn hash-v2 [subset]
  "Recipe v2 HashResult of a HashSubset."
  (when (not (isinstance subset HashSubset))
    (raise (HashError "H002" f"v2 needs a HashSubset, got {(. (type subset) __name__)}")))
  (sha-result (write-canonical (subset-node subset)) 2))

;; ---------------------------------------------------------------- signature-only

(defn signature-hash [contract recipe]
  "Hash of the signature alone under RECIPE 2 (a HashSubset); any other recipe is H004."
  (when (not-in recipe RECIPES) (raise (HashError "H004" f"unknown recipe {recipe !r}")))
  (when (not (isinstance contract HashSubset))
    (raise (HashError "H002" "recipe 2 needs a HashSubset")))
  (sha-result (write-canonical (subset-node contract :signature-only True)) 2))
