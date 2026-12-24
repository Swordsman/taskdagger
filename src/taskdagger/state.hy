"Pure execution state machine: state from a plan, events by an explicit transition table, chunk roll-up, contract-break cascades, consistency checks."

(import copy
        datetime [datetime timedelta timezone]
        taskdagger.diag [Diagnostic]
        taskdagger.fsutil [utc-now]
        taskdagger.model [Model field]
        taskdagger.plan [Plan]
        taskdagger.readiness [ready-tasks]
        taskdagger.manifest [defaults get-setting human-gates])

(setv SCHEMA 3
      DONE #("completed" "skipped")
      ACTIVE #("in_progress" "waiting_human" "partial")
      MANUAL "manual"
      EDITED "edited after freeze"
      ID-FIELDS #("task" "chunk" "contract" "worker")
      OPEN #("pending" "ready")
      CHECKS #(1 2 3 4 5 6 7)
      PROVENANCES #("worker-reported" "executor-verified" "executor-authored")
      ;; event kind -> (from statuses, to status); fail picks its target at runtime
      TASK-MOVES {"start" #(#("ready" "partial") "in_progress")
                  "report-done" #(#("in_progress") "in_progress")
                  "dispatch" #(#("ready") "ready")
                  "complete" #(#("in_progress") "completed")
                  "fail" #(#("in_progress") None)
                  "partial" #(#("in_progress") "partial")
                  "skip" #(#("pending" "ready" "blocked" "waiting_human" "failed" "partial") "skipped")
                  "retry" #(#("failed") "ready")
                  "block" #(#("pending" "ready") "blocked")
                  "unblock" #(#("blocked") "pending")
                  "waiting-human" #(#("ready") "waiting_human")
                  "human-approve" #(#("waiting_human") "ready")}
      CONTRACT-KINDS #("break-contract" "freeze-contract" "record-stub")
      CHUNK-KINDS #("verify-chunk" "fail-chunk" "restart-chunk")
      REQUIRED {"dispatch" #("task" "worker" "window-seconds") "record-evidence" #("ok") "note" #("text")
                "block" #("task" "reason") "sync" #("contracts")})

;; ---------------------------------------------------------------- small helpers

(defn diag [code message subject [severity "error"]]
  (Diagnostic code severity message :subject subject))

(defn errors? [diags]
  (any (gfor d diags (= d.severity "error"))))

(defn check-dict [x what]
  (when (not (isinstance x dict))
    (raise (TypeError f"{what} must be a dict, got {(. (type x) __name__)}")))
  x)

(defn check-plan [plan]
  (when (not (isinstance plan Plan))
    (raise (TypeError f"plan must be a Plan, got {(. (type plan) __name__)}")))
  plan)

(defn parse-time [s]
  (.replace (datetime.strptime s "%Y-%m-%dT%H:%M:%SZ") :tzinfo timezone.utc))

(defn format-time [t]
  (.strftime t "%Y-%m-%dT%H:%M:%SZ"))

(defn add-seconds [s n]
  (format-time (+ (parse-time s) (timedelta :seconds n))))

(defn seconds-between [a b]
  (.total-seconds (- (parse-time b) (parse-time a))))

(defn task-of [s id] (get (get s "tasks") id))

(defn chunk-of-task [s id]
  "The chunk listing ID as a member, else None."
  (next (gfor [c ch] (.items (get s "chunks")) :if (in id (get ch "members")) c) None))

;; ---------------------------------------------------------------- new state

(defn new-task []
  {"status" "pending" "attempts" 0 "started-at" None "completed-at" None "eligible-at" None "error" None
   "reported" False "provenance" None "blocked-by" [] "partial-artifacts" [] "approved" False "dispatch" None})

(defn new-chunk [c]
  {"status" "pending" "members" (list c.members) "children" (list c.children) "parent" c.parent
   "boundary" (list c.boundary-contracts) "pool" c.pool "started-at" None "verified-at" None
   "evidence" [] "held" False})

(defn maturity-of [model id]
  (setv f (.get model.index id))
  (if (is f None) "provisional" (str (field f "maturity" "provisional"))))

(defn new-contract-of [maturity]
  {"maturity" maturity "stub" False "observed-at" None "provenance" None "hash" None "broken-reason" None})

(defn new-contract [model id]
  (new-contract-of (maturity-of model id)))

(defn contract-ids [plan]
  "Task contracts, the contracts they require and every chunk boundary contract, sorted."
  (sorted (| (set plan.tasks)
             (sfor t (.values plan.tasks) r t.requires r)
             (sfor c (.values plan.chunks) b c.boundary-contracts b))))

(defn policy-of [plan manifest]
  {"readiness" (get-setting manifest "readiness")
   "chunk-gate" (get-setting manifest "enforcement.chunk-gate")
   "mode" (get-setting manifest "enforcement.mode")
   "start-on-observed" (get-setting manifest "enforcement.start-on-observed")
   "retry-max" (get-setting manifest "retry.max")
   "backoff-seconds" (get-setting manifest "retry.backoff-seconds")
   "drift-policy" (get-setting manifest "enforcement.drift-policy")
   "gated" (sorted (| (set (human-gates manifest (list plan.tasks)))
                      (sfor t (.values plan.tasks) :if t.human-gate t.id)))})

(defn new-state [plan model [manifest None] [now None] [ready-fn None]]
  "Initial state for PLAN: every task pending, then readiness recomputed and chunks rolled up."
  (check-plan plan)
  (when (not (isinstance model Model))
    (raise (TypeError f"model must be a Model, got {(. (type model) __name__)}")))
  (setv now (or now (utc-now))
        s {"schema" SCHEMA "revision" 0 "created-at" now "updated-at" now
           "policy" (policy-of plan (or manifest (defaults))) "halted" False
           "tasks" (dfor i (sorted plan.tasks) i (new-task))
           "chunks" (dfor [i c] (.items plan.chunks) i (new-chunk c))
           "contracts" (dfor i (contract-ids plan) i (new-contract model i))
           "evidence" [] "events" [] "metrics" {}})
  (settle s plan (or ready-fn ready-tasks) {} {})
  s)

;; ---------------------------------------------------------------- cascades

(defn dependents [plan id]
  "Every task that transitively depends on ID, sorted."
  (setv out (set) todo [id])
  (while todo
    (setv cur (.pop todo))
    (for [e plan.edges :if (and (= e.src cur) (not-in e.dst out))]
      (.add out e.dst)
      (.append todo e.dst)))
  (sorted out))

(defn block-by [s ids blocker]
  "Block every task in IDS not completed or skipped, recording BLOCKER; active tasks keep their status (S017)."
  (setv out [])
  (for [i ids :if (in i (get s "tasks"))]
    (setv t (task-of s i) st (get t "status"))
    (cond (in st DONE) None
          (in st ACTIVE) (.append out (diag "S017" f"{i} is {st}; cascade from {blocker} left it for the executor" i "warning"))
          True (setv (get t "status") "blocked"
                     (get t "blocked-by") (sorted (| (set (get t "blocked-by")) #{blocker})))))
  out)

(defn release [s blocker]
  "Remove BLOCKER from every blocked-by; a blocked task whose list empties becomes pending."
  (for [t (.values (get s "tasks")) :if (in blocker (get t "blocked-by"))]
    (setv (get t "blocked-by") (lfor b (get t "blocked-by") :if (!= b blocker) b))
    (when (and (not (get t "blocked-by")) (= (get t "status") "blocked"))
      (setv (get t "status") "pending"))))

(defn recompute [s plan ready-fn]
  "Move pending tasks to ready as READY-FN allows."
  (for [i (ready-fn plan s)]
    (when (= (get (task-of s i) "status") "pending")
      (setv (get (task-of s i) "status") "ready"))))

;; ---------------------------------------------------------------- chunk roll-up

(defn chunk-depth [s cid]
  (setv d 0 p (get (get (get s "chunks") cid) "parent"))
  (while (and p (in p (get s "chunks")) (< d 100))
    (+= d 1)
    (setv p (get (get (get s "chunks") p) "parent")))
  d)

(defn member-statuses [s ch]
  (lfor m (get ch "members") :if (in m (get s "tasks")) (get (task-of s m) "status")))

(defn child-broken? [s ch]
  (any (gfor k (get ch "children") :if (in k (get s "chunks"))
             b (get (get (get s "chunks") k) "boundary")
             (= (.get (.get (get s "contracts") b {}) "maturity") "broken"))))

(defn chunk-done? [s ch]
  (setv ms (member-statuses s ch) kids (get ch "children"))
  (and (or ms kids)
       (all (gfor x ms (in x DONE)))
       (all (gfor k kids (= (.get (.get (get s "chunks") k {}) "status") "verified")))))

(defn started? [s ch ms]
  "True when a member left pending/ready or a child chunk left pending: a child's work is the parent's work."
  (or (any (gfor x ms (not-in x OPEN)))
      (any (gfor k (get ch "children")
                 (not-in (.get (.get (get s "chunks") k {}) "status") #(None "pending"))))))

(defn rolled-status [s ch]
  "The status roll-up gives chunk CH from its current status."
  (setv cur (get ch "status") ms (member-statuses s ch))
  (cond (= cur "verified") cur
        (child-broken? s ch) "blocked"
        (= cur "failed") cur
        (in "failed" ms) "failed"
        True (do (setv base (if (and (in cur #("pending" "blocked")) (started? s ch ms))
                                "building"
                                (if (= cur "blocked") "pending" cur)))
                 (if (and (= base "building") (not (get ch "held")) (chunk-done? s ch)) "verifying" base))))

(defn roll-up [s now]
  "Apply roll-up to every chunk, innermost first."
  (for [cid (sorted (get s "chunks") :key (fn [c] #((- (chunk-depth s c)) c)))]
    (setv ch (get (get s "chunks") cid) new (rolled-status s ch))
    (when (and (= new "building") (is (get ch "started-at") None))
      (setv (get ch "started-at") now))
    (setv (get ch "status") new)))

(defn release-holds [s before event]
  "Clear a restarted chunk's hold once a later event changed a member's status or recorded evidence for it."
  (when (= (.get event "kind") "restart-chunk") (return))
  (for [[cid ch] (.items (get s "chunks")) :if (get ch "held")]
    (when (or (and (= (.get event "kind") "record-evidence") (= (.get event "chunk") cid))
              (any (gfor m (get ch "members")
                         (!= (.get (.get (.get before "tasks" {}) m {}) "status")
                             (.get (.get (get s "tasks") m {}) "status")))))
      (setv (get ch "held") False))))

(defn metrics [s]
  (setv ts (.values (get s "tasks")) by {} chunks (.values (get s "chunks")))
  (for [t ts] (setv (get by (get t "status")) (+ (.get by (get t "status") 0) 1)))
  {"by-status" by
   "attempts" (sum (gfor t ts (get t "attempts")))
   "failures" (sum (gfor e (get s "events") (= (get e "kind") "fail")))
   "verified-pools" (sorted (sfor c chunks :if (and (get c "pool") (= (get c "status") "verified")) (get c "pool")))
   "unverified-pools" (sorted (sfor c chunks :if (and (get c "pool") (!= (get c "status") "verified")) (get c "pool")))})

(defn settle [s plan ready-fn before event]
  "Recompute readiness, release holds, roll chunks up and refresh metrics."
  (recompute s plan ready-fn)
  (release-holds s before event)
  (roll-up s (get s "updated-at"))
  (setv (get s "metrics") (metrics s)))

;; ---------------------------------------------------------------- task events

(defn ok-evidence? [s key id [check None] [kind None]]
  (any (gfor ev (get s "evidence")
             (and (= (.get ev key) id) (is (.get ev "ok") True)
                  (or (is check None) (= (.get ev "check") check))
                  (or (is kind None) (= (.get ev "kind") kind))))))

(defn on-complete [s plan e now t]
  (setv prov (.get e "provenance" "worker-reported") id (get e "task"))
  (cond (not-in prov PROVENANCES) [(diag "S014" f"unknown provenance {prov}" id)]
        (not (get t "reported")) [(diag "S005" f"complete of {id} without report-done" id)]
        (and (= prov "executor-verified") (not (ok-evidence? s "task" id)))
        [(diag "S009" f"executor-verified completion of {id} without evidence" id)]
        True (do (setv (get t "status") "completed" (get t "completed-at") now (get t "provenance") prov
                       (get t "dispatch") None)
                 (release s id)
                 [])))

(defn on-fail [s plan e now t]
  (setv id (get e "task") p (get s "policy"))
  (+= (get t "attempts") 1)
  (setv (get t "error") (.get e "error")
        (get t "eligible-at") (add-seconds now (* (get p "backoff-seconds") (** 2 (- (get t "attempts") 1)))))
  (if (< (get t "attempts") (get p "retry-max"))
      (do (setv (get t "status") "ready") [])
      (do (setv (get t "status") "failed")
          (+ [(diag "S011" f"{id} exhausted {(get t "attempts")} attempts; assess its contract" id "warning")]
             (block-by s (dependents plan id) id)))))

(defn on-task-move [s plan e now t to]
  "Status-only moves plus their side fields."
  (setv kind (get e "kind") id (get e "task"))
  (setv (get t "status") to)
  (cond (= kind "start") (setv (get t "started-at") now (get t "reported") False)
        (= kind "report-done") (do (setv (get t "reported") True)
                                   (when (in "evidence" e) (add-evidence s (evidence-event e) now)))
        (= kind "block") (setv (get t "blocked-by") (sorted (| (set (get t "blocked-by")) #{MANUAL}))
                               (get t "error") (get e "reason"))
        (= kind "dispatch") (setv (get t "dispatch") {"worker" (get e "worker") "dispatched-at" now
                                                       "window-seconds" (get e "window-seconds")
                                                       "last-signal" now})
        (= kind "partial") (setv (get t "partial-artifacts") (list (.get e "artifacts" [])))
        (= kind "unblock") (do (setv (get t "blocked-by") (lfor b (get t "blocked-by") :if (!= b MANUAL) b))
                               (when (get t "blocked-by") (setv (get t "status") "blocked")))
        (= kind "human-approve") (setv (get t "approved") True))
  (when (in kind #("skip" "retry")) (release s id))
  [])

(defn on-task-event [s plan e now]
  (setv id (get e "task") kind (get e "kind"))
  (when (not-in id (get s "tasks")) (return [(diag "S002" f"unknown task {id}" id)]))
  (setv t (task-of s id) [froms to] (get TASK-MOVES kind))
  (cond (not-in (get t "status") froms)
        [(diag "S001" f"illegal {kind} of {id} from {(get t "status")}" id)]
        (and (= kind "start") (in id (get (get s "policy") "gated")) (not (get t "approved")))
        [(diag "S008" f"start of gated task {id} before human approval" id)]
        (and (= kind "report-done") (in "evidence" e) (is-not (get (get e "evidence") "ok") True))
        [(diag "S018" f"report-done of {id} with failing evidence" id)]
        (= kind "complete") (on-complete s plan e now t)
        (= kind "fail") (on-fail s plan e now t)
        True (on-task-move s plan e now t to)))

;; ---------------------------------------------------------------- contract events

(defn requirers [plan id]
  (sorted (gfor t (.values plan.tasks) :if (in id t.requires) t.id)))

(defn on-contract-event [s plan e now]
  (setv id (get e "contract") kind (get e "kind"))
  (when (not-in id (get s "contracts")) (return [(diag "S004" f"unknown contract {id}" id)]))
  (setv c (get (get s "contracts") id) m (get c "maturity"))
  (cond (= kind "record-stub")
        (if (= m "frozen")
            (do (setv (get c "stub") True) [])
            [(diag "S015" f"record-stub on {id}, which is {m}, not frozen" id)])
        (= kind "break-contract")
        (do (setv (get c "maturity") "broken" (get c "broken-reason") (.get e "reason"))
            (when (= (get (get s "policy") "drift-policy") "halt") (setv (get s "halted") True))
            (block-by s (requirers plan id) id))
        (= m "frozen") [(diag "S016" f"freeze-contract of {id}, already frozen" id)]
        True (do (setv (get c "maturity") "frozen" (get c "hash") (.get e "hash") (get c "broken-reason") None)
                 (release s id)
                 [])))

;; ---------------------------------------------------------------- chunk events

(defn verify-diags [s cid ch]
  (setv out (lfor b (get ch "boundary")
                  :if (!= (.get (.get (get s "contracts") b {}) "maturity") "frozen")
                  (diag "S007" f"boundary contract {b} of {cid} not frozen" b))
        missing (lfor n CHECKS :if (not (ok-evidence? s "chunk" cid n)) n))
  (when missing
    (.append out (diag "S006" f"{cid} lacks ok evidence for checks {missing}" cid)))
  (when (and (= (get ch "pool") "ui") (not (ok-evidence? s "chunk" cid None "screenshot")))
    (.append out (diag "S013" f"ui chunk {cid} lacks screenshot evidence" cid)))
  out)

(defn on-chunk-event [s plan e now]
  (setv cid (get e "chunk") kind (get e "kind"))
  (when (not-in cid (get s "chunks")) (return [(diag "S003" f"unknown chunk {cid}" cid)]))
  (setv ch (get (get s "chunks") cid) st (get ch "status")
        need (get {"verify-chunk" "verifying" "fail-chunk" "verifying" "restart-chunk" "failed"} kind))
  (when (!= st need) (return [(diag "S012" f"illegal {kind} of {cid} from {st}" cid)]))
  (cond (= kind "verify-chunk")
        (do (setv found (verify-diags s cid ch))
            (when (not found)
              (setv (get ch "status") "verified" (get ch "verified-at") now
                    (get ch "evidence") (lfor ev (get s "evidence") :if (= (.get ev "chunk") cid) (get ev "id"))))
            found)
        (= kind "fail-chunk") (do (setv (get ch "status") "failed") [])
        True (do (setv (get ch "status") "building" (get ch "evidence") [] (get ch "held") True
                       (get s "evidence") (lfor ev (get s "evidence") :if (!= (.get ev "chunk") cid) ev))
                 [])))

;; ---------------------------------------------------------------- other events

(defn evidence-event [e]
  "The record-evidence fields of a report-done EVENT's evidence dict, for its task."
  (setv ev (get e "evidence"))
  (| {"task" (get e "task") "ok" (get ev "ok") "detail" (.get ev "detail" "")}
     (dfor k #("check" "evidence-kind") :if (in k ev) k (get ev k))
     (if (and (in "kind" ev) (not-in "evidence-kind" ev)) {"evidence-kind" (get ev "kind")} {})))

(defn add-evidence [s e now]
  "Append one evidence item built from record-evidence fields E."
  (setv item {"id" f"ev-{(+ (len (get s "events")) 1)}" "check" (.get e "check") "kind" (.get e "evidence-kind" "fixture")
              "ok" (is (get e "ok") True) "detail" (.get e "detail" "") "at" now})
  (for [k #("task" "chunk" "contract") :if (in k e)] (setv (get item k) (get e k)))
  (.append (get s "evidence") item))

(defn on-evidence [s plan e now]
  (setv targets (lfor k #("task" "chunk" "contract") :if (in k e) k))
  (when (not targets) (return [(diag "S014" "record-evidence needs task, chunk or contract" None)]))
  (for [[k pool code] [["task" "tasks" "S002"] ["chunk" "chunks" "S003"] ["contract" "contracts" "S004"]]]
    (when (and (in k e) (not-in (get e k) (get s pool)))
      (return [(diag code f"unknown {k} {(get e k)}" (get e k))])))
  (add-evidence s e now)
  [])

(defn sync-tasks [s plan]
  "Add plan tasks missing from S; drop idle tasks the plan lost, keep active ones (S027)."
  (setv tasks (get s "tasks") out [])
  (for [i (sorted plan.tasks) :if (not-in i tasks)] (setv (get tasks i) (new-task)))
  (for [i (sorted tasks) :if (not-in i plan.tasks)]
    (if (in (get (get tasks i) "status") #("pending" "ready" "blocked"))
        (do (del (get tasks i)) (release s i))
        (.append out (diag "S027" f"{i} is no longer in the plan; kept as {(get (get tasks i) "status")}" i "warning"))))
  out)

(defn sync-chunks [s plan]
  "Chunks follow the plan: new ones added, lost ones removed, layout fields rewritten."
  (setv old (get s "chunks"))
  (setv (get s "chunks")
        (dfor [i c] (.items plan.chunks)
              i (if (in i old)
                    (| (get old i) (dfor [k v] (.items (new-chunk c)) :if (in k #("members" "children" "parent" "boundary" "pool")) k v))
                    (new-chunk c)))))

(defn sync-cascade [s plan id]
  "Block the edited contract's own task; its requirers too once that task is done or absent."
  (setv own (.get (get s "tasks") id))
  (if (and own (not-in (get own "status") DONE))
      (block-by s [id] id)
      (block-by s (requirers plan id) id)))

(defn sync-contract [s plan id view]
  "Set contract ID from its VIEW entry {maturity hash current}; cascade or release on a change."
  (setv c (.setdefault (get s "contracts") id (new-contract-of "provisional"))
        old (get c "maturity") new (get view "maturity")
        edited (and (= new "frozen") (in "current" view) (!= (get view "current") (.get view "hash"))))
  (setv (get c "maturity") (if edited "broken" new) (get c "hash") (.get view "hash"))
  (cond edited (do (setv was-edited (= (get c "broken-reason") EDITED) (get c "broken-reason") EDITED)
                   (if (and (= old "broken") was-edited) [] (sync-cascade s plan id)))
        (and (= new "broken") (!= old "broken")) (block-by s (requirers plan id) id)
        (= new "frozen") (do (setv (get c "broken-reason") None) (release s id) [])
        True []))

(defn on-sync [s plan e now]
  "State follows PLAN and the contract view in the event's contracts field."
  (setv view (get e "contracts") out (+ (sync-tasks s plan) (do (sync-chunks s plan) [])))
  (for [i (contract-ids plan) :if (not-in i (get s "contracts"))]
    (setv (get (get s "contracts") i) (new-contract-of "provisional")))
  (for [i (sorted view)] (.extend out (sync-contract s plan i (get view i))))
  out)

(defn on-resume [s plan e now]
  (resume-tasks s)
  [])

(defn handler-of [kind]
  (cond (in kind TASK-MOVES) on-task-event
        (in kind CONTRACT-KINDS) on-contract-event
        (in kind CHUNK-KINDS) on-chunk-event
        (= kind "record-evidence") on-evidence
        (= kind "resume") on-resume
        (= kind "sync") on-sync
        (= kind "note") (fn [s plan e now] [])
        True None))

(defn required-fields [kind]
  (cond (in kind REQUIRED) (get REQUIRED kind)
        (in kind TASK-MOVES) #("task")
        (in kind CONTRACT-KINDS) #("contract")
        (in kind CHUNK-KINDS) #("chunk")
        True #()))

;; ---------------------------------------------------------------- field types

(defn int? [x] (and (isinstance x int) (not (isinstance x bool))))

(defn type-problem [e]
  "A message naming the first wrongly typed field of event E, else None."
  (setv ev (.get e "evidence" {}))
  (cond (any (gfor k ID-FIELDS (and (in k e) (not (isinstance (get e k) str)))))
        "ids must be strings"
        (and (in "window-seconds" e) (not (int? (get e "window-seconds")))) "window-seconds must be an int"
        (and (is-not (.get e "check") None) (not (and (int? (get e "check")) (<= 1 (get e "check") 7))))
        "check must be an int 1..7"
        (and (in "evidence-kind" e) (not (isinstance (get e "evidence-kind") str))) "evidence-kind must be a string"
        (and (in "contracts" e) (not (and (isinstance (get e "contracts") dict)
                                          (all (gfor v (.values (get e "contracts")) (isinstance v dict))))))
        "contracts must map ids to {maturity hash current}"
        (and (in "evidence" e) (not (and (isinstance ev dict) (isinstance (.get ev "ok") bool))))
        "evidence must be a dict with a bool ok"
        (and (isinstance ev dict) (is-not (.get ev "check") None)
             (not (and (int? (get ev "check")) (<= 1 (get ev "check") 7))))
        "evidence check must be an int 1..7"
        True None))

;; ---------------------------------------------------------------- apply

(defn append-event [s e now]
  (.append (get s "events")
           (| {"seq" (+ (len (get s "events")) 1) "at" now}
              (dfor [k v] (.items e) :if (not-in k #("seq" "at")) k (copy.deepcopy v)))))

(defn apply-event [state event plan [model None] [now None] [ready-fn None]]
  "#(new-state diags) after EVENT; on an error the input state comes back unchanged."
  (check-dict state "state")
  (check-dict event "event")
  (check-plan plan)
  (setv now (or now (utc-now)) kind (.get event "kind")
        handler (if (isinstance kind str) (handler-of kind) None))
  (when (is handler None)
    (return #(state [(diag "S010" f"unknown event kind {kind}" (str kind))])))
  (setv missing (lfor f (required-fields kind) :if (not-in f event) f))
  (when missing
    (return #(state [(diag "S014" f"{kind} event missing {missing}" (.get event "task" (.get event "chunk")))])))
  (setv problem (type-problem event))
  (when problem
    (return #(state [(diag "S014" f"{kind} event: {problem}" (.get event "task" (.get event "chunk")))])))
  (setv s (copy.deepcopy state) found (handler s plan event now))
  (when (errors? found) (return #(state found)))
  (setv (get s "updated-at") now)
  (append-event s event now)
  (settle s plan (or ready-fn ready-tasks) state event)
  #(s found))

(defn replay-events [plan model events [manifest None] [created-at None] [ready-fn None]]
  "Fold apply-event over new-state, each event at its recorded at."
  (when (not (isinstance events #(list tuple)))
    (raise (TypeError f"events must be a list, got {(. (type events) __name__)}")))
  (setv start (or created-at (if events (.get (get events 0) "at") None) (utc-now))
        s (new-state plan model manifest start ready-fn) diags [])
  (for [e events]
    (check-dict e "event")
    (setv [s found] (apply-event s (dfor [k v] (.items e) :if (not-in k #("seq" "at")) k v)
                                 plan model (.get e "at" start) ready-fn))
    (.extend diags found))
  #(s diags))

;; ---------------------------------------------------------------- queries

(defn ready-ids [s]
  (sfor [i t] (.items (get s "tasks")) :if (= (get t "status") "ready") i))

(defn newly-ready [before after]
  "Sorted ids ready in AFTER and not ready in BEFORE."
  (check-dict before "before state")
  (check-dict after "after state")
  (sorted (- (ready-ids after) (ready-ids before))))

(defn visible-outputs [state]
  "Sorted completed task ids whose chunk is verified or that have no chunk."
  (check-dict state "state")
  (sorted (gfor [i t] (.items (get state "tasks"))
                :if (= (get t "status") "completed")
                :setv c (chunk-of-task state i)
                :if (or (is c None) (= (get (get (get state "chunks") c) "status") "verified"))
                i)))

(defn resume-tasks [s]
  (for [t (.values (get s "tasks")) :if (= (get t "status") "in_progress")]
    (setv (get t "status") "ready" (get t "dispatch") None)))

(defn resume [state [now None]]
  "Every in_progress task back to ready, dispatch cleared, one resume event appended."
  (check-dict state "state")
  (setv now (or now (utc-now)) s (copy.deepcopy state))
  (resume-tasks s)
  (setv (get s "updated-at") now)
  (append-event s {"kind" "resume"} now)
  (setv (get s "metrics") (metrics s))
  s)

(defn reconcile [state live-workers now]
  "S030 for each in_progress task whose dispatch window passed with its worker not live."
  (check-dict state "state")
  (when (not (isinstance live-workers #(list tuple)))
    (raise (TypeError f"live-workers must be a list, got {(. (type live-workers) __name__)}")))
  (lfor [i t] (sorted (.items (get state "tasks")))
        :setv d (get t "dispatch")
        :if (and (= (get t "status") "in_progress") d
                 (> (seconds-between (get d "dispatched-at") now) (get d "window-seconds"))
                 (not-in (get d "worker") live-workers))
        (diag "S030" f"{i} dispatched to {(get d "worker")} is overdue" i "warning")))

;; ---------------------------------------------------------------- verify-state

(defn blocked-diags [s]
  (lfor [i t] (sorted (.items (get s "tasks")))
        :if (and (= (get t "status") "blocked")
                 (not (any (gfor b (get t "blocked-by")
                                 (or (= b MANUAL)
                                     (= (.get (.get (get s "contracts") b {}) "maturity") "broken")
                                     (= (.get (.get (get s "tasks") b {}) "status") "failed"))))))
        (diag "S020" f"{i} is blocked with no broken contract or failed task in blocked-by" i)))

(defn rollup-diags [s]
  (lfor [cid ch] (sorted (.items (get s "chunks")))
        :if (or (!= (rolled-status s ch) (get ch "status"))
                (and (= (get ch "status") "verified") (not (chunk-done? s ch))))
        (diag "S021" f"{cid} status {(get ch "status")} disagrees with roll-up" cid)))

(defn task-field-diags [s]
  (+ (lfor [i t] (sorted (.items (get s "tasks")))
           :if (and (= (get t "status") "in_progress") (is (get t "started-at") None))
           (diag "S023" f"{i} in_progress without started-at" i))
     (lfor [i t] (sorted (.items (get s "tasks")))
           :if (and (= (get t "status") "completed") (is (get t "provenance") None))
           (diag "S024" f"{i} completed without provenance" i))))

(defn view-diags [s view]
  "S028 per contract whose maturity in state differs from the contract VIEW."
  (lfor i (sorted view) :if (in i (get s "contracts"))
        :setv m (get (get (get s "contracts") i) "maturity")
        :if (!= m (get (get view i) "maturity"))
        (diag "S028" f"{i} is {m} in state but {(get (get view i) "maturity")} in the contract view" i)))

(defn verify-state [state plan [contracts None]]
  "Consistency diagnostics S020-S026 for STATE against PLAN, plus S028 against the CONTRACTS view when given."
  (check-dict state "state")
  (check-plan plan)
  (when (!= (.get state "schema") SCHEMA)
    (return [(diag "S025" f"schema {(.get state "schema")} is not {SCHEMA}" "schema")]))
  (+ (lfor i (sorted plan.tasks) :if (not-in i (get state "tasks"))
           (diag "S026" f"plan task {i} missing from state" i))
     (lfor [cid ch] (sorted (.items (get state "chunks"))) m (get ch "members")
           :if (not-in m (get state "tasks"))
           (diag "S022" f"{cid} member {m} not in tasks" f"{cid} {m}"))
     (blocked-diags state) (rollup-diags state) (task-field-diags state)
     (if (is contracts None) [] (view-diags state (check-dict contracts "contracts")))))

;; ---------------------------------------------------------------- preflight

(defn preflight [plan state manifest root]
  "Boundary maturity per chunk, fixture evidence per frozen contract, then stubs; errors only when enforced."
  (check-plan plan)
  (check-dict manifest "manifest")
  (when (is state None) (return [(diag "S040" "no execution state" "state")]))
  (check-dict state "state")
  (setv sev (if (= (get-setting manifest "enforcement.mode") "enforced") "error" "warning")
        cs (get state "contracts")
        boundary (sorted (sfor c (.values plan.chunks) b c.boundary-contracts b)))
  (+ (lfor [cid c] (.items plan.chunks) b c.boundary-contracts
           :if (!= (.get (.get cs b {}) "maturity") "frozen")
           (diag "S042" f"boundary contract {b} of {cid} not frozen" f"{cid} {b}" sev))
     (lfor i (sorted cs)
           :if (and (= (get (get cs i) "maturity") "frozen")
                    (not (or (ok-evidence? state "contract" i None "fixture") (ok-evidence? state "task" i None "fixture"))))
           (diag "S043" f"frozen contract {i} has no passing fixture evidence" i sev))
     (if (get-setting manifest "stubs.enabled")
         (lfor b boundary :if (not (.get (.get cs b {}) "stub"))
               (diag "S044" f"stub for boundary contract {b} missing" b sev))
         [])))

;; ---------------------------------------------------------------- sync

(defn sync-state [state plan contracts [now None] [ready-fn None]]
  "#(state diags) after one sync event: STATE follows PLAN and the CONTRACTS view (id -> {maturity hash current})."
  (apply-event state {"kind" "sync" "contracts" contracts} plan None now ready-fn))
