"Legacy dag.json spellings rewritten to canonical ones, schema counts, and the canonical contract shape check."

(import copy [deepcopy]
        dataclasses [dataclass]
        taskdagger.diag [Diagnostic])

(setv MISSING (object))

;; ---------------------------------------------------------------- alias table
;; A row: canonical path, alias paths (in priority order), the value shape
;; ("list", "object", "any"), and a converter applied to alias values.

(defn first-of [v] (if (isinstance v list) (if v (get v 0) None) v))
(defn as-list [v] (if (or (is v None) (is v MISSING) (isinstance v list)) v [v]))
(defn same [v] v)

(setv ROWS
  {"task" [#("contract_ids" #("metadata.contracts.provides" "metadata.contracts.requires") "list" same "union")
           #("chunk_id" #("metadata.chunk_id") "any" same "pick")]
   "chunk" [#("members" #("member_task_ids" "task_ids") "list" same "pick")
            #("boundary_contracts" #("boundary_contract_ids") "list" same "pick")]
   "contract" [#("contract_maturity" #("maturity") "any" same "pick")
               #("parties.provider" #("from") "any" first-of "pick")
               #("parties.consumers" #("to") "list" as-list "pick")
               #("definition.signature" #("type_signature") "any" same "pick")
               #("definition.invariants" #("invariants") "list" same "pick")
               #("definition.side_effects" #("side_effects") "list" same "pick")]})

(setv ENTITIES #(#("tasks" "task") #("chunks" "chunk") #("contracts" "contract")))
(setv KEPT-ALIASES #{"metadata.contracts.provides" "metadata.contracts.requires"})
(setv MATURITIES #("observed" "provisional" "frozen" "broken"))
(setv TO-BROKEN #("renegotiating" "violated"))

;; ---------------------------------------------------------------- path helpers

(defn empty? [v] (or (is v None) (is v MISSING) (in v #("" )) (and (isinstance v #(list dict)) (= (len v) 0))))

(defn get-path [d path]
  "Value at dotted PATH in D, or MISSING."
  (setv cur d)
  (for [k (.split path ".")]
    (if (and (isinstance cur dict) (in k cur))
        (setv cur (get cur k))
        (return MISSING)))
  cur)

(defn parent-ok? [d path]
  "True when every parent of PATH is absent or a dict."
  (setv cur d)
  (for [k (cut (.split path ".") -1)]
    (when (not (in k cur)) (return True))
    (setv cur (get cur k))
    (when (not (isinstance cur dict)) (return False)))
  True)

(defn set-path [d path v]
  (setv ks (.split path ".") cur d)
  (for [k (cut ks -1)]
    (when (not (in k cur)) (setv (get cur k) {}))
    (setv cur (get cur k)))
  (setv (get cur (get ks -1)) v))

(defn del-path [d path]
  (setv ks (.split path ".") cur d)
  (for [k (cut ks -1)]
    (when (or (not (isinstance cur dict)) (not (in k cur))) (return None))
    (setv cur (get cur k)))
  (when (isinstance cur dict) (.pop cur (get ks -1) None)))

(defn shape-ok? [v shape]
  (or (is v MISSING) (is v None)
      (= shape "any")
      (and (= shape "list") (isinstance v list))
      (and (= shape "object") (isinstance v dict))))

;; ---------------------------------------------------------------- one row

(defn diag [code sev subject msg] (Diagnostic :code code :severity sev :message msg :subject subject))

(defn union [lists]
  (setv out [])
  (for [l lists  x l] (when (not (in x out)) (.append out x)))
  out)

(defn shape-errors [ent canon aliases shape conv subject-of]
  "U005 for any spelling that has the wrong JSON type (scalar 'to' is allowed via its converter)."
  (lfor p (+ #(canon) aliases)
        :setv v (get-path ent p)
        :if (not (shape-ok? (if (= p canon) v (conv v)) shape))
        (diag "U005" "error" (subject-of canon) f"{p} must be a {shape}, got {(. (type v) __name__)}")))

(defn apply-row [ent kind row allow-conflict subject-of]
  "Map one alias row on ENT in place; return its diagnostics."
  (setv [canon aliases shape conv mode] row)
  (when (not (all (gfor p (+ #(canon) aliases) (parent-ok? ent p))))
    (return [(diag "U005" "error" (subject-of canon) f"a parent of {canon} is not an object")]))
  (setv errs (shape-errors ent canon aliases shape conv subject-of))
  (when errs (return errs))
  (setv cv (get-path ent canon)
        avs (lfor p aliases :setv v (conv (get-path ent p)) :if (not (empty? v)) v)
        out [])
  (if (= mode "union")
      (do (setv chosen (union (+ (if (empty? cv) [] [cv]) avs)))
          (when (and chosen (!= chosen (if (empty? cv) [] cv)))
            (.append out (diag "U002" "info" (subject-of canon) f"{canon} supplied by an alias"))))
      (do (setv sources (+ (if (empty? cv) [] [cv]) avs))
          (setv chosen (if sources (get sources 0) MISSING))
          (when (any (gfor s sources (!= s chosen)))
            (.append out (diag "U001" (if allow-conflict "warning" "error") (subject-of canon)
                               f"conflicting spellings of {canon}; the canonical spelling wins")))
          (when (and (empty? cv) avs)
            (.append out (diag "U002" "info" (subject-of canon) f"{canon} supplied by an alias")))))
  (for [p aliases] (when (not (in p KEPT-ALIASES)) (del-path ent p)))
  (when (and (not (empty? chosen)) (is-not chosen MISSING)) (set-path ent canon chosen))
  out)

(defn apply-maturity [ent subject-of diags]
  "Map renegotiating/violated to broken (U003 replaces U002); unknown values are U004."
  (setv v (get-path ent "contract_maturity") s (subject-of "contract_maturity"))
  (cond (in v TO-BROKEN)
        (do (set-path ent "contract_maturity" "broken")
            (+ (lfor d diags :if (not (and (= d.code "U002") (= d.subject s))) d)
               [(diag "U003" "warning" s f"maturity {v} mapped to broken")]))
        (or (empty? v) (in v MATURITIES)) diags
        True (+ diags [(diag "U004" "error" s f"unknown maturity {v !r}")])))

(defn normalise-entity [ent kind allow-conflict]
  "A canonical copy of ENT and its diagnostics, in table order."
  (setv ent (deepcopy ent)
        eid (if (isinstance ent dict) (.get ent "id" "?") "?")
        subject-of (fn [f] f"{kind} {eid} {f}")
        diags [])
  (when (not (isinstance ent dict))
    (return #(ent [(diag "U005" "error" f"{kind} ? entity" "entity must be an object")])))
  (for [row (get ROWS kind)]
    (setv ds (apply-row ent kind row allow-conflict subject-of))
    (when (and (= kind "contract") (= (get row 0) "contract_maturity"))
      (setv ds (apply-maturity ent subject-of ds)))
    (.extend diags ds))
  #(ent diags))

;; ---------------------------------------------------------------- public

(defn check-dag [dag]
  (when (not (isinstance dag dict))
    (raise (TypeError f"dag must be a dict, got {(. (type dag) __name__)}"))))

(defn normalise [dag [allow-conflict False]]
  "Canonical copy of DAG and the diagnostics of the rewrite; DAG is never mutated."
  (check-dag dag)
  (setv out (deepcopy dag) diags [])
  (for [[key kind] ENTITIES]
    (setv ents (.get dag key MISSING))
    (cond (is ents MISSING) None
          (not (isinstance ents list))
          (.append diags (diag "U005" "error" f"dag {key}" f"{key} must be a list"))
          True
          (do (setv new [])
              (for [e ents]
                (setv [ne ds] (normalise-entity e kind allow-conflict))
                (.append new ne)
                (.extend diags ds))
              (setv (get out key) new))))
  #(out diags))

(defclass [(dataclass :frozen True)] SchemaReport []
  "HX-013 counts; pairs are (before, after)."
  #^ int tasks
  #^ tuple with-contract-ids
  #^ tuple contract-ready
  #^ dict mapped
  #^ int conflicts
  #^ list diagnostics)

(defn task-list [dag]
  (setv ts (.get dag "tasks" []))
  (if (isinstance ts list) (lfor t ts :if (isinstance t dict) t) []))

(defn has-ids? [t]
  (setv v (.get t "contract_ids")) (and (isinstance v list) (> (len v) 0)))

(defn frozen-ids [dag]
  (setv cs (.get dag "contracts" []))
  (sfor c (if (isinstance cs list) cs []) :if (and (isinstance c dict) (= (.get c "contract_maturity") "frozen"))
        (.get c "id")))

(defn ready-count [dag]
  "Tasks with non-empty contract_ids whose every required contract is frozen."
  (setv fz (frozen-ids dag))
  (len (lfor t (task-list dag)
             :setv req (get-path t "metadata.contracts.requires")
             :if (and (has-ids? t) (all (gfor r (if (isinstance req list) req []) (in r fz))))
             t)))

(defn mapped-counts [diags]
  (setv seen (sfor d diags :if (in d.code #("U002" "U003")) d.subject) out {})
  (for [s seen]
    (setv [kind _ field] (.split s " " 2) k f"{kind}/{field}")
    (setv (get out k) (+ (.get out k 0) 1)))
  out)

(defn schema-check [dag [allow-conflict False]]
  "Before/after counts of normalise on DAG."
  (setv [after diags] (normalise dag allow-conflict))
  (SchemaReport :tasks (len (task-list dag))
                :with-contract-ids #((len (lfor t (task-list dag) :if (has-ids? t) t))
                                     (len (lfor t (task-list after) :if (has-ids? t) t)))
                :contract-ready #((ready-count dag) (ready-count after))
                :mapped (mapped-counts diags)
                :conflicts (len (lfor d diags :if (= d.code "U001") d))
                :diagnostics diags))

;; ---------------------------------------------------------------- contract shape

(setv ENUMS {"type" #("interface" "schema" "behavioral")
             "contract_maturity" MATURITIES
             "scope" #("internal" "boundary")
             "verification_strategy" #("type_check" "schema_validation" "test_assertion" "human_review")})

(defn absent? [c path] (setv v (get-path c path)) (or (is v MISSING) (is v None)))

(defn required-paths [c]
  (+ ["id" "name" "type" "parties" "parties.provider" "parties.consumers"
      "definition" "definition.description"]
     (if (= (.get c "type") "behavioral") [] ["definition.signature"])
     ["definition.side_effects" "contract_maturity"]))

(defn missing-diags [c subj]
  (lfor p (required-paths c)
        :if (and (absent? c p) (or (not (in "." p)) (not (absent? c (get (.split p ".") 0)))))
        (diag "U010" "error" (subj p) f"required field {p} missing")))

(defn enum-diags [c subj]
  (lfor [k vals] (.items ENUMS)
        :setv v (get-path c k)
        :if (and (not (is v MISSING)) (is-not v None) (not (in v vals)))
        (diag "U014" "error" (subj k) f"{k} {v !r} not in {vals}")))

(defn fixture-diags [c subj]
  (setv fx (.get c "fixtures") out [])
  (when (not (isinstance fx list)) (return out))
  (for [[i f] (enumerate fx)]
    (setv s (subj f"fixtures[{i}]"))
    (if (not (and (isinstance f dict) (in "label" f) (in "input" f)))
        (.append out (diag "U012" "error" s "fixture needs label and input"))
        (when (!= (+ (in "expected_output" f) (in "expected_error" f)) 1)
          (.append out (diag "U013" "error" s "fixture needs exactly one of expected_output and expected_error")))))
  out)

(defn check-contract-json [contract]
  "Diagnostics for a normalised contract against the canonical shape, sorted by code then subject."
  (when (not (isinstance contract dict))
    (raise (TypeError f"contract must be a dict, got {(. (type contract) __name__)}")))
  (setv cid (.get contract "id" "?") subj (fn [f] f"contract {cid} {f}")
        se (get-path contract "definition.side_effects")
        diags (+ (missing-diags contract subj) (enum-diags contract subj) (fixture-diags contract subj)))
  (when (and (not (is se MISSING)) (is-not se None) (empty? se))
    (.append diags (diag "U011" "error" (subj "definition.side_effects") "side_effects is empty; write [\"none\"]")))
  (sorted diags :key (fn [d] #(d.code d.subject))))
