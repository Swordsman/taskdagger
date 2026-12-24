"tdag v1.3 DAG (epic, queues, tasks; no contracts) to a taskdagger dag.json, then to forms via c-bridge."

(import copy [deepcopy]
        taskdagger.diag [Diagnostic]
        taskdagger.graph [find-cycle]
        taskdagger.bridge [json-to-tree])

(setv MAX-SUBSYSTEMS 5)

(defn diag [code sev subject msg] (Diagnostic :code code :severity sev :message msg :subject subject))

(defn tasks-of [tdag]
  (setv ts (.get tdag "tasks" []))
  (if (isinstance ts list) (lfor t ts :if (isinstance t dict) t) []))

(defn deps-of [t] (setv d (.get t "dependencies" [])) (if (isinstance d list) (lfor x d (str x)) []))

;; ---------------------------------------------------------------- 1 integrity

(defn integrity [tasks]
  "MG003 duplicate ids, MG002 dangling dependencies, MG001 a cycle (smallest id on it)."
  (setv ids (lfor t tasks (str (.get t "id"))) known (set ids) seen #{} dups [] out [])
  (for [i ids]
    (when (and (in i seen) (not (in i dups))) (.append dups i))
    (.add seen i))
  (for [i dups] (.append out (diag "MG003" "error" i f"task id {i} is used twice")))
  (for [t tasks  d (deps-of t) :if (not (in d known))]
    (.append out (diag "MG002" "error" (str (get t "id")) f"dependency {d} names no task")))
  (when (not out)
    (setv cyc (find-cycle ids (lfor t tasks d (deps-of t) #(d (str (get t "id"))))))
    (when cyc (.append out (diag "MG001" "error" (min cyc) (+ "cycle " (.join " -> " cyc))))))
  out)

;; ---------------------------------------------------------------- 4 chunks

(defn subsystem-of [t] (setv m (.get t "metadata")) (str (if (isinstance m dict) (.get m "subsystem") None)))

(defn queue-order [tdag tasks]
  "Queue ids: the queues list first, then queues only tasks name, each once."
  (setv out [])
  (for [q (+ (lfor q (.get tdag "queues" []) :if (isinstance q dict) (.get q "id"))
             (lfor t tasks (.get t "queue_id")))
        :if (and (is-not q None) (not (in (str q) out)))]
    (.append out (str q)))
  out)

(defn uniq [xs] (setv out []) (for [x xs :if (not (in x out))] (.append out x)) out)

(defn chunk-groups [tdag tasks]
  "[(chunk-id [member ids]) ...]; a queue naming more than 5 subsystems splits per subsystem."
  (setv out [])
  (for [q (queue-order tdag tasks)]
    (setv ms (lfor t tasks :if (= (str (.get t "queue_id")) q) t)
          subs (uniq (map subsystem-of ms)))
    (if (> (len subs) MAX-SUBSYSTEMS)
        (for [s subs]
          (.append out #(f"chunk-{q}-{s}" (lfor t ms :if (= (subsystem-of t) s) (str (get t "id"))))))
        (.append out #(f"chunk-{q}" (lfor t ms (str (get t "id")))))))
  out)

;; ---------------------------------------------------------------- 2, 3, 6 edge contracts

(defn shared-artifacts [dep task]
  (setv ins (.get task "input_artifacts" []))
  (lfor a (.get dep "output_artifacts" []) :if (in a ins) a))

(defn edge-fixtures [shared]
  [{"label" "happy" "input" {"artifacts" shared} "expected_output" {"accepted" True} "auto_generated" True}
   {"label" "missing input" "input" {"artifacts" []} "expected_error" "MissingArtifact" "auto_generated" True}])

(defn edge-contract [dep task same-chunk]
  (setv d (str (get dep "id")) t (str (get task "id")) shared (shared-artifacts dep task))
  {"id" f"edge:{d}:{t}" "type" "interface"
   "parties" {"provider" d "consumers" [t]}
   "definition" {"description" (+ f"{t} consumes from {d}: " (if shared (.join ", " shared) "no shared artifacts"))
                 "side_effects" ["none"]}
   "scope" (if same-chunk "internal" "boundary")
   "contract_maturity" (if shared "frozen" "provisional")
   "fixtures" (edge-fixtures shared)})

(defn add-link [task side cid]
  "Record CID under TASK.metadata.contracts[SIDE] and refresh contract_ids (union of provides and requires)."
  (setv m (.setdefault task "metadata" {}) cs (.setdefault m "contracts" {}))
  (.append (.setdefault cs side []) cid)
  (setv (get task "contract_ids") (uniq (+ (.get cs "provides" []) (.get cs "requires" [])))))

;; ---------------------------------------------------------------- 5 quality metric

(defn chunk-json [cid members contracts]
  (setv ms (set members)
        ends (lfor c contracts #((get c "parties" "provider") (get c "parties" "consumers" 0)))
        internal (len (lfor [a b] ends :if (and (in a ms) (in b ms)) 1))
        boundary (len (lfor [a b] ends :if (= (+ (in a ms) (in b ms)) 1) 1))
        total (+ internal boundary))
  {"id" cid "members" members "internal_contract_count" internal "boundary_contract_count" boundary
   "quality_metric" (if total (/ internal total) 1.0)})

(defn report-of [tasks chunks contracts]
  (setv frozen (len (lfor c contracts :if (= (get c "contract_maturity") "frozen") c)))
  {"chunks" (lfor c chunks
                  :setv [i b] #((get c "internal_contract_count") (get c "boundary_contract_count"))
                  {"boundary" b "id" (get c "id") "internal" i "warn" (< (* 2 i) (+ i b))})
   "contracts" (len contracts) "fixtures" (* 2 (len contracts))
   "frozen" frozen "provisional" (- (len contracts) frozen) "tasks" (len tasks)})

;; ---------------------------------------------------------------- public

(defn check-tdag [tdag]
  (when (not (isinstance tdag dict))
    (raise (TypeError f"tdag must be a dict, got {(. (type tdag) __name__)}"))))

(defn migrate-to-json [tdag]
  "(dag report diagnostics); dag and report are None when integrity fails. TDAG is never mutated."
  (check-tdag tdag)
  (setv dag (deepcopy tdag) tasks (tasks-of dag) diags (integrity tasks))
  (when diags (return #(None None diags)))
  (setv groups (chunk-groups dag tasks)
        chunk-of (dfor [cid ms] groups m ms m cid)
        by-id (dfor t tasks (str (get t "id")) t)
        contracts [])
  (for [t tasks  d (deps-of t)]
    (setv dep (get by-id d) tid (str (get t "id"))
          c (edge-contract dep t (and (in d chunk-of) (= (.get chunk-of d) (.get chunk-of tid)))))
    (.append contracts c)
    (add-link t "requires" (get c "id"))
    (add-link dep "provides" (get c "id")))
  (setv chunks (lfor [cid ms] groups (chunk-json cid ms contracts)))
  (setv (get dag "chunks") chunks (get dag "contracts") contracts)
  #(dag (report-of tasks chunks contracts) []))

(defn migrate-tdag [tdag]
  "(forms report diagnostics): json-to-tree of migrate-to-json's dag; no forms on an integrity error."
  (setv [dag report diags] (migrate-to-json tdag))
  (when (is dag None) (return #([] None diags)))
  (setv [forms d2] (json-to-tree dag))
  #(forms report (+ diags d2)))
