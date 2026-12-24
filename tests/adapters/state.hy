(import hy
        taskdagger.store :as sto
        taskdagger.state :as st
        taskdagger.manifest :as mf
        taskdagger.expand [load-expanded]
        taskdagger.plan [derive-plan])

(setv T0 "2026-01-01T00:00:00Z")

(defn at [i] (st.add-seconds T0 i))

(defn setup [suite [retry-max None] [gates None] [mode None]]
  "#(plan model manifest) for SUITE; None plan when SUITE is None."
  (when (is suite None) (return #(None None (mf.defaults))))
  (setv m (get (load-expanded suite) 0) plan (get (derive-plan m) 0) man (mf.defaults))
  (when (is-not retry-max None) (setv (get (get man "retry") "max") retry-max))
  (when gates (setv (get man "human-gates") (lfor g gates {"pattern" g})))
  (when (is-not mode None) (setv (get (get man "enforcement") "mode") mode))
  #(plan m man))

(defn run [plan model man events]
  "#(states diags): the state after new-state and after each event, plus every diagnostic."
  (setv s (st.new-state plan model man (at 0)) states [s] diags [])
  (for [[i e] (enumerate events)]
    (setv [s found] (st.apply-event s e plan model (at (+ i 1))))
    (.append states s)
    (.extend diags found))
  #(states diags))

(defn statuses [s key field]
  (dfor [k v] (.items (get s key)) k (get v field)))

(defn state-new-summary [suite]
  (setv [plan model man] (setup suite) s (st.new-state plan model man (at 0)))
  {"schema" (get s "schema") "revision" (get s "revision")
   "tasks" (statuses s "tasks" "status") "chunks" (statuses s "chunks" "status")
   "contracts" (statuses s "contracts" "maturity")})

(defn sync-run [base suite events contracts]
  "#(state diags): state from BASE's plan, EVENTS applied to SUITE's plan, then one sync event with CONTRACTS."
  (setv [bplan bmodel man] (setup base) [plan model _] (setup suite)
        s (st.new-state bplan bmodel man (at 0)) diags [])
  (for [[i e] (enumerate events)]
    (setv [s found] (st.apply-event s e plan model (at (+ i 1))))
    (.extend diags found))
  (setv [s found] (st.sync-state s plan (dfor [k v] (.items contracts) (str k) (dict v)) (at (+ (len events) 1))))
  #(s (+ diags found)))

(defn state-run-events [suite events [retry-max None] [gates None] [base-suite None] [sync-contracts None]]
  (when (is-not base-suite None)
    (setv [s diags] (sync-run base-suite suite events (or sync-contracts {})))
    (return {"codes" (lfor d diags d.code) "tasks" (statuses s "tasks" "status")}))
  (setv [plan model man] (setup suite retry-max gates) [states diags] (run plan model man events))
  {"codes" (lfor d diags d.code) "tasks" (statuses (get states -1) "tasks" "status")})

(defn state-run-events-chunks [suite events]
  (setv [plan model man] (setup suite) [states diags] (run plan model man events))
  {"codes" (lfor d diags d.code) "chunks" (statuses (get states -1) "chunks" "status")})

(defn final [suite events]
  (setv [plan model man] (setup suite))
  (if (is plan None) [None None] (get (run plan model man events) 0)))

(defn state-newly-ready [suite events]
  (setv states (final suite events))
  (st.newly-ready (get states -2) (get states -1)))

(defn state-visible-outputs [suite events]
  (st.visible-outputs (get (final suite events) -1)))

(defn state-verify-file [suite state]
  (setv [plan model man] (setup suite))
  (st.verify-state (if (is state None) None (sto.read-state-file state)) plan))

(defn state-resume-task [suite events]
  (setv s (st.resume (get (final suite events) -1) (at 99)))
  {"attempts" (get (get (get s "tasks") "a") "attempts") "status" (get (get (get s "tasks") "a") "status")})

(defn state-reconcile [suite events live elapsed]
  (setv s (get (final suite events) -1))
  (st.reconcile s live (st.add-seconds (at (len events)) elapsed)))

(defn state-preflight [suite mode [no-state False] [raw-manifest None]]
  (setv [plan model man] (setup suite None None mode)
        s (if no-state None (st.new-state plan model man (at 0))))
  (st.preflight plan s (if (is-not raw-manifest None) raw-manifest man) "."))

(defn state-replay-same [suite events [raw None]]
  (setv [plan model man] (setup suite))
  (when (is-not raw None) (return (st.replay-events plan model raw man)))
  (setv live (get (get (run plan model man events) 0) -1)
        [again _] (st.replay-events plan model (get live "events") man (get live "created-at")))
  (if (all (gfor k ["tasks" "chunks" "contracts" "evidence"] (= (get live k) (get again k)))) "SAME" "DIFFERS"))
