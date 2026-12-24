"i-t3-exec: manifest, state, store, fixtures and archive together on real files."

(import os
        tempfile
        dataclasses [replace]
        taskdagger.expand [load-expanded]
        taskdagger.plan [derive-plan]
        taskdagger.manifest [load-manifest]
        taskdagger.state :as st
        taskdagger.store :as sto
        taskdagger.fixtures [run-contract]
        taskdagger.archive [archive-save archive-lookup default-archive])

(setv SUITE "tests/data/t3/exec/abc"
      PROOF "f-merge-layers"   ; a design contract whose real fixtures supply the evidence
      T0 "2026-01-01T00:00:00Z")

(defclass Session []
  "One tmp root: the abc model and plan, the loaded manifest, a clock, and every diagnostic seen."
  (defn __init__ [self root]
    (setv self.root root
          self.model (get (load-expanded SUITE) 0)
          self.plan (get (derive-plan self.model) 0)
          self.manifest (get (load-manifest root) 0)
          self.tick 0
          self.codes [])
    (sto.init-layout root)
    (setv self.revision (sto.save-state root (st.new-state self.plan self.model self.manifest T0) None)))
  (defn state [self] (sto.load-state self.root))
  (defn step [self event]
    "Load, apply EVENT, save with the loaded revision; the new state."
    (+= self.tick 1)
    (setv s (.state self)
          [new found] (st.apply-event s event self.plan self.model (st.add-seconds T0 self.tick)))
    (+= self.codes (lfor d found d.code))
    (setv self.revision (sto.save-state self.root new (get s "revision")))
    new))

(defn finish [session task]
  (for [k ["start" "report-done" "complete"]] (.step session {"kind" k "task" task})))

(defn proof-evidence []
  "Evidence from running the real fixtures of the proof contract."
  (run-contract (get (load-expanded "design") 0) PROOF))

(defn summary [ev]
  #((all (gfor e ev e.ok)) f"{PROOF}: {(len ev)} fixtures"))

(defn status [s key id field] (get (get (get s key) id) field))

(defn lifecycle [session]
  (finish session "a")
  {"a" (status (.state session) "tasks" "a" "status") "codes" session.codes "revision" session.revision})

(defn break [session]
  (finish session "a")
  (setv after-break (.step session {"kind" "break-contract" "contract" "a" "reason" "drift"})
        after-freeze (.step session {"kind" "freeze-contract" "contract" "a" "hash" "h"}))
  {"b-after-break" (status after-break "tasks" "b" "status") "b-after-freeze" (status after-freeze "tasks" "b" "status")})

(defn verify [session]
  (finish session "a")
  (finish session "b")
  (.step session {"kind" "freeze-contract" "contract" "b" "hash" "h"})
  (setv [ok detail] (summary (proof-evidence)))
  (for [n (range 1 8)]
    (.step session {"kind" "record-evidence" "chunk" "ch1" "check" n "ok" ok "detail" detail}))
  (setv s (.step session {"kind" "verify-chunk" "chunk" "ch1"}))
  {"ch1" (status s "chunks" "ch1" "status") "visible" (st.visible-outputs s)})

(defn archive [session]
  (finish session "a")
  (setv ev (proof-evidence) [ok detail] (summary ev) arch (default-archive session.root))
  (.step session {"kind" "record-evidence" "contract" "a" "ok" ok "detail" detail})
  ;; a has no fixtures of its own: its archive evidence is the proof run, attributed to a
  (setv items (lfor e ev (replace e :contract "a")))
  (archive-save arch session.model "a" items :now T0)
  {"verdict" (. (archive-lookup arch session.model "a") verdict)})

(setv SCENARIOS {"lifecycle" lifecycle "break" break "verify" verify "archive" archive})

(defn integration [scenario]
  (setv run (get SCENARIOS scenario))
  (with [tmp (tempfile.TemporaryDirectory)]
    (run (Session tmp))))
