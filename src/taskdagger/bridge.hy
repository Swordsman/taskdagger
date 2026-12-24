"Lossless bijection between a legacy dag.json dict and taskdagger forms; it maps, it never normalises."

(import json
        taskdagger.nodes [Sym Kw Str Int SList]
        taskdagger.diag [Diagnostic]
        taskdagger.writer [write-canonical]
        taskdagger.model [plist]
        taskdagger.reader [SYMBOL-CHARS NUMERIC-RE read-text ReadError]
        taskdagger.aliases [normalise]
        taskdagger.plan [derive-plan])

(defclass BridgeError [ValueError]
  "Unusable input: B010 top level, B011 corrupt :legacy blob, B012 no project contract."
  (defn __init__ [self code message]
    (.__init__ (super) f"{code}: {message}")
    (setv self.code code)))

(setv LEGACY-ERRORS #(BridgeError json.JSONDecodeError))
;; Every exception that means unusable legacy input (read-json, load-json-forms): callers catch LEGACY-ERRORS to report
;; a user error without naming JSON themselves, since the bridge is the one place that knows JSON (dc-reneg-build6).

;; ---------------------------------------------------------------- small helpers

(defn canonical-json [v] (json.dumps v :sort-keys True :separators #("," ":") :ensure-ascii False))

(defn sym-text? [s]
  (and (isinstance s str) s (not (.startswith s ":")) (not (.match NUMERIC-RE s))
       (all (gfor c s (in c SYMBOL-CHARS)))))

(defn id-node [s] (if (sym-text? s) (Sym s) (Str s)))

(defn str? [v] (isinstance v str))
(defn int? [v] (and (isinstance v int) (not (isinstance v bool))))
(defn str-list? [v] (and (isinstance v list) (all (gfor x v (str? x)))))

(defn diag [code sev subject msg] (Diagnostic :code code :severity sev :message msg :subject subject))

(defn kw-list [pairs] (lfor [k v] pairs x #((Kw k) v) x))

(defn subform [head pairs] (SList (+ [(Sym head)] (kw-list pairs))))

;; ---------------------------------------------------------------- value kinds
;; A kind maps one JSON value to one node (None when it cannot) and back.

(setv MATURITIES #("observed" "provisional" "frozen" "broken"))

(defn enum-of [values] {"enum" (dfor v values v (.replace v "_" "-"))})

(setv SEXPR-KEY "$sexpr")

(defn native-sexpr [v]
  "The one node of {\"$sexpr\": TEXT}, or None when V is not that shape or TEXT is not one form."
  (when (and (isinstance v dict) (= (list (.keys v)) [SEXPR-KEY]) (str? (get v SEXPR-KEY)))
    (try (setv nodes (read-text (get v SEXPR-KEY) "<sexpr>"))
         (except [ReadError] (return None)))
    (when (= (len nodes) 1) (get nodes 0))))

(defn sexpr-node [v]
  (cond (str? v) (Str v)
        (is-not (native-sexpr v) None) (native-sexpr v)
        True (SList [(Sym "json") (Str (canonical-json v))])))

(defn legacy-object? [node]
  "True for the bridge's (json TEXT) carrier whose TEXT parses as a JSON object; the predicate freeze checks get injected."
  (when (not (isinstance node #(Sym Kw Str Int SList)))
    (raise (TypeError f"node must be a Node, got {(. (type node) __name__)}")))
  (and (isinstance node SList) (= (len node) 2) (= (get node 0) (Sym "json")) (isinstance (get node 1) Str)
       (try (isinstance (json.loads (str (get node 1))) dict)
            (except [json.JSONDecodeError] False))))

(defn sexpr-value [n]
  "JSON value of a sexpr slot: Str as a string, (json T) as T's value, any other node as {\"$sexpr\": text}."
  (cond (isinstance n Str) (str n)
        (and (isinstance n SList) (= (len n) 2) (= (get n 0) (Sym "json")) (isinstance (get n 1) Str))
        (json.loads (get n 1))
        True {SEXPR-KEY (write-canonical n)}))

(defn to-node [kind v]
  "Node of V under KIND (a name or a dict spec), or None when V does not fit."
  (cond (isinstance kind dict)
        (cond (in "enum" kind) (when (and (str? v) (in v (get kind "enum"))) (Sym (get (get kind "enum") v)))
              (in "fixtures" kind) (fixtures-node v))
        (= kind "str") (when (str? v) (Str v))
        (= kind "int") (when (int? v) (Int v))
        (= kind "bool") (when (isinstance v bool) (Sym (if v "true" "false")))
        (= kind "id") (when (str? v) (id-node v))
        (= kind "ids") (when (str-list? v) (SList (lfor x v (id-node x))))
        (= kind "strs") (when (str-list? v) (SList (lfor x v (Str x))))
        (= kind "syms") (when (and (str-list? v) (all (map sym-text? v))) (SList (lfor x v (Sym x))))
        (= kind "sexpr") (sexpr-node v)
        (= kind "maturity") (when (in v MATURITIES) (Sym v))
        True (raise (ValueError f"unknown kind {kind !r}"))))

(defn from-node [kind n]
  "JSON value of node N under KIND."
  (cond (isinstance kind dict)
        (cond (in "enum" kind) (next (gfor [j s] (.items (get kind "enum")) :if (= s (str n)) j) (str n))
              (in "fixtures" kind) (fixtures-value n))
        (in kind #("str" "id" "maturity")) (str n)
        (= kind "int") (int n)
        (= kind "bool") (= (str n) "true")
        (in kind #("ids" "strs" "syms")) (lfor x n (str x))
        (= kind "sexpr") (sexpr-value n)))

(defn synth-node [kind]
  (cond (in kind #("str" "id")) (Str "")
        (= kind "int") (Int 0)
        (= kind "maturity") (Sym "provisional")
        True (SList [])))

;; ---------------------------------------------------------------- tables
;; Row: (json-key target form-key kind presence). presence "req" = synthesised and listed in $absent
;; when absent; "list" = listed in $absent only; None = omitted. A kind (obj HEAD ROWS) maps a sub-object
;; to one subform whose own rows all target "self".

(defn obj [head rows] {"obj" head "rows" rows})

(setv PARTIES-ROWS [#("provider" "self" "provider" "id" "req")
                    #("consumers" "self" "consumers" "ids" "req")]
      DEFINITION-ROWS [#("description" "self" "description" "str" None)
                       #("signature" "self" "signature" "sexpr" None)
                       #("invariants" "self" "invariants" "strs" None)
                       #("side_effects" "self" "side-effects" "syms" None)]
      STUB-ROWS [#("path" "self" "path" "str" "req") #("language" "self" "language" "str" "req")]
      PROVENANCE-ROWS [#("source_file" "self" "source-file" "str" "req")
                       #("commit" "self" "commit" "str" "req")
                       #("extractor" "self" "extractor" "str" "req")
                       #("extracted_at" "self" "extracted-at" "str" "req")
                       #("ratified_by" "self" "ratified-by" "str" None)
                       #("ratified_at" "self" "ratified-at" "str" None)
                       #("ratification" "self" "ratification" "str" None)]
      FIXTURE-ROWS [#("input" "self" "input" "sexpr" None)
                    #("expected_output" "self" "expected-output" "sexpr" None)
                    #("expected_error" "self" "expected-error" "sexpr" None)
                    #("notes" "self" "notes" "str" None)
                    #("auto_generated" "self" "auto-generated" "bool" None)]
      CONTRACT-ROWS [#("type" "top" "type" (enum-of #("interface" "schema" "behavioral")) None)
                     #("contract_maturity" "top" "maturity" "maturity" "req")
                     #("name" "meta" "name" "str" None)
                     #("parties" "meta" "parties" (obj "parties" PARTIES-ROWS) None)
                     #("scope" "meta" "scope" (enum-of #("internal" "boundary" "derived")) None)
                     #("blocking" "meta" "blocking" "bool" None)
                     #("contract_hash" "meta" "hash" "str" None)
                     #("definition" "top" "interface" (obj "interface" DEFINITION-ROWS) None)
                     #("fixtures" "top" "fixtures" {"fixtures" True} None)
                     #("verification_strategy" "top" "verification"
                       (enum-of #("type_check" "schema_validation" "test_assertion" "human_review")) None)
                     #("stub" "top" "stub" (obj "stub" STUB-ROWS) None)
                     #("provenance" "top" "provenance" (obj "provenance" PROVENANCE-ROWS) None)]
      TASK-KINDS #("build" "integration" "scaffold" "verification" "docs")
      TASK-ROWS [#("description" "interface" "description" "str" None)
                 #("fixtures" "top" "fixtures" {"fixtures" True} None)
                 #("name" "meta" "name" "str" None)
                 #("test_path" "task" "test-path" "str" "req")
                 #("output_artifacts" "task" "artifacts" "strs" "req")
                 #("dependencies" "deps" "dependencies" "ids" "list")]
      CHUNK-ROWS [#("name" "meta" "name" "str" None)
                  #("members" "top" "hierarchy" "ids" "list")])

(setv FIELD-ORDER #("level" "maturity" "type" "interface" "hierarchy" "references" "fixtures"
                    "verification" "provenance" "stub" "task" "meta"))

;; ---------------------------------------------------------------- JSON -> buckets

(defn map-object [o rows subject prefix]
  "Map dict O by ROWS. Returns [buckets remainder absent diags]; buckets: target -> [[form-key node] ...]."
  (setv buckets {} remainder {} absent [] diags [] known (sfor r rows (get r 0)))
  (defn put [target k node] (.append (.setdefault buckets target []) #(k node)))
  (for [[jk target fk kind presence] rows]
    (cond (not (in jk o))
          (do (when presence (.append absent (+ prefix jk)))
              (when (= presence "req") (put target fk (synth-node kind))))
          True
          (do (setv v (get o jk))
              (if (and (isinstance kind dict) (in "obj" kind))
                  (if (isinstance v dict)
                      (do (setv [b r a d] (map-object v (get kind "rows") subject (+ prefix jk ".")))
                          (put target fk (subform (get kind "obj") (.get b "self" [])))
                          (when r (setv (get remainder jk) r))
                          (.extend absent a) (.extend diags d))
                      (do (setv (get remainder jk) v)
                          (.append diags (diag "B001" "warning" (+ subject (+ prefix jk)) f"{jk} must be an object"))))
                  (do (setv node (to-node kind v))
                      (if (is node None)
                          (do (setv (get remainder jk) v)
                              (.append diags (if (= kind "maturity")
                                                 (diag "B002" "warning" (+ subject (+ prefix jk)) f"maturity {v !r} not in the enum")
                                                 (diag "B001" "warning" (+ subject (+ prefix jk)) f"{jk} value not mappable")))
                              (when (= presence "req") (put target fk (synth-node kind))))
                          (put target fk node)))))))
  (for [[k v] (.items o) :if (and (not (in k known)) (!= k "id"))]
    (setv (get remainder k) v))
  #(buckets remainder absent diags))

;; fixtures: the list maps only when every item has only known keys and fits
(defn fixture-node [f]
  (when (and (isinstance f dict) (str? (.get f "label")) (in "input" f)
             (<= (set f) (| #{"label"} (sfor r FIXTURE-ROWS (get r 0)))))
    (setv [b r a d] (map-object (dfor [k v] (.items f) :if (!= k "label") k v) FIXTURE-ROWS "" ""))
    (when (and (not r) (not d))
      (SList (+ [(Sym "fixture") (Str (get f "label"))] (kw-list (.get b "self" [])))))))

(defn fixtures-node [v]
  (when (isinstance v list)
    (setv nodes (lfor f v (fixture-node f)))
    (when (all (gfor n nodes (is-not n None))) (SList nodes))))

(defn fixtures-value [n]
  (lfor f n
        (| {"label" (str (get f 1))} (unmap {"self" (plist (SList (cut f 2 None)))} FIXTURE-ROWS))))

;; ---------------------------------------------------------------- buckets -> form

(defn legacy-text [remainder absent]
  (setv r (dict remainder))
  (when absent (setv (get r "$absent") (sorted absent)))
  (when r (canonical-json r)))

(defn meta-node [pairs legacy]
  (setv ps (+ (list pairs) (if legacy [#("legacy" (Str legacy))] [])))
  (when ps (subform "meta" ps)))

(defn contract-node [cid fields]
  "(contract CID ...) with FIELDS (form-key -> node) in FIELD-ORDER, then any other field (a carried native one) by name."
  (setv order (+ (list FIELD-ORDER) (sorted (gfor k fields :if (not-in k FIELD-ORDER) k))))
  (SList (+ [(Sym "contract") (id-node cid)]
            (kw-list (lfor k order :if (is-not (.get fields k) None) #(k (get fields k)))))))

;; ---------------------------------------------------------------- native carrier (dc-fix6-D, r6d-11)
;; tree-to-json of a native suite keeps every field the tables do not map under the JSON key "taskdagger" of its
;; entity (task, chunk, contract) or of the DAG (project and suite), each value as {"$sexpr": TEXT} or a string;
;; json-to-tree puts them back, so a native suite survives tdg -> dag.json -> tdg with its contracts' identity.

(setv CARRIER "taskdagger"
      KIND-DEFAULTS {"task" {"level" "function"} "chunk" {"level" "module" "maturity" "provisional"}
                     "contract" {"level" "function"}}
      CONSUMED {"task" {"top" #("fixtures" "maturity" "meta" "interface" "task" "level")
                        "interface" #("description") "task" #("kind" "test-path" "artifacts")}
                "chunk" {"top" #("level" "maturity" "meta" "hierarchy") "interface" #() "task" #()}
                "contract" {"top" #("type" "maturity" "level" "meta" "interface" "fixtures" "verification" "stub" "provenance")
                            "interface" #("description" "signature" "invariants" "side-effects") "task" #()}})

(defn carried-value [node] (sexpr-value node))

(defn sub-extra [form key consumed]
  "{KEY.K: value} of the fields of FORM's KEY subform that CONSUMED does not map."
  (setv sub (.get form.fields key))
  (if (isinstance sub SList)
      (dfor [k v] (.items (sub-plist sub)) :if (not-in k consumed) (+ key "." k) (carried-value v))
      {}))

(defn entity-carrier [form kind]
  "The carrier dict of FORM as a KIND entity: unmapped top fields, unmapped interface and task subfields, and level or
  maturity where they differ from what json-to-tree gives that KIND."
  (setv spec (get CONSUMED kind) out {})
  (for [[k v] (.items form.fields) :if (not-in k (get spec "top"))]
    (setv (get out k) (carried-value v)))
  (for [[k d] (.items (get KIND-DEFAULTS kind)) :if (and (in k form.fields) (!= (str (get form.fields k)) d))]
    (setv (get out k) (carried-value (get form.fields k))))
  (for [key #("interface" "task") :if (in key (get spec "top"))]
    (.update out (sub-extra form key (get spec key))))
  out)

(defn with-carrier [m carrier]
  (when carrier (setv (get m CARRIER) carrier))
  m)

(defn carried-fields [v]
  "#(top interface task) node pairs of a carrier dict V; None when V is not a carrier (a dict of strings or $sexpr values)."
  (when (not (and (isinstance v dict) (all (gfor x (.values v) (or (str? x) (is-not (native-sexpr x) None))))))
    (return None))
  (setv top [] iface [] task [])
  (for [[k x] (sorted (.items v))]
    (setv node (sexpr-node x) [head _ sub] (.partition k "."))
    (cond (and sub (= head "interface")) (.append iface #(sub node))
          (and sub (= head "task")) (.append task #(sub node))
          True (.append top #(k node))))
  #(top iface task))

(defn pop-carrier [e]
  "#(E-without-carrier carried) where carried is carried-fields of E's carrier, or #(E None) when it has none that reads."
  (setv got (if (isinstance e dict) (carried-fields (.get e CARRIER)) None))
  (if (is got None) #(e None) #((dfor [k v] (.items e) :if (!= k CARRIER) k v) got)))

(defn merge-sub [fields key pairs]
  "FIELDS with PAIRS added to its KEY subform (made when absent), later pairs replacing earlier keys."
  (when pairs
    (setv old (if (isinstance (.get fields key) SList) (sub-plist (get fields key)) {}))
    (.update old (dict pairs))
    (setv (get fields key) (subform key (list (.items old)))))
  fields)

(defn assemble [cid level buckets legacy extra [carried None]]
  "Contract node from mapped BUCKETS plus EXTRA top fields, then the CARRIED native fields (pop-carrier), which win."
  (setv fields (dict (.get buckets "top" [])))
  (.update fields extra)
  (setv (get fields "level") (Sym level))
  (when carried
    (setv [top iface task] carried)
    (.update fields (dict top))
    (setv buckets (| buckets {"interface" (+ (list (.get buckets "interface" [])) iface)
                              "task" (+ (list (.get buckets "task" [])) task)}))
    (when (not (get buckets "interface")) (del (get buckets "interface")))
    (when (not (get buckets "task")) (del (get buckets "task"))))
  (when (in "interface" buckets) (setv (get fields "interface") (subform "interface" (get buckets "interface"))))
  (when (in "task" buckets)
    (setv (get fields "task") (subform "task" (+ [#("kind" (.pop fields "kind" (Sym "build")))] (get buckets "task")))))
  (when (in "hierarchy" fields) (setv (get fields "hierarchy") (SList (+ [(Sym "contains")] (list (get fields "hierarchy"))))))
  (setv (get fields "meta") (meta-node (.get buckets "meta" []) legacy))
  (contract-node cid fields))

(defn entity-form [kind e rows level extra]
  "[node diags deps] for one entity E of KIND, its native carrier (pop-carrier) restored."
  (setv eid (get e "id")
        [e carried] (pop-carrier e)
        [b r a d] (map-object e rows f"{kind} {eid} " ""))
  #((assemble eid level b (legacy-text r a) extra carried) d b))

(defn task-metadata [t]
  "[T without the metadata keys the bridge maps, extra top fields]: metadata.kind (not build) and
   metadata.maturity (not provisional) become :task :kind and :maturity."
  (setv md (.get t "metadata") extra {"maturity" (Sym "provisional")})
  (when (not (isinstance md dict)) (return #(t extra)))
  (setv md (dict md) k (.get md "kind") m (.get md "maturity"))
  (when (and (str? k) (!= k "build") (in k TASK-KINDS))
    (setv (get extra "kind") (Sym (.pop md "kind"))))
  (when (and (str? m) (!= m "provisional") (in m MATURITIES))
    (setv (get extra "maturity") (Sym (.pop md "maturity"))))
  (setv t (dict t) popped (< (len md) (len (get t "metadata"))))
  (if (and popped (not md)) (del (get t "metadata")) (setv (get t "metadata") md))
  #(t extra))

(defn contract-to-form [contract]
  "One legacy contract object to its (contract ...) form, with its diagnostics."
  (when (not (isinstance contract dict))
    (raise (TypeError f"contract must be a dict, got {(. (type contract) __name__)}")))
  (setv [node d _] (entity-form "contract" contract CONTRACT-ROWS "function" {}))
  #(node d))

;; ---------------------------------------------------------------- json-to-tree

(defn check-top [dag]
  (when (not (isinstance dag dict)) (raise (BridgeError "B010" "top level is not an object")))
  (when (not (isinstance (.get dag "tasks") list)) (raise (BridgeError "B010" "tasks missing or not a list"))))

(defn valid-entities [dag key diags remainder absent]
  "Entries of DAG[KEY] that are objects with a string id; B004 for the rest."
  (setv v (.get dag key))
  (cond (not (in key dag)) (do (when (!= key "tasks") (.append absent key)) [])
        (not (isinstance v list))
        (do (setv (get remainder key) v)
            (.append diags (diag "B001" "warning" f"dag {key}" f"{key} must be a list"))
            [])
        True
        (lfor [i e] (enumerate v)
              :if (or (and (isinstance e dict) (str? (.get e "id")))
                      (do (.append diags (diag "B004" "error" f"{key}[{i}]" "object without a string id")) False))
              e)))

(defn epic-parts [dag diags remainder absent]
  "[suite-id title-node] from epic; unmapped epic data goes to REMAINDER['epic']."
  (setv epic (.get dag "epic") sid "legacy" title (Str ""))
  (cond (not (in "epic" dag)) (.append absent "epic")
        (not (isinstance epic dict))
        (do (setv (get remainder "epic") epic)
            (.append diags (diag "B001" "warning" "dag epic" "epic must be an object")))
        True
        (do (setv rest (dfor [k v] (.items epic) :if (not (in k #("id" "title"))) k v))
            (for [[k slot] [#("id" "sid") #("title" "title")]]
              (setv v (.get epic k))
              (cond (not (in k epic)) (.append absent f"epic.{k}")
                    (not (str? v))
                    (do (setv (get rest k) v)
                        (.append diags (diag "B001" "warning" f"dag epic.{k}" f"epic.{k} must be a string")))
                    (= slot "sid") (setv sid v)
                    True (setv title (Str v))))
            (when (or rest (not (or (in "id" epic) (in "title" epic))))
              (setv (get remainder "epic") rest))))
  #(sid title))

(defn duplicate-ids [ids]
  (setv seen #{} out [])
  (for [i ids]
    (when (and (in i seen) (not (in i out))) (.append out i))
    (.add seen i))
  (lfor i out (diag "B003" "error" i f"id {i} is used twice")))

(defn project-node [pid chunks tasks task-deps legacy [carried None]]
  "The project contract; CARRIED native fields (top pairs) win, and a carried :ordering replaces the binds made from dependencies."
  (setv top (if carried (get carried 0) []) ordered (any (gfor [k _] top (= k "ordering"))))
  (when ordered (setv task-deps []))
  (setv node (project-base pid chunks tasks task-deps legacy))
  (if top
      (contract-node pid (| (dict (lfor i (range 2 (len node) 2) #((str (get node i)) (get node (+ i 1))))) (dict top)))
      node))

(defn project-base [pid chunks tasks task-deps legacy]
  (setv in-chunk (sfor c chunks m (if (str-list? (.get c "members")) (get c "members") []) m)
        members (+ (lfor c chunks (get c "id")) (lfor t tasks :if (not (in (get t "id") in-chunk)) (get t "id")))
        binds (lfor [tid deps] task-deps d deps
                    (SList [(Sym "bind")
                            (SList [(Sym "from") (id-node d) (Kw "port") (Sym "done")])
                            (SList [(Sym "to") (id-node tid) (Kw "port") (Sym "done")])])))
  (contract-node pid {"level" (Sym "project") "maturity" (Sym "provisional")
                      "hierarchy" (SList (+ [(Sym "contains")] (lfor m members (id-node m))))
                      "references" (when binds (SList (+ [(Sym "refs")] binds)))
                      "meta" (meta-node [] legacy)}))

(defn json-to-tree [dag]
  "Forms (suite, project, chunks, contracts, tasks) and diagnostics for a legacy DAG dict."
  (check-top dag)
  (setv [dag top-carrier] (pop-dag-carrier dag))
  (setv diags [] remainder {} absent [])
  (setv [sid title] (epic-parts dag diags remainder absent))
  (for [[k v] (.items dag) :if (not (in k #("epic" "tasks" "chunks" "contracts")))]
    (setv (get remainder k) v))
  (setv tasks (valid-entities dag "tasks" diags remainder absent)
        chunks (valid-entities dag "chunks" diags remainder absent)
        contracts (valid-entities dag "contracts" diags remainder absent)
        pid (or (get top-carrier "id") (+ "project:" sid))
        out-c [] out-k [] out-t [] task-deps [])
  (.extend diags (duplicate-ids (+ [pid] (lfor e (+ tasks chunks contracts) (get e "id")))))
  (for [c chunks]
    (setv [n d _] (entity-form "chunk" c CHUNK-ROWS "module" {"maturity" (Sym "provisional")}))
    (.append out-k n) (.extend diags d))
  (for [c contracts]
    (setv [n d] (contract-to-form c))
    (.append out-c n) (.extend diags d))
  (for [t0 tasks]
    (setv [t extra] (task-metadata t0)
          [n d b] (entity-form "task" t TASK-ROWS "function" extra))
    (.append task-deps #((get t "id") (lfor [_ x] (.get b "deps" []) y x (str y))))
    (.append out-t n) (.extend diags d))
  (setv suite (subform "suite" (list (.items (| {"title" title "version" (Str "legacy") "status" (Sym "draft")}
                                                (dict (get (get top-carrier "suite") 0)))))))
  (.insert suite 1 (id-node sid))
  #((+ [suite (project-node pid chunks tasks task-deps (legacy-text remainder absent) (get top-carrier "project"))]
       out-k out-c out-t) diags))

(defn pop-dag-carrier [dag]
  "#(DAG-without-carrier {id project suite}): the native project id, and the project's and suite's carried fields
  (carried-fields, each #(top () ())), from the DAG's \"taskdagger\" object; DAG unchanged with empty parts when it has none that reads."
  (setv empty {"id" None "project" None "suite" #([] [] [])} c (.get dag CARRIER))
  (when (not (isinstance c dict)) (return #(dag empty)))
  (setv pid (.get c "id")
        project (carried-fields (.get c "project" {}))
        suite (carried-fields (.get c "suite" {})))
  (when (or (is project None) (is suite None) (not (or (is pid None) (str? pid))) (- (set c) #{"id" "project" "suite"}))
    (return #(dag empty)))
  #((dfor [k v] (.items dag) :if (!= k CARRIER) k v) {"id" pid "project" project "suite" suite}))

;; ---------------------------------------------------------------- tree-to-json

(defn sub-plist [node] (if (isinstance node SList) (plist (SList (cut node 1 None))) {}))

(defn unmap [buckets rows]
  "JSON dict of the ROWS found in BUCKETS (target -> {form-key node})."
  (setv out {})
  (for [[jk target fk kind _] rows]
    (setv n (.get (.get buckets target {}) fk))
    (when (is-not n None)
      (setv (get out jk)
            (if (and (isinstance kind dict) (in "obj" kind))
                (unmap {"self" (sub-plist n)} (get kind "rows"))
                (from-node kind n)))))
  out)

(defn legacy-of [form]
  "The :legacy remainder of FORM as a dict; B011 when it is not a JSON object."
  (setv text (.get (sub-plist (.get form.fields "meta")) "legacy"))
  (when (is text None) (return {}))
  (try (setv v (json.loads (str text)))
       (except [json.JSONDecodeError] (setv v None)))
  (when (not (isinstance v dict))
    (raise (BridgeError "B011" f"{form.id}: :legacy is not a JSON object")))
  v)

(defn deep-merge [base over]
  (setv out (dict base))
  (for [[k v] (.items over)]
    (setv (get out k) (if (and (isinstance v dict) (isinstance (.get out k) dict)) (deep-merge (get out k) v) v)))
  out)

(defn drop-path [d path]
  (setv ks (.split path ".") cur d)
  (for [k (cut ks -1)]
    (when (not (and (isinstance cur dict) (isinstance (.get cur k) dict))) (return None))
    (setv cur (get cur k)))
  (.pop cur (get ks -1) None))

(defn finish [mapped legacy]
  "MAPPED merged with LEGACY (legacy wins), then $absent keys dropped."
  (setv absent (.pop (dict legacy) "$absent" []) out (deep-merge mapped (dfor [k v] (.items legacy) :if (!= k "$absent") k v)))
  (for [p absent] (drop-path out p))
  out)

(defn form-buckets [form]
  {"top" form.fields "meta" (sub-plist (.get form.fields "meta"))
   "interface" (sub-plist (.get form.fields "interface")) "task" (sub-plist (.get form.fields "task"))})

(defn hierarchy-ids [form]
  (setv h (.get form.fields "hierarchy"))
  (if (isinstance h SList)
      (lfor x (cut h 1 None) (if (isinstance x SList) (str (get x 1)) (str x)))
      []))

(defn bind-pairs [project]
  "[(from-id to-id) ...] of the project's binds."
  (setv r (.get project.fields "references"))
  (if (isinstance r SList)
      (lfor b (cut r 1 None) :if (and (isinstance b SList) (= (get b 0) (Sym "bind")))
            #((str (get (get b 1) 1)) (str (get (get b 2) 1))))
      []))

(defn task-meta-json [form]
  "metadata.kind and metadata.maturity of a task form, only where they differ from build and provisional."
  (setv k (str (.get (sub-plist (.get form.fields "task")) "kind" "build"))
        m (field-str form "maturity") out {})
  (when (!= k "build") (setv (get out "kind") k))
  (when (and m (!= m "provisional")) (setv (get out "maturity") m))
  out)

(defn task-json [form deps]
  (setv m (unmap (form-buckets form) TASK-ROWS) md (task-meta-json form))
  (setv (get m "id") form.id (get m "dependencies") deps)
  (when md (setv (get m "metadata") md))
  (finish (with-carrier m (entity-carrier form "task")) (legacy-of form)))

(defn chunk-json [form]
  (setv m (unmap (form-buckets form) [(get CHUNK-ROWS 0)]))
  (setv (get m "id") form.id (get m "members") (hierarchy-ids form))
  (finish (with-carrier m (entity-carrier form "chunk")) (legacy-of form)))

(defn contract-json [form]
  (setv m (unmap (form-buckets form) CONTRACT-ROWS))
  (setv (get m "id") form.id)
  (finish (with-carrier m (entity-carrier form "contract")) (legacy-of form)))

(defn field-str [form k] (setv v (.get form.fields k)) (when (is-not v None) (str v)))

(defn project-of [model]
  (setv ps (lfor f model.forms :if (and (= f.head "contract") (= (field-str f "level") "project") (is f.parent None)) f))
  (when (not ps) (raise (BridgeError "B012" "no project-level contract")))
  (get ps 0))

(defn plan-pairs [model]
  "[(dep task) ...] of the derived plan when the model has an ordering, else []."
  (when (not (any (gfor f model.forms (in "ordering" f.fields)))) (return []))
  (setv plan (get (derive-plan model) 0))
  (if (is plan None) []
      (lfor t (.values plan.tasks) d t.deps #(d t.id))))

(defn tree-to-json [model]
  "Legacy dag.json dict of MODEL (bridge output or a native suite)."
  (setv project (project-of model)
        suite (next (gfor f model.forms :if (and (= f.head "suite") (is f.parent None)) f) None)
        others (lfor f model.forms :if (and (= f.head "contract") (is-not f project)) f)
        tasks (lfor f others :if (in "task" f.fields) f)
        chunks (lfor f others :if (and (not (in "task" f.fields)) (= (field-str f "level") "module")) f)
        contracts (lfor f others :if (not (or (in f tasks) (in f chunks))) f)
        deps (dfor f tasks f.id []))
  (for [[a b] (+ (plan-pairs model) (bind-pairs project)) :if (and (in b deps) (not-in a (get deps b)))]
    (.append (get deps b) a))
  (setv epic {})
  (when suite
    (setv (get epic "id") suite.id)
    (when (in "title" suite.fields) (setv (get epic "title") (str (get suite.fields "title")))))
  (setv out {"epic" epic
             "tasks" (lfor f tasks (task-json f (get deps f.id)))
             "chunks" (lfor f chunks (chunk-json f))
             "contracts" (lfor f contracts (contract-json f))}
        carrier (dag-carrier project suite chunks tasks))
  (when carrier (setv (get out CARRIER) carrier))
  (finish out (legacy-of project)))

(setv SUITE-DEFAULTS {"version" "legacy" "status" "draft"})

(defn suite-carrier [suite]
  "Suite fields json-to-tree would not give back: all but :title and :contains (the writer lays files out), and
  :version and :status where they differ from the synthesised ones."
  (if (is suite None) {}
      (dfor [k v] (.items suite.fields)
            :if (and (not-in k #("title" "contains")) (!= (str v) (.get SUITE-DEFAULTS k)))
            k (carried-value v))))

(defn project-carrier [project chunks tasks]
  "Project fields json-to-tree would not give back: its maturity when not provisional, its hierarchy when it differs
  from chunks then unchunked tasks, its references when it has an :ordering (the ordering is carried, so no binds are
  made from dependencies), and every other field but :level and :meta."
  (setv in-chunk (sfor c chunks m (hierarchy-ids c) m)
        computed (+ (lfor c chunks c.id) (lfor t tasks :if (not-in t.id in-chunk) t.id))
        out {})
  (for [[k v] (.items project.fields)]
    (when (cond (in k #("level" "meta")) False
                (= k "maturity") (!= (str v) "provisional")
                (= k "hierarchy") (!= (hierarchy-ids project) computed)
                (= k "references") (in "ordering" project.fields)
                True True)
      (setv (get out k) (carried-value v))))
  out)

(defn dag-carrier [project suite chunks tasks]
  "The DAG's native carrier: the project id when it is not project:SUITE-ID, and the project's and suite's carried fields; {} when there is nothing to carry."
  (setv sid (if suite suite.id "legacy") out {}
        p (project-carrier project chunks tasks) s (suite-carrier suite))
  (when (!= project.id (+ "project:" sid)) (setv (get out "id") project.id))
  (when p (setv (get out "project") p))
  (when s (setv (get out "suite") s))
  out)

;; ---------------------------------------------------------------- CLI legacy path

(defn read-json [path]
  "The UTF-8 JSON object at PATH, unchanged: the one JSON reader (dc-json-ban). B010 when the top level is not an object."
  (with [f (open path :encoding "utf-8")] (setv data (json.load f)))
  (when (not (isinstance data dict)) (raise (BridgeError "B010" "top level is not an object")))
  data)

(defn load-json-forms [path [allow-conflict False]]
  "Forms and diagnostics of the dag.json at PATH: read-json, aliases normalise, then json-to-tree."
  (setv dag (read-json path))
  (check-top dag)
  (setv [canon d1] (normalise dag allow-conflict)
        [forms d2] (json-to-tree canon))
  #(forms (+ d1 d2)))
