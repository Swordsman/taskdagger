# Work Order: c-state

Generated: suite 63a295f467619c3b

## Contract Hash
Full: bb777dc8d27705a4181f73a0b07ba6d7dd892e107715bf5cb864ad645a7c0544
Short: bb777dc8d27705a4
Archive: not consulted; build from scratch.

## Task
- ID: `c-state`
- Kind: build
- Description: Pure execution state machine: builds state from a plan, applies events by an explicit transition table, rolls chunk status up, cascades contract breaks, and checks consistency.
- Artifacts: src/taskdagger/state.hy, tests/adapters/state.hy
- Yours to create or modify: src/taskdagger/state.hy, tests/adapters/state.hy, tests/t3/test_state.py, tests/data/t3/exec/ab, tests/data/t3/exec/nested, tests/data/t3/exec/states/manual-block.tdg, tests/data/t3/exec/states/clean.tdg, tests/data/t3/exec/states/blocked-frozen.tdg, tests/data/t3/exec/states/rollup.tdg, tests/data/t3/exec/states/orphan.tdg, tests/data/t3/exec/states/noStart.tdg
- Shared, read only (an earlier task creates them; if one is absent when you need it, report STUCK): tests/data/t3/exec/abc, tests/data/t3/plan-nested, tests/data/t3/plan-build-module
- Chunk: `c-t3-exec`

## Acceptance Criteria
Run every command from the project folder, the folder that holds design/.
1. Every fixture passes: `taskdagger --suite design contract-validate ID` reports every fixture ok for each of f-new-state, f-apply-event, f-chunk-events, f-newly-ready, f-visible-outputs, f-verify-state, f-resume, f-reconcile, f-preflight, f-replay-events.
2. The tests at tests/t3/test_state.py pass, run with the test command the Semantic Conventions give; they include every fixture above plus tests of your own.
3. You do not edit design/: `taskdagger --suite design expand --check` and `taskdagger --suite design lint` still report no errors.
4. Your code uses only the contracts listed under Dependency Contracts and Referenced Contracts, the standard library and what the Semantic Conventions allow.
5. You create or modify only the paths listed as yours under Task.

## Mode
validated: every fixture of the contracts above must pass before you report done.

## Contract
Frozen. Implement exactly these; they are the whole specification.

```lisp
(contract c-state
  :level module
  :maturity frozen
  :for (wt-state)
  :covers ("F-contracts-31" "F-contracts-32"
            "F-state-01"
            "F-state-02"
            "F-state-03"
            "F-state-04"
            "F-state-05"
            "F-state-06"
            "F-state-07"
            "F-state-08"
            "F-state-09"
            "F-state-10"
            "F-state-12"
            "F-state-13"
            "F-state-14"
            "F-state-15"
            "F-state-16"
            "F-state-17"
            "F-state-18"
            "F-state-19"
            "F-state-20"
            "F-state-22")
  :interface (interface
               :description "Pure execution state machine: builds state from a plan, applies events by an explicit transition table, rolls chunk status up, cascades contract breaks, and checks consistency."
               :signature (-> (bundle :state Dict :event Dict :plan Plan :now Str)
                            (bundle :state Dict :diagnostics DiagList))
               :invariants ("block requires the event field reason; it adds the marker \"manual\" to blocked-by and records reason in the task's error; unblock clears the marker. S020 accepts \"manual\" as a blocker." "cascade blocking (exhausted fail, break-contract) never overwrites in_progress, waiting_human or partial tasks: they keep their status and each gets an S017 warning (subject task id) so the executor decides."
                             "Event field types are checked before any change: ids are strings, window-seconds and check are ints (check 1..7), evidence-kind is a string; a wrong type is S014 and the state is unchanged."
                             "The sync event (field contracts, the contract view id -> {maturity hash current}) runs sync-state(state, plan, contracts, now), which makes state follow the plan and the contract view: plan tasks missing from state are added pending; state tasks absent from the plan are removed when pending, ready or blocked, otherwise kept with an S027 warning; chunks are added, removed and their members, children, boundary and pool rewritten from the plan; contracts{id} maturity and hash are set from the contracts view (id -> {maturity hash}); a frozen contract whose current hash differs from its freeze hash is set broken with broken-reason \"edited after freeze\" and cascades; then roll-up and recompute; the sync event is appended like any other. f-apply-event fixtures with :base-suite build the state from that suite's plan and apply events to the plan of :suite, ending with a sync event carrying :sync-contracts (a view entry with :current unlike :hash means edited after freeze). Run state never invents maturity."
                             "record-evidence takes task or chunk or contract, check (int 1..7 or nil), evidence-kind, ok, detail; report-done with an evidence field appends that evidence item for the task in the same event and refuses ok false (S018, state unchanged)."
                             "New codes: S017 cascade skipped an active task (warning), S018 report-done with failing evidence, S027 state task no longer in the plan (warning), S028 contract maturity in state differs from the contract view (verify-state, given the view)."
                             "State is a dict of plain data (to-data renders it; c-store writes it as one run-state form): schema 3, revision int (0 when new; c-store owns increments), created-at, updated-at, policy{readiness chunk-gate mode start-on-observed retry-max backoff-seconds drift-policy gated: sorted task ids}, halted bool, tasks{id->{status attempts started-at completed-at eligible-at error reported bool provenance blocked-by: sorted ids partial-artifacts approved bool dispatch{worker dispatched-at window-seconds last-signal}|null}}, chunks{id->{status members children parent boundary pool started-at verified-at held bool evidence: ids}}, contracts{id->{maturity stub observed-at provenance hash broken-reason}}, evidence[{id ev-N, task|chunk|contract, check int|null, kind (from the record-evidence event field evidence-kind, default fixture), ok, detail, at}], events[{seq at kind ...event fields}], metrics{by-status counts, attempts, failures, verified-pools, unverified-pools}."
                             "Task states: pending ready in_progress completed failed blocked skipped waiting_human partial. Transitions (event: from -> to): start ready|partial -> in_progress; report-done in_progress -> in_progress (sets reported); dispatch ready -> ready, sets dispatch{worker dispatched-at=now window-seconds last-signal=now}; complete in_progress -> completed only when reported; fail in_progress -> ready while attempts < retry-max, else failed; partial in_progress -> partial; skip pending|ready|blocked|waiting_human|failed|partial -> skipped; retry failed -> ready; block pending|ready -> blocked; unblock blocked -> pending; waiting-human ready -> waiting_human; human-approve waiting_human -> ready. resume and complete clear dispatch. Recompute moves pending -> ready via ready-fn after every event. Any other move is S001 and leaves the state unchanged."
                             "complete records provenance from the event: worker-reported (default), executor-verified (needs an ok evidence item for the task, else S009) or executor-authored. A task is never completed unreported (S005)."
                             "fail increments attempts and sets eligible-at = now + backoff-seconds * 2^(attempts-1) (advisory for dispatchers; start does not check it); at attempts = retry-max the task fails (S011 warning, assess its contract) and every transitive dependent not completed or skipped becomes blocked with the failed id in blocked-by. retry, skip or completion of a blocker removes it from every blocked-by; a task whose blocked-by empties becomes pending, then recompute."
                             "start of a gated task that is not approved is S008; waiting-human then human-approve sets approved."
                             "break-contract sets maturity broken; every task requiring it and not completed or skipped becomes blocked by the contract id; a chunk whose child chunk's boundary contract broke becomes blocked; drift-policy halt sets halted. freeze-contract (provisional|broken|observed -> frozen, records hash; an already frozen contract is S016 and leaves the state unchanged) removes the id from every blocked-by and recomputes; a blocked chunk returns to building or pending by roll-up."
                             "Chunk states: pending building verifying verified failed blocked. Roll-up after every event: pending -> building when any member left pending/ready or any child chunk left pending (a chunk with only sub-chunks builds through them); building -> verifying when every member is completed or skipped and every child chunk is verified; a member failed -> failed. verified only by verify-chunk; fail-chunk verifying -> failed; restart-chunk failed -> building, clears its evidence and sets held; roll-up leaves a held chunk building, not moving it to verifying, until after a later event that changes a member's status or records evidence for that chunk, which clears held. Illegal chunk moves are S012."
                             "verify-chunk needs status verifying (else S012), every boundary contract frozen (else S007, one per contract, by contract id) and an ok evidence item for that chunk for each check 1..7 (member suites, internal composition, boundary fixtures vs real, interaction, semantic alignment, metric, no undeclared boundaries; else one S006 naming the missing checks, emitted after the S007s); a chunk with pool ui also needs ok evidence of kind screenshot (else S013). Only then verified, and its outputs become visible (visible-outputs)."
                             "new-state fills policy from the manifest with c-manifest get-setting: readiness, enforcement.chunk-gate, enforcement.mode, enforcement.start-on-observed, retry.max, retry.backoff-seconds, enforcement.drift-policy, and gated = human-gates over the plan's task ids. Every contract starts with stub false."
                             "Readiness is recomputed through the injected ready-fn(plan, state) -> list of task ids (default c-readiness ready-tasks), which reads only task status, contract maturity and stub, chunk status and policy."
                             "record-stub sets contracts[id].stub = true for a frozen contract; a contract not frozen is S015 and leaves the state unchanged."
                             "record-evidence appends an evidence item; it never changes a status. note appends an event with its timestamp; notes never overwrite."
                             "apply-event never mutates its input state or the plan; the plan is immutable and never stored in state; events append in order with seq."
                             "Diagnostic codes: S001 illegal task transition, S002 unknown task, S003 unknown chunk, S004 unknown contract, S005 complete without report-done, S006 chunk verification evidence missing, S007 boundary contract not frozen at verify, S008 start of an unapproved gated task, S009 executor-verified without evidence, S010 unknown event kind, S011 retries exhausted (warning), S012 illegal chunk transition, S013 ui pool without screenshot evidence, S014 event missing a required field, S015 record-stub on a contract that is not frozen, S016 freeze-contract on a contract already frozen. verify-state: S020 blocked with no broken contract or failed task in blocked-by, S021 chunk status disagrees with roll-up, S022 chunk member not in tasks, S023 in_progress without started-at, S024 completed without provenance, S025 schema version not 3, S026 plan task missing from state. reconcile: S030 in_progress task with now - dispatched-at > window-seconds and worker not in live-workers (warning). preflight: S040 no state, S042 boundary contract not frozen, S043 frozen contract without passing fixture evidence, S044 stub missing while stubs enabled; S042-S044 are errors in enforced mode and warnings otherwise.")
               :side-effects (none))
  :hierarchy (contains f-new-state
               f-apply-event
               f-chunk-events
               f-newly-ready
               f-visible-outputs
               f-verify-state
               f-resume
               f-reconcile
               f-preflight
               f-replay-events)
  :task (task
          :kind build
          :test-path "tests/t3/test_state.py"
          :artifacts ("src/taskdagger/state.hy" "tests/adapters/state.hy")))
(contract f-new-state
  :level function
  :maturity frozen
  :interface (interface
               :signature "new-state(plan: Plan, model: Model, manifest: dict|None = None, now: str = utc-now(), ready-fn = ready-tasks (called as ready-fn(plan, state))) -> dict"
               :side-effects (none)
               :entry "tests.adapters.state:state-new-summary")
  :fixtures ((fixture "abc initial" :input (:suite "tests/data/t3/exec/abc") :expected-output (:chunks (:ch1 "pending" :ch2 "pending") :contracts (:a "frozen" :b "provisional" :c "provisional") :revision 0 :schema 3 :tasks (:a "ready" :b "pending" :c "pending")) :notes "adapter returns schema, revision and the status or maturity of each task, chunk and contract") (fixture "plan required"
                                                                                                                                                                                                                                                                                                                                                                                :input (:suite nil)
                                                                                                                                                                                                                                                                                                                                                                                :expected-error TypeError
                                                                                                                                                                                                                                                                                                                                                                                :notes "adapter calls new-state with plan None")))
(contract f-apply-event
  :level function
  :maturity frozen
  :interface (interface
               :signature "apply-event(state: dict, event: dict, plan: Plan, model: Model, now: str = utc-now(), ready-fn = ready-tasks (called as ready-fn(plan, state))) -> tuple[dict, list[Diagnostic]]"
               :side-effects (none)
               :entry "tests.adapters.state:state-run-events")
  :fixtures ((fixture "sync adds a new plan task" :input (:base-suite "tests/data/t3/exec/ab" :suite "tests/data/t3/exec/abc" :events () :sync-contracts (:a (:maturity "frozen" :hash "h"))) :expected-output (:codes () :tasks (:a "ready" :b "pending" :c "pending")) :notes "ab: abc without contract c and module ch2; state built from ab, then a sync event against abc with :sync-contracts as its contracts field") (fixture "sync keeps an active task"
                                                                                                                                                                                                                                                                                                                                                                                                                               :input (:base-suite "tests/data/t3/exec/abc"
                                                                                                                                                                                                                                                                                                                                                                                                                                        :suite "tests/data/t3/exec/ab"
                                                                                                                                                                                                                                                                                                                                                                                                                                        :events ((:kind "start" :task "a"))
                                                                                                                                                                                                                                                                                                                                                                                                                                        :sync-contracts (:a (:maturity "frozen"
                                                                                                                                                                                                                                                                                                                                                                                                                                                              :hash "h")))
                                                                                                                                                                                                                                                                                                                                                                                                                               :expected-output (:codes ()
                                                                                                                                                                                                                                                                                                                                                                                                                                                  :tasks (:a "in_progress"
                                                                                                                                                                                                                                                                                                                                                                                                                                                           :b "pending")))
              (fixture "sync breaks an edited frozen contract"
                :input (:base-suite "tests/data/t3/exec/abc"
                         :suite "tests/data/t3/exec/abc"
                         :events ()
                         :sync-contracts (:a (:maturity "frozen" :hash "h" :current "h2")))
                :expected-output (:codes () :tasks (:a "blocked" :b "pending" :c "pending")))
              (fixture "legal lifecycle"
                :input (:suite "tests/data/t3/exec/abc"
                         :events ((:kind "start" :task "a") (:kind "report-done" :task "a")
                                   (:kind "complete" :task "a")))
                :expected-output (:codes () :tasks (:a "completed" :b "ready" :c "pending"))
                :notes "adapter returns the codes of all diagnostics in order and every task status")
              (fixture "start pending task (BG-001)"
                :input (:suite "tests/data/t3/exec/abc" :events ((:kind "start" :task "c")))
                :expected-output (:codes ("S001") :tasks (:a "ready" :b "pending" :c "pending")))
              (fixture "complete twice without start (BG-002)"
                :input (:suite "tests/data/t3/exec/abc"
                         :events ((:kind "complete" :task "a") (:kind "complete" :task "a")))
                :expected-output (:codes ("S001" "S001")
                                   :tasks (:a "ready" :b "pending" :c "pending")))
              (fixture "complete unreported"
                :input (:suite "tests/data/t3/exec/abc"
                         :events ((:kind "start" :task "a") (:kind "complete" :task "a")))
                :expected-output (:codes ("S005")
                                   :tasks (:a "in_progress" :b "pending" :c "pending")))
              (fixture "fail never-started task (BG-004)"
                :input (:suite "tests/data/t3/exec/abc"
                         :events ((:kind "fail" :task "a" :error "x")))
                :expected-output (:codes ("S001") :tasks (:a "ready" :b "pending" :c "pending")))
              (fixture "skip validates status (BG-005)"
                :input (:suite "tests/data/t3/exec/abc"
                         :events ((:kind "start" :task "a") (:kind "report-done" :task "a")
                                   (:kind "complete" :task "a")
                                   (:kind "skip" :task "a")
                                   (:kind "skip" :task "c")))
                :expected-output (:codes ("S001") :tasks (:a "completed" :b "ready" :c "skipped")))
              (fixture "retries exhausted then recovered (BG-019)"
                :input (:suite "tests/data/t3/exec/abc"
                         :retry-max 2
                         :events ((:kind "start" :task "a") (:kind "fail" :task "a" :error "x")
                                   (:kind "start" :task "a")
                                   (:kind "fail" :task "a" :error "y")
                                   (:kind "retry" :task "a")))
                :expected-output (:codes ("S011") :tasks (:a "ready" :b "pending" :c "pending")))
              (fixture "exhausted blocks dependents"
                :input (:suite "tests/data/t3/exec/abc"
                         :retry-max 1
                         :events ((:kind "start" :task "a") (:kind "fail" :task "a" :error "x")))
                :expected-output (:codes ("S011") :tasks (:a "failed" :b "blocked" :c "blocked")))
              (fixture "partial then resume work"
                :input (:suite "tests/data/t3/exec/abc"
                         :events ((:kind "start" :task "a") (:kind "partial"
                                                              :task "a"
                                                              :artifacts ("x.py"))
                                   (:kind "start" :task "a")))
                :expected-output (:codes () :tasks (:a "in_progress" :b "pending" :c "pending")))
              (fixture "break and refreeze"
                :input (:suite "tests/data/t3/exec/abc"
                         :events ((:kind "start" :task "a") (:kind "report-done" :task "a")
                                   (:kind "complete" :task "a")
                                   (:kind "break-contract" :contract "a" :reason "drift")))
                :expected-output (:codes () :tasks (:a "completed" :b "blocked" :c "pending")))
              (fixture "refreeze unblocks"
                :input (:suite "tests/data/t3/exec/abc"
                         :events ((:kind "start" :task "a") (:kind "report-done" :task "a")
                                   (:kind "complete" :task "a")
                                   (:kind "break-contract" :contract "a" :reason "drift")
                                   (:kind "freeze-contract" :contract "a" :hash "h")))
                :expected-output (:codes () :tasks (:a "completed" :b "ready" :c "pending")))
              (fixture "human gate"
                :input (:suite "tests/data/t3/exec/abc"
                         :gates ("a")
                         :events ((:kind "start" :task "a") (:kind "waiting-human" :task "a")
                                   (:kind "human-approve" :task "a")
                                   (:kind "start" :task "a")))
                :expected-output (:codes ("S008")
                                   :tasks (:a "in_progress" :b "pending" :c "pending")))
              (fixture "executor-verified needs evidence"
                :input (:suite "tests/data/t3/exec/abc"
                         :events ((:kind "start" :task "a") (:kind "report-done" :task "a")
                                   (:kind "complete" :task "a" :provenance "executor-verified")))
                :expected-output (:codes ("S009")
                                   :tasks (:a "in_progress" :b "pending" :c "pending")))
              (fixture "unknown task and kind"
                :input (:suite "tests/data/t3/exec/abc"
                         :events ((:kind "start" :task "zz") (:kind "explode" :task "a")))
                :expected-output (:codes ("S002" "S010")
                                   :tasks (:a "ready" :b "pending" :c "pending")))
              (fixture "record-stub needs frozen"
                :input (:suite "tests/data/t3/exec/abc"
                         :events ((:kind "record-stub" :contract "a") (:kind "record-stub"
                                                                        :contract "b")))
                :expected-output (:codes ("S015") :tasks (:a "ready" :b "pending" :c "pending"))
                :notes "a is frozen, so its stub flag is set; b is provisional")
              (fixture "freeze already frozen"
                :input (:suite "tests/data/t3/exec/abc"
                         :events ((:kind "freeze-contract" :contract "a" :hash "h")))
                :expected-output (:codes ("S016") :tasks (:a "ready" :b "pending" :c "pending"))
                :notes "a starts frozen")
              (fixture "event must be a dict"
                :input (:suite "tests/data/t3/exec/abc" :events ("start"))
                :expected-error TypeError)))
(contract f-chunk-events
  :level function
  :maturity frozen
  :interface (interface
               :signature "apply-event as above, observed through chunk statuses"
               :side-effects (none)
               :entry "tests.adapters.state:state-run-events-chunks")
  :fixtures ((fixture "roll-up to verifying" :input (:suite "tests/data/t3/exec/abc" :events ((:kind "start" :task "a") (:kind "report-done" :task "a") (:kind "complete" :task "a") (:kind "start" :task "b") (:kind "report-done" :task "b") (:kind "complete" :task "b"))) :expected-output (:chunks (:ch1 "verifying" :ch2 "pending") :codes ()) :notes "adapter returns diagnostics codes and every chunk status") (fixture "verify without evidence (BG-010)"
                                                                                                                                                                                                                                                                                                                                                                                                                          :input (:suite "tests/data/t3/exec/abc"
                                                                                                                                                                                                                                                                                                                                                                                                                                   :events ((:kind "start" :task "a") (:kind "report-done"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                        :task "a")
                                                                                                                                                                                                                                                                                                                                                                                                                                             (:kind "complete"
                                                                                                                                                                                                                                                                                                                                                                                                                                               :task "a")
                                                                                                                                                                                                                                                                                                                                                                                                                                             (:kind "start"
                                                                                                                                                                                                                                                                                                                                                                                                                                               :task "b")
                                                                                                                                                                                                                                                                                                                                                                                                                                             (:kind "report-done"
                                                                                                                                                                                                                                                                                                                                                                                                                                               :task "b")
                                                                                                                                                                                                                                                                                                                                                                                                                                             (:kind "complete"
                                                                                                                                                                                                                                                                                                                                                                                                                                               :task "b")
                                                                                                                                                                                                                                                                                                                                                                                                                                             (:kind "verify-chunk"
                                                                                                                                                                                                                                                                                                                                                                                                                                               :chunk "ch1")))
                                                                                                                                                                                                                                                                                                                                                                                                                          :expected-output (:chunks (:ch1 "verifying"
                                                                                                                                                                                                                                                                                                                                                                                                                                                      :ch2 "pending")
                                                                                                                                                                                                                                                                                                                                                                                                                                             :codes ("S007" "S006")))
              (fixture "verify from evidence"
                :input (:suite "tests/data/t3/exec/abc"
                         :events ((:kind "start" :task "a") (:kind "report-done" :task "a")
                                   (:kind "complete" :task "a")
                                   (:kind "start" :task "b")
                                   (:kind "report-done" :task "b")
                                   (:kind "complete" :task "b")
                                   (:kind "freeze-contract" :contract "b" :hash "h")
                                   (:kind "record-evidence"
                                     :chunk "ch1"
                                     :check 1
                                     :ok true
                                     :detail "d")
                                   (:kind "record-evidence"
                                     :chunk "ch1"
                                     :check 2
                                     :ok true
                                     :detail "d")
                                   (:kind "record-evidence"
                                     :chunk "ch1"
                                     :check 3
                                     :ok true
                                     :detail "d")
                                   (:kind "record-evidence"
                                     :chunk "ch1"
                                     :check 4
                                     :ok true
                                     :detail "d")
                                   (:kind "record-evidence"
                                     :chunk "ch1"
                                     :check 5
                                     :ok true
                                     :detail "d")
                                   (:kind "record-evidence"
                                     :chunk "ch1"
                                     :check 6
                                     :ok true
                                     :detail "d")
                                   (:kind "record-evidence"
                                     :chunk "ch1"
                                     :check 7
                                     :ok true
                                     :detail "d")
                                   (:kind "verify-chunk" :chunk "ch1")))
                :expected-output (:chunks (:ch1 "verified" :ch2 "pending") :codes ()))
              (fixture "fail and restart chunk"
                :input (:suite "tests/data/t3/exec/abc"
                         :events ((:kind "start" :task "a") (:kind "report-done" :task "a")
                                   (:kind "complete" :task "a")
                                   (:kind "start" :task "b")
                                   (:kind "report-done" :task "b")
                                   (:kind "complete" :task "b")
                                   (:kind "fail-chunk" :chunk "ch1" :reason "r")
                                   (:kind "restart-chunk" :chunk "ch1")
                                   (:kind "restart-chunk" :chunk "ch1")))
                :expected-output (:chunks (:ch1 "building" :ch2 "pending") :codes ("S012")))
              (fixture "parent waits for child verified"
                :input (:suite "tests/data/t3/exec/nested"
                         :events ((:kind "start" :task "x") (:kind "report-done" :task "x")
                                   (:kind "complete" :task "x")
                                   (:kind "start" :task "y")
                                   (:kind "report-done" :task "y")
                                   (:kind "complete" :task "y")))
                :expected-output (:chunks (:inner "verifying" :outer "building") :codes ()))
              (fixture "parent with only sub-chunks builds"
                :input (:suite "tests/data/t3/plan-nested" :events ((:kind "start" :task "f-a")))
                :expected-output (:chunks (:c-m1 "building" :c-s1 "building" :c-s2 "pending")
                                   :codes ())
                :notes "c-m1 has no direct members, only sub-chunks c-s1 and c-s2 (dc-fix6-b)")
              (fixture "tier holding a build module verifies"
                :input (:suite "tests/data/t3/plan-build-module"
                         :events ((:kind "start" :task "c-b") (:kind "report-done" :task "c-b")
                                   (:kind "complete" :task "c-b")
                                   (:kind "record-evidence"
                                     :chunk "c-m1"
                                     :check 1
                                     :ok true
                                     :detail "d")
                                   (:kind "record-evidence"
                                     :chunk "c-m1"
                                     :check 2
                                     :ok true
                                     :detail "d")
                                   (:kind "record-evidence"
                                     :chunk "c-m1"
                                     :check 3
                                     :ok true
                                     :detail "d")
                                   (:kind "record-evidence"
                                     :chunk "c-m1"
                                     :check 4
                                     :ok true
                                     :detail "d")
                                   (:kind "record-evidence"
                                     :chunk "c-m1"
                                     :check 5
                                     :ok true
                                     :detail "d")
                                   (:kind "record-evidence"
                                     :chunk "c-m1"
                                     :check 6
                                     :ok true
                                     :detail "d")
                                   (:kind "record-evidence"
                                     :chunk "c-m1"
                                     :check 7
                                     :ok true
                                     :detail "d")
                                   (:kind "verify-chunk" :chunk "c-m1")))
                :expected-output (:chunks (:c-m1 "verified") :codes ())
                :notes "the build module c-b is a member task of tier c-m1, not an empty sub-chunk, so the whole tier reaches verifying and then verified (dc-fix6-b)")
              (fixture "parent blocked on child boundary break"
                :input (:suite "tests/data/t3/exec/nested"
                         :events ((:kind "break-contract" :contract "x" :reason "r")))
                :expected-output (:chunks (:inner "pending" :outer "blocked") :codes ()))
              (fixture "unknown chunk"
                :input (:suite "tests/data/t3/exec/abc"
                         :events ((:kind "verify-chunk" :chunk "zz")))
                :expected-output (:chunks (:ch1 "pending" :ch2 "pending") :codes ("S003")))
              (fixture "missing field"
                :input (:suite "tests/data/t3/exec/abc" :events ((:kind "verify-chunk")))
                :expected-output (:chunks (:ch1 "pending" :ch2 "pending") :codes ("S014")))
              (fixture "events must be dicts"
                :input (:suite "tests/data/t3/exec/abc" :events (7))
                :expected-error TypeError)))
(contract f-newly-ready
  :level function
  :maturity frozen
  :interface (interface
               :signature "newly-ready(before: dict, after: dict) -> list[str], sorted ids ready in after and not ready in before (BG-003)"
               :side-effects (none)
               :entry "tests.adapters.state:state-newly-ready")
  :fixtures ((fixture "only new ones" :input (:suite "tests/data/t3/exec/abc" :events ((:kind "start" :task "a") (:kind "report-done" :task "a") (:kind "complete" :task "a"))) :expected-output ("b") :notes "adapter compares the state before and after the last event") (fixture "states must be dicts"
                                                                                                                                                                                                                                                                              :input (:suite nil
                                                                                                                                                                                                                                                                                       :events ())
                                                                                                                                                                                                                                                                              :expected-error TypeError
                                                                                                                                                                                                                                                                              :notes "adapter passes None for both states")))
(contract f-visible-outputs
  :level function
  :maturity frozen
  :interface (interface
               :signature "visible-outputs(state: dict) -> list[str], sorted task ids whose chunk is verified (or that have no chunk) and that are completed"
               :side-effects (none)
               :entry "tests.adapters.state:state-visible-outputs")
  :fixtures ((fixture "hidden until chunk verified" :input (:suite "tests/data/t3/exec/abc" :events ((:kind "start" :task "a") (:kind "report-done" :task "a") (:kind "complete" :task "a"))) :expected-output ()) (fixture "state must be a dict"
                                                                                                                                                                                                                     :input (:suite nil
                                                                                                                                                                                                                              :events ())
                                                                                                                                                                                                                     :expected-error TypeError)))
(contract f-verify-state
  :level function
  :maturity frozen
  :interface (interface
               :signature "verify-state(state: dict, plan: Plan) -> list[Diagnostic]"
               :side-effects (none)
               :entry "tests.adapters.state:state-verify-file")
  :fixtures ((fixture "manual block is consistent" :input (:suite "tests/data/t3/exec/abc" :state "tests/data/t3/exec/states/manual-block.tdg") :expected-output () :notes "manual-block.tdg: b blocked by (\"manual\") after a block event with reason") (fixture "consistent"
                                                                                                                                                                                                                                                            :input (:suite "tests/data/t3/exec/abc"
                                                                                                                                                                                                                                                                     :state "tests/data/t3/exec/states/clean.tdg")
                                                                                                                                                                                                                                                            :expected-output ()
                                                                                                                                                                                                                                                            :notes "each state file is a valid abc state with one defect: clean.tdg is apply-event output after start, report-done, complete of a; blocked-frozen.tdg has b blocked by (\"a\") with a frozen and completed; rollup.tdg has ch1 verified while b is pending; orphan.tdg lists member zz in ch1; noStart.tdg has a in_progress with started-at null")
              (fixture "blocked on frozen"
                :input (:suite "tests/data/t3/exec/abc"
                         :state "tests/data/t3/exec/states/blocked-frozen.tdg")
                :expected-output ((Diagnostic :code "S020" :severity error :subject "b")))
              (fixture "rollup mismatch"
                :input (:suite "tests/data/t3/exec/abc"
                         :state "tests/data/t3/exec/states/rollup.tdg")
                :expected-output ((Diagnostic :code "S021" :severity error :subject "ch1")))
              (fixture "orphan member"
                :input (:suite "tests/data/t3/exec/abc"
                         :state "tests/data/t3/exec/states/orphan.tdg")
                :expected-output ((Diagnostic :code "S022" :severity error :subject "ch1 zz")))
              (fixture "in progress without start"
                :input (:suite "tests/data/t3/exec/abc"
                         :state "tests/data/t3/exec/states/noStart.tdg")
                :expected-output ((Diagnostic :code "S023" :severity error :subject "a")))
              (fixture "state must be a dict"
                :input (:suite "tests/data/t3/exec/abc" :state nil)
                :expected-error TypeError)))
(contract f-resume
  :level function
  :maturity frozen
  :interface (interface
               :signature "resume(state: dict, now: str = utc-now()) -> dict; every in_progress task becomes ready, attempts unchanged, dispatch cleared, one resume event appended"
               :side-effects (none)
               :entry "tests.adapters.state:state-resume-task")
  :fixtures ((fixture "in progress reset" :input (:suite "tests/data/t3/exec/abc" :events ((:kind "start" :task "a"))) :expected-output (:attempts 0 :status "ready") :notes "adapter resumes after the events and returns task a's attempts and status") (fixture "state must be a dict"
                                                                                                                                                                                                                                                            :input (:suite nil
                                                                                                                                                                                                                                                                     :events ())
                                                                                                                                                                                                                                                            :expected-error TypeError)))
(contract f-reconcile
  :level function
  :maturity frozen
  :interface (interface
               :signature "reconcile(state: dict, live-workers: list[str], now: str) -> list[Diagnostic]"
               :side-effects (none)
               :entry "tests.adapters.state:state-reconcile")
  :fixtures ((fixture "overdue worker" :input (:suite "tests/data/t3/exec/abc" :events ((:kind "dispatch" :task "a" :worker "w1" :window-seconds 60) (:kind "start" :task "a")) :live () :elapsed 120) :expected-output ((Diagnostic :code "S030" :severity warning :subject "a")) :notes "adapter calls reconcile with now = the last event time plus :elapsed seconds") (fixture "live worker"
                                                                                                                                                                                                                                                                                                                                                                            :input (:suite "tests/data/t3/exec/abc"
                                                                                                                                                                                                                                                                                                                                                                                     :events ((:kind "dispatch" :task "a" :worker "w1" :window-seconds 60) (:kind "start"
                                                                                                                                                                                                                                                                                                                                                                                                                                                             :task "a"))
                                                                                                                                                                                                                                                                                                                                                                                     :live ("w1")
                                                                                                                                                                                                                                                                                                                                                                                     :elapsed 120)
                                                                                                                                                                                                                                                                                                                                                                            :expected-output ())
              (fixture "within window"
                :input (:suite "tests/data/t3/exec/abc"
                         :events ((:kind "dispatch" :task "a" :worker "w1" :window-seconds 60) (:kind "start"
                                                                                                 :task "a"))
                         :live ()
                         :elapsed 30)
                :expected-output ())
              (fixture "live must be a list"
                :input (:suite "tests/data/t3/exec/abc" :events () :live "w1" :elapsed 0)
                :expected-error TypeError)))
(contract f-preflight
  :level function
  :maturity frozen
  :interface (interface
               :signature "preflight(plan: Plan, state: dict|None, manifest: dict, root: str) -> list[Diagnostic]; boundary checks per chunk in plan order, then fixture evidence per contract in id order, then stubs; state None gives exactly one S040 (subject \"state\") and no other check"
               :side-effects (reads-files)
               :entry "tests.adapters.state:state-preflight")
  :fixtures ((fixture "enforced blocks" :input (:suite "tests/data/t3/exec/abc" :mode "enforced") :expected-output ((Diagnostic :code "S042" :severity error :subject "ch1 b") (Diagnostic :code "S043" :severity error :subject "a")) :notes "adapter uses new-state output and defaults() with enforcement mode :mode") (fixture "spec-only warns"
                                                                                                                                                                                                                                                                                                                            :input (:suite "tests/data/t3/exec/abc"
                                                                                                                                                                                                                                                                                                                                     :mode "spec-only")
                                                                                                                                                                                                                                                                                                                            :expected-output ((Diagnostic :code "S042" :severity warning :subject "ch1 b") (Diagnostic
                                                                                                                                                                                                                                                                                                                                                                                                             :code "S043"
                                                                                                                                                                                                                                                                                                                                                                                                             :severity warning
                                                                                                                                                                                                                                                                                                                                                                                                             :subject "a")))
              (fixture "no state"
                :input (:suite "tests/data/t3/exec/abc" :mode "enforced" :no-state true)
                :expected-output ((Diagnostic :code "S040" :severity error :subject "state")))
              (fixture "manifest must be a dict"
                :input (:suite "tests/data/t3/exec/abc" :mode nil :raw-manifest 1)
                :expected-error TypeError)))
(contract f-replay-events
  :level function
  :maturity frozen
  :interface (interface
               :signature "replay-events(plan: Plan, model: Model, events: list[dict], manifest: dict|None = None, created-at: str) -> tuple[dict, list[Diagnostic]]; equals folding apply-event over new-state, each event applied at its recorded at"
               :side-effects (none)
               :entry "tests.adapters.state:state-replay-same")
  :fixtures ((fixture "reconstruct equals live" :input (:suite "tests/data/t3/exec/abc" :events ((:kind "start" :task "a") (:kind "report-done" :task "a") (:kind "complete" :task "a"))) :expected-output "SAME" :notes "adapter replays the events log of the live state and returns SAME when the tasks, chunks, contracts and evidence equal the live state's, else DIFFERS") (fixture "events must be a list"
                                                                                                                                                                                                                                                                                                                                                                                    :input (:suite "tests/data/t3/exec/abc"
                                                                                                                                                                                                                                                                                                                                                                                             :events nil
                                                                                                                                                                                                                                                                                                                                                                                             :raw 3)
                                                                                                                                                                                                                                                                                                                                                                                    :expected-error TypeError)))
```

## Dependency Contracts
- `c-manifest`: provider task `c-manifest`, status frozen
  - artifacts: src/taskdagger/manifest.hy, tests/adapters/manifest.hy
  - signature: (-> (bundle :root Str :profile StrOrNil :cli Dict) (bundle :manifest Dict :diagnostics DiagList))
  - `f-defaults`: defaults() -> Manifest (a fresh dict each call); entry tests.adapters.manifest:manifest-defaults-pick
  - `f-get-setting`: get-setting(manifest: dict, key: str) -> value at the dotted key path; KeyError for an unknown key; entry tests.adapters.manifest:manifest-get-setting
  - `f-records-path`: records-path(root: str, value: str) -> str, ROOT-relative; entry taskdagger.manifest:records-path
  - `f-merge-layers`: merge-layers(layers: list[dict]) -> dict; never mutates its inputs; entry taskdagger.manifest:merge-layers
  - `f-load-manifest`: load-manifest(root: str, profile: str|None = None, cli: dict|None = None) -> tuple[Manifest, list[Diagnostic]]; entry tests.adapters.manifest:manifest-load-retry
  - `f-validate-manifest`: validate-manifest(manifest: dict) -> list[Diagnostic]; entry tests.adapters.manifest:manifest-validate-over-defaults
  - `f-task-settings`: task-settings(manifest: dict, task-id: str, cli: dict|None = None) -> dict, after matching task-overrides in order and then cli. Keys: readiness <- readiness, retry-max <- retry.max, wash <- wash.worker, drone <- false unless overridden, drone-provider <- drone.default-provider, drone-max-rounds <- that provider's max-rounds or nil, mode <- enforcement.per-contract[id] else enforcement.mode; task-overrides :settings use these same flat keys.; entry tests.adapters.manifest:manifest-task-settings
  - `f-human-gates`: human-gates(manifest: dict, task-ids: list[str]) -> list[str], sorted ids matching any gate pattern; entry tests.adapters.manifest:manifest-human-gates
  - `f-check-file-index`: check-file-index(manifest: dict, root: str) -> list[Diagnostic]; () when file-index is disabled; entry tests.adapters.manifest:manifest-file-index
- `c-plan`: provider task `c-plan`, status frozen
  - artifacts: src/taskdagger/plan.hy, tests/adapters/plan.hy
  - signature: Plan(project: str, tasks: dict id->Task, edges: tuple[Edge], chunks: dict id->Chunk, tiers: tuple[str], gates: tuple[GateRecord], deferred: tuple[str]) frozen; Edge(src: str, dst: str, kind: 'order'|'bind'|'contract') frozen, dst depends on src; Task(id, kind, test-path, artifacts: tuple[str], deps: tuple[str], requires: tuple[str], chunk: str|None, pool: str|None, tier: str|None, readiness: 'parallel'|'sequential'|'hybrid'|None, phase: str|None, effort: int|None, shared-resources: tuple[str], human-gate: bool, drone: bool, wash: bool) frozen; Chunk(id, members: tuple[str], children: tuple[str], boundary-contracts: tuple[str], internal-contracts: tuple[str], parent: str|None, pool: str|None, verification-task: str|None, quality-metric: int) frozen; GateRecord(at: str, condition: str, branch: bool) frozen
  - `f-derive-plan`: derive-plan(model: Model, project-id: str|None = None, manifest: dict|None = None) -> tuple[Plan, list[Diagnostic]]; entry tests.adapters.plan:plan-summary
  - `f-plan-critical-path`: critical-path(plan: Plan) -> tuple[list[str], int]: task ids on the heaviest path and its total effort; entry tests.adapters.plan:plan-critical-path
  - `f-plan-to-data`: plan-to-data(plan: Plan) -> Node; entry tests.adapters.plan:plan-data-head
- `c-plan-check`: provider task `c-plan-check`, status frozen
  - artifacts: src/taskdagger/plan_check.hy, tests/adapters/plan_check.hy
  - signature: check-plan(model: Model, plan: Plan, manifest: Manifest|None = None) -> list[Diagnostic] sorted by sort-diags
  - `f-check-plan`: check-plan(model: Model, plan: Plan, manifest: Manifest|None = None) -> list[Diagnostic]; entry tests.adapters.plan_check:check-plan-codes
- `c-readiness`: provider task `c-readiness`, status frozen
  - artifacts: src/taskdagger/readiness.hy, tests/adapters/readiness.hy
  - signature: ready-tasks(plan: Plan, state: dict) -> list[str] in topological order, ties by id
  - `f-ready-tasks`: ready-tasks(plan: Plan, state: dict) -> list[str]; entry tests.adapters.readiness:ready-from-lists
- `c-seams`: provider task `c-seams`, status frozen
  - artifacts: src/taskdagger/seams.hy, tests/adapters/seams.hy
  - signature: suggest-chunks(plan: Plan, threshold: int = 50) -> list[Proposal]; Proposal(chunk: str, metric: int, groups: tuple[tuple[str]]) frozen
  - `f-suggest-chunks`: suggest-chunks(plan: Plan, threshold: int = 50) -> list[Proposal]; entry tests.adapters.seams:seams-of
- `i-t3-plan`: provider task `i-t3-plan`, status frozen
  - artifacts: tests/t3/test_plan_integration.py, tests/adapters/t3_plan.hy
  - signature: (no signature)

## Referenced Contracts
### c-expand

- Owner: `c-expand`, artifacts src/taskdagger/expand.hy, tests/adapters/expand.hy
- Signature: (-> (bundle :model Model) (bundle :expansion Expansion :diagnostics DiagList))
- Invariant: collect-macros(model) -> (MacroTable, diagnostics): every (macro ...) form reached from the root, in load order. X004 duplicate macro name (subject = name; the later one dropped); X003 a macro takes a base head.
- Invariant: expand-tree(model, macros, generators=()) -> Expansion(forms: tuple of (id, Node), outputs: dict path -> str, diagnostics): each reached form is expanded with Hy's macroexpand until its head is a base head. X005 when the final head is not a base head (subject = head). The expansion stack is carried into nested calls, so it holds every call being expanded, outer ones included (dc-fix6-A). X002 (subject = macro name, pos = the call) when a call's canonical text is already on the stack (a cycle), when an earlier call of the same macro on the stack is homeomorphically embedded in the new call (an expansion that only grows: by Kruskal's tree theorem every endless expansion reaches such a pair, so termination rests on no chosen count; atoms embed by equality, a non-negative Int in any Int at least as large), or when the host raises RecursionError; never a RecursionError, a hang or an exception without a code. X008 (error, subject = macro name, pos = the call) when a project macro raises while expanding (wrong arity, an error in its body); that form is dropped and every other form still expands.
- Invariant: Forms a project macro call makes are checked like source forms (dc-fix6-A): each made top-level form is checked with c-vocab check-form (V codes) and the expanded forms are checked for duplicate ids and terms (M001, M002) where a made form is involved; each such diagnostic carries the call's position. Base forms were checked by the loader already and are not reported twice.
- Invariant: Maturity comes from the freeze record, never from source (dc-fix6-A, S1). With a RECORD (c-tree freeze-record) every expanded contract gets :maturity stamped: no entry -> provisional (observed when the source says observed: that is an extraction claim, not a gate outcome); an entry with :broken -> broken; an entry whose :content differs from content-digest of the expanded contract -> broken (edited after its freeze, S2); else frozen. The stamp replaces a source :maturity token in place, else is inserted after :level's value, else after the id. A source :maturity of frozen or broken is X009 (error, subject = the contract id) and is ignored: only freeze-contract and renegotiation write gate outcomes, in the record. A source :maturity provisional equals the default and gives nothing. content-digest(node) = SHA-256 hex of write-canonical of the expanded contract without :maturity: the whole contract as the spec states it.
- Invariant: Outputs come from expanded base forms only. expand-tree itself writes EXP/FILE.tdg: write-canonical of each expanded contract, one form per line, grouped by the source file that held the call, FILE being that source file's name. Generators are injected by the caller as an ordered tuple (dc-tier-direction); c-expand runs them in the order given. After the core expansion each generator runs over the expanded model and adds outputs keyed by root-relative path, inside or outside EXP (work orders and views live where the root's :outputs rows say). A generator that writes a path already produced raises ExpandError X006. Every generated file of a suite is an expansion output: there is no second pipeline.
- Invariant: EXP is the root's (expansion :dir D), default "expanded". Files under EXP are never authored: the expansion lint fails on any byte that differs from re-expansion. Comments and layout in source never reach outputs; each .tdg output starts ';; generated by taskdagger expand from suite DIGEST; do not edit', each .md output starts '<!-- generated by taskdagger from suite DIGEST; do not edit -->'.
- Invariant: expand-tree(model, macros, generators=(), record=None) stamps with RECORD when given; without one maturity is left as the source states it (in-memory models, which have no record). expansion-dir(model) is EXP, or the default when the declared dir is one c-tree reports M012 for, so output never lands on source. suite-digest(model) = first 16 hex of SHA-256 over write-source of each top-level source form joined by newlines: a macro body using Hy brackets digests, never raises (dc-fix6-A).
- Invariant: expansion-digest(expansion) = SHA-256 hex of every output joined in sorted path order as PATH, NUL, TEXT, NUL. contract-digest(expansion, id, hasher) = hasher(node) for the expanded contract node with that id (KeyError for an unknown id). The hasher is injected (dc-tier-direction): callers pass the hash recipe they freeze with (recipe v2); c-expand imports nothing from t2. A freeze hashes expanded output, never source text.
- Invariant: expanded output is canonical; a Code node left in an expanded form is X007 (error, subject = the form id).
- Invariant: A tree without macro definitions expands every base form to its canonical record, so a suite written only in base forms is valid as is; project macros are how a project gets terse shorthand (F-out-21).
- Invariant: A suite's contracts may be written as project macro calls in source files, with the contract files becoming the expansion dir EXP, generated and checked; c-expand treats such a suite like any other.
- Invariant: expanded(model, record=None) -> (Model, Expansion|None) is the model every consumer reads (dc-reneg-build6): macro definitions are dropped and each macro call is replaced by its expanded base forms, kept in the file that held the call; base forms stay as they are; with a RECORD every contract's maturity is stamped. With no project macro and no record the model is returned unchanged and the expansion is None. load-expanded(root, vocab=None) -> (Model, diagnostics) is c-loader load-suite followed by expanded with the root's freeze record; its diagnostics are the load diagnostics, then the record's M013, then collect-macros' X003 and X004, then the expansion's diagnostics (X002, X005, X007, X008, X009, and V, M001, M002 of made forms); FileNotFoundError when ROOT is missing. Every reader of contracts or of the tree for derived output loads through load-expanded: the CLI handlers (load-model), views, docs, the plan, readiness, stubs, work orders and every adapter that loads a suite for its contracts. c-loader stays the source reader and the expansion lint expands from source.
- Invariant: Test suite tests/data/t1/macro-contracts holds contracts only as project macro calls: suite.tdg (header :contains ("macros.tdg" "calls.tdg") :views ((view "P.md" :render plan-summary))); macros.tdg defines the macros project, tier and leaf; calls.tdg holds only calls: (project mc-p (c-m)), (tier c-m (f-a f-b)), (leaf f-a ...) and (leaf f-b ...); each leaf is a function contract with :entry tests.adapters.fixtures:add2, one fixture (:a 1 :b 2) -> 3 and a build task. Later units load it to show that they see contracts that exist only as macro calls.
  - `f-collect-macros`: collect-macros(model: Model) -> tuple[MacroTable, list[Diagnostic]]; entry tests.adapters.expand:macro-names
  - `f-expand-tree`: expand-tree(model: Model, macros: MacroTable, generators: tuple = ()) -> Expansion; entry tests.adapters.expand:expand-summary
  - `f-expansion-digest`: expansion-digest(expansion: Expansion) -> str; entry tests.adapters.expand:digest-facts
  - `f-contract-digest`: contract-digest(expansion: Expansion, id: str, hasher: Callable[[Node], str]) -> str; entry tests.adapters.expand:digest-of
  - `f-expanded`: expanded(model: Model) -> tuple[Model, Expansion|None]; entry tests.adapters.expand:expanded-summary
  - `f-load-expanded`: load-expanded(root: str, vocab: Vocab|None = None) -> tuple[Model, list[Diagnostic]]; entry tests.adapters.expand:load-expanded-summary

### c-graph

- Owner: `c-graph`, artifacts src/taskdagger/graph.hy
- Signature: nodes: list[str]; edges: list[tuple[str, str]]; weights: dict[str, int]|None
- Invariant: Every function is deterministic: ties break by lexicographic node order.
- Invariant: Errors raise GraphError(code): G001 edge names a node not in nodes, G002 cycle where an acyclic graph is required, G003 negative or non-int weight.
- Invariant: topo-order is Kahn's algorithm taking the smallest ready node; on a cycle it returns the nodes it could place plus the cycle path from find-cycle, never raising.
- Invariant: find-cycle runs DFS from nodes in sorted order, successors in sorted order, and returns the first cycle as a closed path (first node repeated last), or None.
- Invariant: levels returns level 0 for sources, else 1 + max predecessor level; nodes on or after a cycle are returned as unplaced, never dropped (BG-016).
- Invariant: critical-path computes the maximum-weight path (weight = sum of node weights, default 1 per node) whenever asked, never reading stored metadata (BG-017); ties prefer the lexicographically smaller predecessor; raises G002 on a cycle.
- Invariant: reachable returns the sorted nodes reachable from start by one or more edges (start included only if on a cycle).
- Invariant: communities is synchronous label propagation over the undirected graph: every label starts as the node id; each round every node takes the most frequent label among itself and its neighbours from the previous round, the smallest label when tied; isolated nodes keep theirs; so two nodes joined by one edge end as one group; stops when stable or after 100 rounds; returns groups sorted internally and by first member.
  - `f-topo-order`: topo-order(nodes, edges) -> dict(order: list[str], cycle: list[str]|None); entry taskdagger.graph:topo-order
  - `f-find-cycle`: find-cycle(nodes, edges) -> list[str]|None; entry taskdagger.graph:find-cycle
  - `f-levels`: levels(nodes, edges) -> dict(levels: dict[str, int], unplaced: list[str]); entry taskdagger.graph:levels
  - `f-critical-path`: critical-path(nodes, edges, weights=None) -> dict(path: list[str], length: int); entry taskdagger.graph:critical-path
  - `f-reachable`: reachable(nodes, edges, start: str) -> list[str]; entry taskdagger.graph:reachable
  - `f-communities`: communities(nodes, edges) -> list[list[str]]; entry taskdagger.graph:communities

### c-hyreader

- Owner: `c-hyreader`, artifacts src/taskdagger/hyreader.hy
- Signature: (-> (bundle :text Str :origin Str) (bundle :diagnostics DiagList))
- Invariant: read-hy converts Hy models to nodes: Symbol->Sym, Keyword->Kw, String->Str, Integer->Int, Expression->SList; any other model (float, list [], dict {}, complex, bytes, f-string) raises ReadError R100.
- Invariant: read-hy-source and dual-check use c-reader read-text and its ReadError (c-reader is a required contract).
- Invariant: read-hy only reads; compiling and evaluating are out of scope here.
- Invariant: read-hy-source(text, origin) reads ordinary Hy: Symbol, Keyword, String, Integer and Expression map as read-hy does (a quasiquote, unquote or unquote-splice reader form becomes an SList headed by that symbol); every other model (bracket list, dict, float, f-string, bytes, complex) becomes Code with its source text. It never raises R100. read-hy and dual-check stay canonical-only.
- Invariant: dual-check returns [] when both readers give equal nodes, R200 when they differ (subject = first differing path), and R201 when exactly one reader fails.
  - `f-read-hy`: read-hy(text: str, origin: str = "<text>") -> list[Node]; entry taskdagger.hyreader:read-hy
  - `f-read-hy-source`: read-hy-source(text: str, origin: str = "<text>") -> list[Node]; entry tests.adapters.hyreader:source-kinds
  - `f-dual-check`: dual-check(text: str, origin: str = "<text>") -> list[Diagnostic]; entry taskdagger.hyreader:dual-check

### c-loader

- Owner: `c-loader`, artifacts src/taskdagger/loader.hy
- Signature: (-> (bundle :root Str) (bundle :model Model :diagnostics DiagList))
- Invariant: load-suite calls c-tree read-root, loads exactly the reached-files in order and appends c-tree orphans; it never lists the folder for members. Root diagnostics (M003, M004, M007, M008, M009) and orphan M010 are load diagnostics. Model.files is the reached-files tuple.
- Invariant: load-texts and load-forms take an in-memory file set, closed by construction: the root is the entry named suite.tdg, else the first entry holding a suite form; when that suite form has :contains, every other entry it does not list is M010 and every listed name that is absent is M008; without :contains no reachability check runs.
- Invariant: inventory-decision joins the heads allowed at top level.
- Invariant: source is read by the root's :reader: hy (default) reads every reached file with c-hyreader read-hy-source; canonical reads with c-reader read-text and runs dual-check, and a file that leaves the canonical grammar is M011 (error, subject = file). The reader comes from the parsed root suite form, never from a text match (dc-fix6-A): load-suite takes c-tree Root.reader; load-texts reads its in-memory root entry with Hy (a suite form is plain, so both readers agree on it) and takes that suite form's :reader, so a :reader on any line of the form counts and one inside a comment does not.
- Invariant: load-suite returns a Model even when there are errors; forms that fail check-form are still indexed when their id is readable.
- Invariant: A ReadError in one file becomes one diagnostic with the ReadError code and that file's other forms are skipped; other files still load.
- Invariant: A top-level form whose vocab layer is meta is refused with M005 unless its head is one of suite, term, phase, open-question, scenario, walk, convention, feature, inventory-decision, macro, template, trace; every other meta form (cite, fixture, interface, contains and the like) appears only nested (subject = head).
- Invariant: Project macro calls (dc-reneg-build1): load-forms first collects the NAME of every top-level (macro NAME ...) form in the reached files. A top-level form whose head is one of those names and not a base head is a macro call: it is kept in source order but not checked with check-form (no V001) and not indexed; its ids exist only after expansion, where c-expand checks the expanded forms (X005 when the head never reaches a base head). Lint takes this model, so it accepts the same heads and checks the expanded output separately. c-vocab check-form stays a pure vocab check.
- Invariant: M001 duplicate id (subject = id, message names both files), M002 duplicate term (subject = term), M003 no root (subject None), M004 more than one suite header, M005 meta form at top level; M007 to M010 come from c-tree.
- Invariant: Adapters that take :texts read it as a flat list name text name text ... and build the dict; a list of odd length raises TypeError.
- Invariant: Test suites under tests/data/t1/ (every on-disk suite has ROOT/suite.tdg; a single-file suite is that file): clean = suite.tdg (header :contains ("why.tdg")) + why.tdg holding one why (c-tree M007: suite.tdg holds only its suite form); dup-id = suite.tdg (header :contains ("a.tdg" "b.tdg")), a.tdg ((why w1 ...)) and b.tdg ((why w1 ...)); one-bad-file = suite.tdg (header :contains ("bad.tdg")) + bad.tdg holding "(why w1"; no-header = a.tdg with one why and no suite.tdg; orphan-load = clean plus stray.tdg holding one why; fixture-suite = suite.tdg with header + (contract f-add :level function :maturity frozen :interface (interface :entry "tests.adapters.fixtures:add2")) with fixtures (:a 1 :b 2) -> 3 and (:a 2 :b 2) -> 4.
- Invariant: Ids are compared as plain strs, so the symbol a and the string "a" are the same id.
- Invariant: load-texts(dict name->text) behaves exactly like load-suite over files with those names, for tests.
- Invariant: load-suite and load-texts read their texts into forms and call load-forms; load-forms(dict name->list of nodes) does all indexing and checking, so forms from any source (the CLI legacy path: bridge load-json-forms) load the same way (dc-loader-forms).
- Invariant: c-loader is the source reader and stays pure (dc-reneg-build6): a contract written as a project macro call is not in its Model. A reader that needs every contract, or derives output from the tree, reads the expanded model, which is loaded through load-suite and then expanded.
  - `f-load-suite`: load-suite(root: str, vocab: Vocab|None = None) -> tuple[Model, list[Diagnostic]]; entry tests.adapters.loader:load-codes
  - `f-load-texts`: load-texts(texts: dict[str, str], vocab: Vocab|None = None) -> tuple[Model, list[Diagnostic]]; entry tests.adapters.loader:load-texts-codes
  - `f-load-forms`: load-forms(named: dict[str, list[Node]], root: str = '.', vocab: Vocab|None = None) -> tuple[Model, list[Diagnostic]]; entry tests.adapters.loader:load-forms-codes

### c-reader

- Owner: `c-reader`, artifacts src/taskdagger/reader.hy
- Signature: (-> (bundle :text Str :origin Str) (bundle :nodes NodeList))
- Invariant: forbidden characters are checked in a token before numeric classification, so 1[ is R006, not R005.
- Invariant: read-text only reads: it never imports Hy, so the dual check stays independent of Hy. Evaluation is out of scope here; the reader only parses (reading never decides whether a form may be evaluated).
- Invariant: Every returned node carries the Pos of its first character.
- Invariant: Symbol characters: ASCII letters, digits and - _ + * / < > = ! ? | % & $ ^; a symbol never starts with a digit and is never an integer.
- Invariant: Integers match -?(0|[1-9][0-9]*); a leading zero, a decimal point or an exponent is error R005.
- Invariant: Strings: escapes \" \\ \n \t only (else R004); raw newlines allowed; any Unicode allowed inside strings only.
- Invariant: Outside strings and comments, any of [ ] { } ' ` , # ~ @ . or a non-ASCII character is error R006.
- Invariant: Errors raise ReadError(code, message, pos): R001 unclosed list, R002 unexpected ), R003 unterminated string, R004 bad escape, R005 bad number, R006 forbidden character, R007 bare colon or empty keyword.
  - `f-read-text`: read-text(text: str, origin: str = "<text>") -> list[Node]; entry taskdagger.reader:read-text
  - `f-read-file`: read-file(path: str) -> list[Node]; origin is path exactly as given; file decoded as UTF-8 (UnicodeDecodeError propagates); entry taskdagger.reader:read-file

### c-store

- Owner: `c-store`, artifacts src/taskdagger/store.hy, tests/adapters/store.hy
- Signature: (-> (bundle :root Str :state Dict :expected-revision IntOrNil) (bundle :revision Int))
- Invariant: Layout: RECORDS = c-tree records-dir(ROOT), default ROOT/.taskdagger (cv-records). It holds state.tdg, checkpoints.tdg, freezes.tdg and the directories stubs/, work-orders/, contract-archive/, fixture-reports/, manifests/, wash/; every path stays inside ROOT (resolve-in-root). No record is JSON.
- Invariant: state.tdg holds one form (run-state K V ...): write-canonical of to-data(state) with its plist after the head; load-state reads it with read-file and from-data.
- Invariant: Record keys and record ids are written through encode-key: a character a keyword cannot hold, and %, as %XX of its UTF-8 bytes; reading decodes them. So an id such as the bridge's project:NAME or edge:a:b is written and read back unchanged, and every key made only of keyword characters is written as before (dc-fix6-D, r6d-3).
- Invariant: save-state runs under fsutil locked on RECORDS/state.lock: it reads the revision on disk (None when there is no state.tdg); if it differs from expected-revision it raises StaleStateError with code T001 and writes nothing (a lost race is a caller retry, not a user diagnostic); else it writes the state with revision = expected + 1 (1 when None) by atomic-write and returns the new revision. The input dict is not mutated.
- Invariant: load-state raises FileNotFoundError when state.tdg is absent, StateError T003 when state.tdg has a ReadError or is not exactly one run-state form, StateError T002 when schema is not 3.
- Invariant: append-checkpoint hands each event to the log sink that get-setting(manifest, 'log.sink') names: records (default) appends one canonical (checkpoint :revision N :at T :event PLIST) line to RECORDS/checkpoints.tdg under the same lock, never rewriting a line; (program ENTRY) also calls ENTRY with the event form. With the events log in state, init plus checkpoints reconstructs state (replay-events).
- Invariant: Freeze record RECORDS/freezes.tdg (the freeze ledger), the one home of gate outcomes (dc-fix6-A, S1): one canonical (freeze ID :recipe 2 :hash FULL :content C [:broken REASON] :at T :by B) per line, sorted by id, rewritten whole by atomic-write under the same lock. :hash is the replay key exactly as v2 defines it (recipe v2 over signature, invariants, fixtures and side effects; c-expand contract-digest over expanded output); :content is c-expand content-digest of the whole expanded contract (S2), so any change to a frozen contract's expansion shows. It is design history, not run state: load-ledger returns {} when absent; save-ledger writes the whole ledger; init --force, sync and every state write leave it untouched. record-freeze(root, id, hash, by, now, content) adds or replaces ID's entry (a re-freeze after renegotiation drops :broken); record-break(root, id, reason, by, now) marks ID's entry :broken REASON and keeps its digests (history), KeyError when ID has no entry. Only freeze-contract, promote-contract to frozen and break-contract write it. For taskdagger's own design, tools/record_hashes.py writes it until the freeze-contract command replaces the tool (suite :outputs freeze-record).
- Invariant: Error codes: T001 stale revision, T002 schema mismatch, T003 unreadable state, T004 event without kind (StateError, a ValueError subclass).
  - `f-init-layout`: init-layout(root: str) -> dict[str, str] of name -> root-relative path; creates missing directories, idempotent; entry tests.adapters.store:store-init-dirs
  - `f-save-state`: save-state(root: str, state: dict, expected-revision: int|None) -> int; entry tests.adapters.store:store-save-sequence
  - `f-load-state`: load-state(root: str) -> dict; entry tests.adapters.store:store-load
  - `f-append-checkpoint`: append-checkpoint(root: str, revision: int, event: dict, now: str = utc-now()) -> int, the line count after appending; entry tests.adapters.store:store-checkpoints

### c-tree

- Owner: `c-tree`, artifacts src/taskdagger/tree.hy, tests/adapters/tree.hy
- Signature: (-> (bundle :root Str) (bundle :root-info Root :diagnostics DiagList))
- Invariant: Root(id: str, contains: tuple[str], records-dir: str, views: tuple[tuple[str, str]], expansion-dir: str = 'expanded', reader: str = 'hy') frozen; records-dir is the root's (records :dir ...), else '.taskdagger'; expansion-dir is the root's (expansion :dir ...), else 'expanded' (c-expand's EXP); views are (path, render) pairs in source order; reader is the parsed suite form's :reader, canonical when it says canonical, else hy (dc-fix6-A: read from the tree, never from the text).
- Invariant: M012 (error, subject = the dir) when the records dir or the expansion dir is absolute, escapes ROOT, is ROOT itself, or is or holds a reached file: output written there could overwrite or delete source. That dir is then replaced by its default (dc-fix6-A).
- Invariant: freeze-record(root, root-info=None) -> (record, diagnostics): ROOT/RECORDS-DIR/freezes.tdg read with read-file as contract id -> {field: value} for each (freeze ID ... :hash H ...) form, values as read; {} when the file is absent. A file that does not read, or holds any other form, is M013 (error, subject = the file's root-relative path) and gives {}. The record is a node of the tree reached through :records (cv-records); only freeze-contract, promote-contract and break-contract write it (c-store).
- Invariant: read-root reads ROOT/suite.tdg with read-file and checks its forms with check-form; it never globs. It raises FileNotFoundError when ROOT is not a directory and never raises for user errors.
- Invariant: M003 no root: ROOT/suite.tdg is missing or holds no suite form (subject None; Root None). M004 suite.tdg holds more than one suite form (subject = the second id). M007 suite.tdg holds a form other than its suite form (subject = head). M008 a :contains path names no file (subject = path; dropped). M009 a :contains path is absolute, escapes ROOT, is suite.tdg itself or repeats an earlier entry; a :views path is absolute, escapes ROOT's parent (the package root: views may climb one level, as the skill doc views do) or repeats an earlier view (subject = path; dropped). A ReadError in suite.tdg is one diagnostic with its R code and Root None. V codes from check-form pass through.
- Invariant: reached-files(root-info) = ('suite.tdg',) + contains, in order: the load order of the suite.
- Invariant: orphans(root, root-info) gives M010 (error, subject = path) for each find-suite-files path that is not in reached-files, not under records-dir and not under expansion-dir; archive/ and dot directories are already skipped by find-suite-files. Generated files and records are not spec, so they are never orphans: expansion output lives under expansion-dir (the declared dir, or 'expanded' when none is declared; a declared dir replaces the default, so a stray expanded/ is then reported) and run records, evidence included, live under records-dir.
- Invariant: records-dir(root) returns the root's records-dir, or '.taskdagger' when suite.tdg is missing or unreadable; it never raises for user errors. Every contract that names ROOT/.taskdagger means this directory (cv-records).
- Invariant: Test suites under tests/data/t1/tree/: bad-dirs = suite.tdg with :contains ("a.tdg" "sub/b.tdg") :records (records :dir ".") :expansion (expansion :dir "sub"), a.tdg and sub/b.tdg; frozen = suite.tdg with :contains ("a.tdg") :records (records :dir "rec") :reader canonical, a.tdg and rec/freezes.tdg holding (freeze f-a :recipe 2 :hash "h1" :content "c1" ...) and (freeze f-b :recipe 2 :hash "h2" :broken "spec error" ...); bad-record = like frozen without :reader, its rec/freezes.tdg holding one why form; ok = suite.tdg (suite s :title "t" :version "1" :status draft :contains ("a.tdg" "sub/b.tdg") :records (records :dir "rec")), a.tdg (why w1 :term a :text "x"), sub/b.tdg (why w2 :term b :text "y"), rec/x.tdg (why w9 :term c :text "z"); orphan = suite.tdg with :contains ("a.tdg"), a.tdg and stray.tdg (why w3 :term d :text "q"); missing = suite.tdg with :contains ("gone.tdg"); escape = suite.tdg with :contains ("../x.tdg" "a.tdg" "a.tdg") and a.tdg; two-roots = suite.tdg holding two suite forms s and s2; no-root = a.tdg only; views = suite.tdg with :contains ("a.tdg") :views ((view "../pkg.md" :render features) (view "../../out.md" :render features)) and a.tdg; gen-declared = suite.tdg with :contains ("a.tdg") :expansion (expansion :dir "gen"), a.tdg, gen/a.tdg and expanded/b.tdg; gen-default = suite.tdg with :contains ("a.tdg"), a.tdg and expanded/a.tdg.
  - `f-read-root`: read-root(root: str, vocab: Vocab|None = None) -> tuple[Root|None, list[Diagnostic]]; entry tests.adapters.tree:root-summary
  - `f-reached-files`: reached-files(root-info: Root) -> list[str]; entry tests.adapters.tree:reached
  - `f-orphans`: orphans(root: str, root-info: Root) -> list[Diagnostic]; entry tests.adapters.tree:orphan-codes
  - `f-records-dir`: records-dir(root: str) -> str; entry taskdagger.tree:records-dir
  - `f-freeze-record`: freeze-record(root: str, root-info: Root|None = None) -> tuple[dict[str, dict], list[Diagnostic]]; entry tests.adapters.tree:freeze-summary

### c-vocab

- Owner: `c-vocab`, artifacts src/taskdagger/vocab.hy
- Signature: (-> (bundle :paths StrList) (bundle :vocab Vocab))
- Invariant: Vocab(version, forms: dict head->FormSpec, gloss-verbs: frozenset, gloss-qualifiers: frozenset); FormSpec(head, layer, doc, args: tuple[Type], rest: Type|None, fields: dict name->FieldSpec); FieldSpec(name, type, required: bool, doc).
- Invariant: Types are tuples: ('sym',) ('str',) ('int',) ('bool',) ('kw',) ('any',) ('id',) ('sexpr',) ('gloss',) ('enum', names) ('list', T) ('ref', heads) ('form', heads) ('or', Ts).
- Invariant: A malformed vocab file raises VocabError: the vocabulary is the tool's, so a bad one is a tool bug, not a user diagnostic.
- Invariant: check-form parses a form as: head symbol, positional items up to the first keyword, then strict keyword-value pairs.
- Invariant: Diagnostic codes: V001 unknown head, V002 not a non-empty list with a symbol head, V003 missing positional, V004 extra positional, V005 type mismatch, V006 unknown field, V007 duplicate field, V008 keyword without value, V009 required field missing, V010 unknown gloss verb, V011 unknown gloss qualifier, V012 positional after a keyword (except in a form whose spec has :rest sexpr, such as macro, check and template: there the items after the keyword fields are its body, kept in order as the rest), V013 form head not allowed here.
- Invariant: bool accepts the symbols true and false only; int accepts Int only; id accepts Sym or Str; ref checks only that the value is an id (resolution is lint's job); sexpr accepts any node; any accepts any node.
- Invariant: Subjects: 'HEAD ID' for form findings, 'HEAD ID :field' for field findings, HEAD alone for V001 and V002.
- Invariant: A malformed vocab test file tests/data/t1/bad-vocab.tdg holds (form x :args 5).
  - `f-load-vocab`: load-vocab(paths: list[str]|None = None) -> Vocab; None loads every *.tdg in the package vocab directory; entry tests.adapters.vocab:vocab-summary
  - `f-check-form`: check-form(vocab: Vocab, node: Node, allowed: frozenset[str]|None = None, path: str = '') -> list[Diagnostic]; entry tests.adapters.vocab:check-form-text
  - `f-check-value`: check-value(vocab: Vocab, type: Type, node: Node, path: str) -> list[Diagnostic]; entry tests.adapters.vocab:check-value-text

### f-append-checkpoint

- Owner: `c-store`, artifacts src/taskdagger/store.hy, tests/adapters/store.hy
- Signature: append-checkpoint(root: str, revision: int, event: dict, now: str = utc-now()) -> int, the line count after appending
- Invariant: []

### f-check-file-index

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: check-file-index(manifest: dict, root: str) -> list[Diagnostic]; () when file-index is disabled
- Invariant: []

### f-check-form

- Owner: `c-vocab`, artifacts src/taskdagger/vocab.hy
- Signature: check-form(vocab: Vocab, node: Node, allowed: frozenset[str]|None = None, path: str = '') -> list[Diagnostic]
- Invariant: []

### f-check-plan

- Owner: `c-plan-check`, artifacts src/taskdagger/plan_check.hy, tests/adapters/plan_check.hy
- Signature: check-plan(model: Model, plan: Plan, manifest: Manifest|None = None) -> list[Diagnostic]
- Invariant: []

### f-check-value

- Owner: `c-vocab`, artifacts src/taskdagger/vocab.hy
- Signature: check-value(vocab: Vocab, type: Type, node: Node, path: str) -> list[Diagnostic]
- Invariant: []

### f-children

- Owner: `c-model`, artifacts src/taskdagger/model.hy
- Signature: children(model: Model, contract-id: str) -> list[Form]
- Invariant: []

### f-collect-macros

- Owner: `c-expand`, artifacts src/taskdagger/expand.hy, tests/adapters/expand.hy
- Signature: collect-macros(model: Model) -> tuple[MacroTable, list[Diagnostic]]
- Invariant: []

### f-communities

- Owner: `c-graph`, artifacts src/taskdagger/graph.hy
- Signature: communities(nodes, edges) -> list[list[str]]
- Invariant: []

### f-contract-digest

- Owner: `c-expand`, artifacts src/taskdagger/expand.hy, tests/adapters/expand.hy
- Signature: contract-digest(expansion: Expansion, id: str, hasher: Callable[[Node], str]) -> str
- Invariant: []

### f-critical-path

- Owner: `c-graph`, artifacts src/taskdagger/graph.hy
- Signature: critical-path(nodes, edges, weights=None) -> dict(path: list[str], length: int)
- Invariant: []

### f-defaults

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: defaults() -> Manifest (a fresh dict each call)
- Invariant: []

### f-derive-plan

- Owner: `c-plan`, artifacts src/taskdagger/plan.hy, tests/adapters/plan.hy
- Signature: derive-plan(model: Model, project-id: str|None = None, manifest: dict|None = None) -> tuple[Plan, list[Diagnostic]]
- Invariant: []

### f-dual-check

- Owner: `c-hyreader`, artifacts src/taskdagger/hyreader.hy
- Signature: dual-check(text: str, origin: str = "<text>") -> list[Diagnostic]
- Invariant: []

### f-expand-tree

- Owner: `c-expand`, artifacts src/taskdagger/expand.hy, tests/adapters/expand.hy
- Signature: expand-tree(model: Model, macros: MacroTable, generators: tuple = ()) -> Expansion
- Invariant: []

### f-expanded

- Owner: `c-expand`, artifacts src/taskdagger/expand.hy, tests/adapters/expand.hy
- Signature: expanded(model: Model) -> tuple[Model, Expansion|None]
- Invariant: []

### f-expansion-digest

- Owner: `c-expand`, artifacts src/taskdagger/expand.hy, tests/adapters/expand.hy
- Signature: expansion-digest(expansion: Expansion) -> str
- Invariant: []

### f-field

- Owner: `c-model`, artifacts src/taskdagger/model.hy
- Signature: field(form: Form, name: str, default=None) -> Node|default
- Invariant: []

### f-find-cycle

- Owner: `c-graph`, artifacts src/taskdagger/graph.hy
- Signature: find-cycle(nodes, edges) -> list[str]|None
- Invariant: []

### f-freeze-record

- Owner: `c-tree`, artifacts src/taskdagger/tree.hy, tests/adapters/tree.hy
- Signature: freeze-record(root: str, root-info: Root|None = None) -> tuple[dict[str, dict], list[Diagnostic]]
- Invariant: []

### f-get-setting

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: get-setting(manifest: dict, key: str) -> value at the dotted key path; KeyError for an unknown key
- Invariant: []

### f-human-gates

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: human-gates(manifest: dict, task-ids: list[str]) -> list[str], sorted ids matching any gate pattern
- Invariant: []

### f-ids

- Owner: `c-model`, artifacts src/taskdagger/model.hy
- Signature: ids(node: Node|None) -> list[str]
- Invariant: []

### f-init-layout

- Owner: `c-store`, artifacts src/taskdagger/store.hy, tests/adapters/store.hy
- Signature: init-layout(root: str) -> dict[str, str] of name -> root-relative path; creates missing directories, idempotent
- Invariant: []

### f-levels

- Owner: `c-graph`, artifacts src/taskdagger/graph.hy
- Signature: levels(nodes, edges) -> dict(levels: dict[str, int], unplaced: list[str])
- Invariant: []

### f-load-expanded

- Owner: `c-expand`, artifacts src/taskdagger/expand.hy, tests/adapters/expand.hy
- Signature: load-expanded(root: str, vocab: Vocab|None = None) -> tuple[Model, list[Diagnostic]]
- Invariant: []

### f-load-forms

- Owner: `c-loader`, artifacts src/taskdagger/loader.hy
- Signature: load-forms(named: dict[str, list[Node]], root: str = '.', vocab: Vocab|None = None) -> tuple[Model, list[Diagnostic]]
- Invariant: []

### f-load-manifest

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: load-manifest(root: str, profile: str|None = None, cli: dict|None = None) -> tuple[Manifest, list[Diagnostic]]
- Invariant: []

### f-load-state

- Owner: `c-store`, artifacts src/taskdagger/store.hy, tests/adapters/store.hy
- Signature: load-state(root: str) -> dict
- Invariant: []

### f-load-suite

- Owner: `c-loader`, artifacts src/taskdagger/loader.hy
- Signature: load-suite(root: str, vocab: Vocab|None = None) -> tuple[Model, list[Diagnostic]]
- Invariant: []

### f-load-texts

- Owner: `c-loader`, artifacts src/taskdagger/loader.hy
- Signature: load-texts(texts: dict[str, str], vocab: Vocab|None = None) -> tuple[Model, list[Diagnostic]]
- Invariant: []

### f-load-vocab

- Owner: `c-vocab`, artifacts src/taskdagger/vocab.hy
- Signature: load-vocab(paths: list[str]|None = None) -> Vocab; None loads every *.tdg in the package vocab directory
- Invariant: []

### f-merge-layers

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: merge-layers(layers: list[dict]) -> dict; never mutates its inputs
- Invariant: []

### f-orphans

- Owner: `c-tree`, artifacts src/taskdagger/tree.hy, tests/adapters/tree.hy
- Signature: orphans(root: str, root-info: Root) -> list[Diagnostic]
- Invariant: []

### f-plan-critical-path

- Owner: `c-plan`, artifacts src/taskdagger/plan.hy, tests/adapters/plan.hy
- Signature: critical-path(plan: Plan) -> tuple[list[str], int]: task ids on the heaviest path and its total effort
- Invariant: []

### f-plan-to-data

- Owner: `c-plan`, artifacts src/taskdagger/plan.hy, tests/adapters/plan.hy
- Signature: plan-to-data(plan: Plan) -> Node
- Invariant: []

### f-reachable

- Owner: `c-graph`, artifacts src/taskdagger/graph.hy
- Signature: reachable(nodes, edges, start: str) -> list[str]
- Invariant: []

### f-reached-files

- Owner: `c-tree`, artifacts src/taskdagger/tree.hy, tests/adapters/tree.hy
- Signature: reached-files(root-info: Root) -> list[str]
- Invariant: []

### f-read-file

- Owner: `c-reader`, artifacts src/taskdagger/reader.hy
- Signature: read-file(path: str) -> list[Node]; origin is path exactly as given; file decoded as UTF-8 (UnicodeDecodeError propagates)
- Invariant: []

### f-read-hy

- Owner: `c-hyreader`, artifacts src/taskdagger/hyreader.hy
- Signature: read-hy(text: str, origin: str = "<text>") -> list[Node]
- Invariant: []

### f-read-hy-source

- Owner: `c-hyreader`, artifacts src/taskdagger/hyreader.hy
- Signature: read-hy-source(text: str, origin: str = "<text>") -> list[Node]
- Invariant: []

### f-read-root

- Owner: `c-tree`, artifacts src/taskdagger/tree.hy, tests/adapters/tree.hy
- Signature: read-root(root: str, vocab: Vocab|None = None) -> tuple[Root|None, list[Diagnostic]]
- Invariant: []

### f-read-text

- Owner: `c-reader`, artifacts src/taskdagger/reader.hy
- Signature: read-text(text: str, origin: str = "<text>") -> list[Node]
- Invariant: []

### f-ready-tasks

- Owner: `c-readiness`, artifacts src/taskdagger/readiness.hy, tests/adapters/readiness.hy
- Signature: ready-tasks(plan: Plan, state: dict) -> list[str]
- Invariant: []

### f-records-dir

- Owner: `c-tree`, artifacts src/taskdagger/tree.hy, tests/adapters/tree.hy
- Signature: records-dir(root: str) -> str
- Invariant: []

### f-records-path

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: records-path(root: str, value: str) -> str, ROOT-relative
- Invariant: A path setting (stubs.output-path, fixture-runner.report-path, wash.record-path) and every records-relative default (the AAR dir, work-orders, contract-archive) is ROOT-relative; a leading .taskdagger means RECORDS (cv-records), c-tree records-dir(root), so a root with (records :dir "records") keeps every record there; any other value comes back unchanged without a trailing slash. TypeError when root or value is not a str.

### f-save-state

- Owner: `c-store`, artifacts src/taskdagger/store.hy, tests/adapters/store.hy
- Signature: save-state(root: str, state: dict, expected-revision: int|None) -> int
- Invariant: []

### f-suggest-chunks

- Owner: `c-seams`, artifacts src/taskdagger/seams.hy, tests/adapters/seams.hy
- Signature: suggest-chunks(plan: Plan, threshold: int = 50) -> list[Proposal]
- Invariant: []

### f-task-settings

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: task-settings(manifest: dict, task-id: str, cli: dict|None = None) -> dict, after matching task-overrides in order and then cli. Keys: readiness <- readiness, retry-max <- retry.max, wash <- wash.worker, drone <- false unless overridden, drone-provider <- drone.default-provider, drone-max-rounds <- that provider's max-rounds or nil, mode <- enforcement.per-contract[id] else enforcement.mode; task-overrides :settings use these same flat keys.
- Invariant: []

### f-to-data

- Owner: `c-fixtures`, artifacts src/taskdagger/fixtures.hy
- Signature: to-data(x) -> Node
- Invariant: []

### f-topo-order

- Owner: `c-graph`, artifacts src/taskdagger/graph.hy
- Signature: topo-order(nodes, edges) -> dict(order: list[str], cycle: list[str]|None)
- Invariant: []

### f-transition

- Owner: `c-maturity`, artifacts src/taskdagger/maturity.hy
- Signature: transition(current: str, target: str, subject: str, gate-ok: bool = False, reason: str|None = None, via-promote: bool = False) -> tuple[str, list[Diagnostic]]
- Invariant: []

### f-utc-now

- Owner: `c-fsutil`, artifacts src/taskdagger/fsutil.hy
- Signature: utc-now() -> str like 2026-12-22T03:04:47Z
- Invariant: []

### f-validate-manifest

- Owner: `c-manifest`, artifacts src/taskdagger/manifest.hy, tests/adapters/manifest.hy
- Signature: validate-manifest(manifest: dict) -> list[Diagnostic]
- Invariant: []

### f-wash-start

- Owner: `c-wash`, artifacts src/taskdagger/wash.hy, tests/adapters/wash.hy
- Signature: start(phase: str, about: str, washer: str, slot: Slot, kind='session-sweep', existing: tuple[str] = ()) -> WashRecord
- Invariant: []


## Fixtures
Every fixture must pass.

Contract `f-new-state`:
```lisp
(fixture "abc initial" :input (:suite "tests/data/t3/exec/abc") :expected-output (:chunks (:ch1 "pending" :ch2 "pending") :contracts (:a "frozen" :b "provisional" :c "provisional") :revision 0 :schema 3 :tasks (:a "ready" :b "pending" :c "pending")) :notes "adapter returns schema, revision and the status or maturity of each task, chunk and contract")
(fixture "plan required" :input (:suite nil) :expected-error TypeError :notes "adapter calls new-state with plan None")
```

Contract `f-apply-event`:
```lisp
(fixture "sync adds a new plan task" :input (:base-suite "tests/data/t3/exec/ab" :suite "tests/data/t3/exec/abc" :events () :sync-contracts (:a (:maturity "frozen" :hash "h"))) :expected-output (:codes () :tasks (:a "ready" :b "pending" :c "pending")) :notes "ab: abc without contract c and module ch2; state built from ab, then a sync event against abc with :sync-contracts as its contracts field")
(fixture "sync keeps an active task" :input (:base-suite "tests/data/t3/exec/abc" :suite "tests/data/t3/exec/ab" :events ((:kind "start" :task "a")) :sync-contracts (:a (:maturity "frozen" :hash "h"))) :expected-output (:codes () :tasks (:a "in_progress" :b "pending")))
(fixture "sync breaks an edited frozen contract" :input (:base-suite "tests/data/t3/exec/abc" :suite "tests/data/t3/exec/abc" :events () :sync-contracts (:a (:maturity "frozen" :hash "h" :current "h2"))) :expected-output (:codes () :tasks (:a "blocked" :b "pending" :c "pending")))
(fixture "legal lifecycle" :input (:suite "tests/data/t3/exec/abc" :events ((:kind "start" :task "a") (:kind "report-done" :task "a") (:kind "complete" :task "a"))) :expected-output (:codes () :tasks (:a "completed" :b "ready" :c "pending")) :notes "adapter returns the codes of all diagnostics in order and every task status")
(fixture "start pending task (BG-001)" :input (:suite "tests/data/t3/exec/abc" :events ((:kind "start" :task "c"))) :expected-output (:codes ("S001") :tasks (:a "ready" :b "pending" :c "pending")))
(fixture "complete twice without start (BG-002)" :input (:suite "tests/data/t3/exec/abc" :events ((:kind "complete" :task "a") (:kind "complete" :task "a"))) :expected-output (:codes ("S001" "S001") :tasks (:a "ready" :b "pending" :c "pending")))
(fixture "complete unreported" :input (:suite "tests/data/t3/exec/abc" :events ((:kind "start" :task "a") (:kind "complete" :task "a"))) :expected-output (:codes ("S005") :tasks (:a "in_progress" :b "pending" :c "pending")))
(fixture "fail never-started task (BG-004)" :input (:suite "tests/data/t3/exec/abc" :events ((:kind "fail" :task "a" :error "x"))) :expected-output (:codes ("S001") :tasks (:a "ready" :b "pending" :c "pending")))
(fixture "skip validates status (BG-005)" :input (:suite "tests/data/t3/exec/abc" :events ((:kind "start" :task "a") (:kind "report-done" :task "a") (:kind "complete" :task "a") (:kind "skip" :task "a") (:kind "skip" :task "c"))) :expected-output (:codes ("S001") :tasks (:a "completed" :b "ready" :c "skipped")))
(fixture "retries exhausted then recovered (BG-019)" :input (:suite "tests/data/t3/exec/abc" :retry-max 2 :events ((:kind "start" :task "a") (:kind "fail" :task "a" :error "x") (:kind "start" :task "a") (:kind "fail" :task "a" :error "y") (:kind "retry" :task "a"))) :expected-output (:codes ("S011") :tasks (:a "ready" :b "pending" :c "pending")))
(fixture "exhausted blocks dependents" :input (:suite "tests/data/t3/exec/abc" :retry-max 1 :events ((:kind "start" :task "a") (:kind "fail" :task "a" :error "x"))) :expected-output (:codes ("S011") :tasks (:a "failed" :b "blocked" :c "blocked")))
(fixture "partial then resume work" :input (:suite "tests/data/t3/exec/abc" :events ((:kind "start" :task "a") (:kind "partial" :task "a" :artifacts ("x.py")) (:kind "start" :task "a"))) :expected-output (:codes () :tasks (:a "in_progress" :b "pending" :c "pending")))
(fixture "break and refreeze" :input (:suite "tests/data/t3/exec/abc" :events ((:kind "start" :task "a") (:kind "report-done" :task "a") (:kind "complete" :task "a") (:kind "break-contract" :contract "a" :reason "drift"))) :expected-output (:codes () :tasks (:a "completed" :b "blocked" :c "pending")))
(fixture "refreeze unblocks" :input (:suite "tests/data/t3/exec/abc" :events ((:kind "start" :task "a") (:kind "report-done" :task "a") (:kind "complete" :task "a") (:kind "break-contract" :contract "a" :reason "drift") (:kind "freeze-contract" :contract "a" :hash "h"))) :expected-output (:codes () :tasks (:a "completed" :b "ready" :c "pending")))
(fixture "human gate" :input (:suite "tests/data/t3/exec/abc" :gates ("a") :events ((:kind "start" :task "a") (:kind "waiting-human" :task "a") (:kind "human-approve" :task "a") (:kind "start" :task "a"))) :expected-output (:codes ("S008") :tasks (:a "in_progress" :b "pending" :c "pending")))
(fixture "executor-verified needs evidence" :input (:suite "tests/data/t3/exec/abc" :events ((:kind "start" :task "a") (:kind "report-done" :task "a") (:kind "complete" :task "a" :provenance "executor-verified"))) :expected-output (:codes ("S009") :tasks (:a "in_progress" :b "pending" :c "pending")))
(fixture "unknown task and kind" :input (:suite "tests/data/t3/exec/abc" :events ((:kind "start" :task "zz") (:kind "explode" :task "a"))) :expected-output (:codes ("S002" "S010") :tasks (:a "ready" :b "pending" :c "pending")))
(fixture "record-stub needs frozen" :input (:suite "tests/data/t3/exec/abc" :events ((:kind "record-stub" :contract "a") (:kind "record-stub" :contract "b"))) :expected-output (:codes ("S015") :tasks (:a "ready" :b "pending" :c "pending")) :notes "a is frozen, so its stub flag is set; b is provisional")
(fixture "freeze already frozen" :input (:suite "tests/data/t3/exec/abc" :events ((:kind "freeze-contract" :contract "a" :hash "h"))) :expected-output (:codes ("S016") :tasks (:a "ready" :b "pending" :c "pending")) :notes "a starts frozen")
(fixture "event must be a dict" :input (:suite "tests/data/t3/exec/abc" :events ("start")) :expected-error TypeError)
```

Contract `f-chunk-events`:
```lisp
(fixture "roll-up to verifying" :input (:suite "tests/data/t3/exec/abc" :events ((:kind "start" :task "a") (:kind "report-done" :task "a") (:kind "complete" :task "a") (:kind "start" :task "b") (:kind "report-done" :task "b") (:kind "complete" :task "b"))) :expected-output (:chunks (:ch1 "verifying" :ch2 "pending") :codes ()) :notes "adapter returns diagnostics codes and every chunk status")
(fixture "verify without evidence (BG-010)" :input (:suite "tests/data/t3/exec/abc" :events ((:kind "start" :task "a") (:kind "report-done" :task "a") (:kind "complete" :task "a") (:kind "start" :task "b") (:kind "report-done" :task "b") (:kind "complete" :task "b") (:kind "verify-chunk" :chunk "ch1"))) :expected-output (:chunks (:ch1 "verifying" :ch2 "pending") :codes ("S007" "S006")))
(fixture "verify from evidence" :input (:suite "tests/data/t3/exec/abc" :events ((:kind "start" :task "a") (:kind "report-done" :task "a") (:kind "complete" :task "a") (:kind "start" :task "b") (:kind "report-done" :task "b") (:kind "complete" :task "b") (:kind "freeze-contract" :contract "b" :hash "h") (:kind "record-evidence" :chunk "ch1" :check 1 :ok true :detail "d") (:kind "record-evidence" :chunk "ch1" :check 2 :ok true :detail "d") (:kind "record-evidence" :chunk "ch1" :check 3 :ok true :detail "d") (:kind "record-evidence" :chunk "ch1" :check 4 :ok true :detail "d") (:kind "record-evidence" :chunk "ch1" :check 5 :ok true :detail "d") (:kind "record-evidence" :chunk "ch1" :check 6 :ok true :detail "d") (:kind "record-evidence" :chunk "ch1" :check 7 :ok true :detail "d") (:kind "verify-chunk" :chunk "ch1"))) :expected-output (:chunks (:ch1 "verified" :ch2 "pending") :codes ()))
(fixture "fail and restart chunk" :input (:suite "tests/data/t3/exec/abc" :events ((:kind "start" :task "a") (:kind "report-done" :task "a") (:kind "complete" :task "a") (:kind "start" :task "b") (:kind "report-done" :task "b") (:kind "complete" :task "b") (:kind "fail-chunk" :chunk "ch1" :reason "r") (:kind "restart-chunk" :chunk "ch1") (:kind "restart-chunk" :chunk "ch1"))) :expected-output (:chunks (:ch1 "building" :ch2 "pending") :codes ("S012")))
(fixture "parent waits for child verified" :input (:suite "tests/data/t3/exec/nested" :events ((:kind "start" :task "x") (:kind "report-done" :task "x") (:kind "complete" :task "x") (:kind "start" :task "y") (:kind "report-done" :task "y") (:kind "complete" :task "y"))) :expected-output (:chunks (:inner "verifying" :outer "building") :codes ()))
(fixture "parent with only sub-chunks builds" :input (:suite "tests/data/t3/plan-nested" :events ((:kind "start" :task "f-a"))) :expected-output (:chunks (:c-m1 "building" :c-s1 "building" :c-s2 "pending") :codes ()) :notes "c-m1 has no direct members, only sub-chunks c-s1 and c-s2 (dc-fix6-b)")
(fixture "tier holding a build module verifies" :input (:suite "tests/data/t3/plan-build-module" :events ((:kind "start" :task "c-b") (:kind "report-done" :task "c-b") (:kind "complete" :task "c-b") (:kind "record-evidence" :chunk "c-m1" :check 1 :ok true :detail "d") (:kind "record-evidence" :chunk "c-m1" :check 2 :ok true :detail "d") (:kind "record-evidence" :chunk "c-m1" :check 3 :ok true :detail "d") (:kind "record-evidence" :chunk "c-m1" :check 4 :ok true :detail "d") (:kind "record-evidence" :chunk "c-m1" :check 5 :ok true :detail "d") (:kind "record-evidence" :chunk "c-m1" :check 6 :ok true :detail "d") (:kind "record-evidence" :chunk "c-m1" :check 7 :ok true :detail "d") (:kind "verify-chunk" :chunk "c-m1"))) :expected-output (:chunks (:c-m1 "verified") :codes ()) :notes "the build module c-b is a member task of tier c-m1, not an empty sub-chunk, so the whole tier reaches verifying and then verified (dc-fix6-b)")
(fixture "parent blocked on child boundary break" :input (:suite "tests/data/t3/exec/nested" :events ((:kind "break-contract" :contract "x" :reason "r"))) :expected-output (:chunks (:inner "pending" :outer "blocked") :codes ()))
(fixture "unknown chunk" :input (:suite "tests/data/t3/exec/abc" :events ((:kind "verify-chunk" :chunk "zz"))) :expected-output (:chunks (:ch1 "pending" :ch2 "pending") :codes ("S003")))
(fixture "missing field" :input (:suite "tests/data/t3/exec/abc" :events ((:kind "verify-chunk"))) :expected-output (:chunks (:ch1 "pending" :ch2 "pending") :codes ("S014")))
(fixture "events must be dicts" :input (:suite "tests/data/t3/exec/abc" :events (7)) :expected-error TypeError)
```

Contract `f-newly-ready`:
```lisp
(fixture "only new ones" :input (:suite "tests/data/t3/exec/abc" :events ((:kind "start" :task "a") (:kind "report-done" :task "a") (:kind "complete" :task "a"))) :expected-output ("b") :notes "adapter compares the state before and after the last event")
(fixture "states must be dicts" :input (:suite nil :events ()) :expected-error TypeError :notes "adapter passes None for both states")
```

Contract `f-visible-outputs`:
```lisp
(fixture "hidden until chunk verified" :input (:suite "tests/data/t3/exec/abc" :events ((:kind "start" :task "a") (:kind "report-done" :task "a") (:kind "complete" :task "a"))) :expected-output ())
(fixture "state must be a dict" :input (:suite nil :events ()) :expected-error TypeError)
```

Contract `f-verify-state`:
```lisp
(fixture "manual block is consistent" :input (:suite "tests/data/t3/exec/abc" :state "tests/data/t3/exec/states/manual-block.tdg") :expected-output () :notes "manual-block.tdg: b blocked by (\"manual\") after a block event with reason")
(fixture "consistent" :input (:suite "tests/data/t3/exec/abc" :state "tests/data/t3/exec/states/clean.tdg") :expected-output () :notes "each state file is a valid abc state with one defect: clean.tdg is apply-event output after start, report-done, complete of a; blocked-frozen.tdg has b blocked by (\"a\") with a frozen and completed; rollup.tdg has ch1 verified while b is pending; orphan.tdg lists member zz in ch1; noStart.tdg has a in_progress with started-at null")
(fixture "blocked on frozen" :input (:suite "tests/data/t3/exec/abc" :state "tests/data/t3/exec/states/blocked-frozen.tdg") :expected-output ((Diagnostic :code "S020" :severity error :subject "b")))
(fixture "rollup mismatch" :input (:suite "tests/data/t3/exec/abc" :state "tests/data/t3/exec/states/rollup.tdg") :expected-output ((Diagnostic :code "S021" :severity error :subject "ch1")))
(fixture "orphan member" :input (:suite "tests/data/t3/exec/abc" :state "tests/data/t3/exec/states/orphan.tdg") :expected-output ((Diagnostic :code "S022" :severity error :subject "ch1 zz")))
(fixture "in progress without start" :input (:suite "tests/data/t3/exec/abc" :state "tests/data/t3/exec/states/noStart.tdg") :expected-output ((Diagnostic :code "S023" :severity error :subject "a")))
(fixture "state must be a dict" :input (:suite "tests/data/t3/exec/abc" :state nil) :expected-error TypeError)
```

Contract `f-resume`:
```lisp
(fixture "in progress reset" :input (:suite "tests/data/t3/exec/abc" :events ((:kind "start" :task "a"))) :expected-output (:attempts 0 :status "ready") :notes "adapter resumes after the events and returns task a's attempts and status")
(fixture "state must be a dict" :input (:suite nil :events ()) :expected-error TypeError)
```

Contract `f-reconcile`:
```lisp
(fixture "overdue worker" :input (:suite "tests/data/t3/exec/abc" :events ((:kind "dispatch" :task "a" :worker "w1" :window-seconds 60) (:kind "start" :task "a")) :live () :elapsed 120) :expected-output ((Diagnostic :code "S030" :severity warning :subject "a")) :notes "adapter calls reconcile with now = the last event time plus :elapsed seconds")
(fixture "live worker" :input (:suite "tests/data/t3/exec/abc" :events ((:kind "dispatch" :task "a" :worker "w1" :window-seconds 60) (:kind "start" :task "a")) :live ("w1") :elapsed 120) :expected-output ())
(fixture "within window" :input (:suite "tests/data/t3/exec/abc" :events ((:kind "dispatch" :task "a" :worker "w1" :window-seconds 60) (:kind "start" :task "a")) :live () :elapsed 30) :expected-output ())
(fixture "live must be a list" :input (:suite "tests/data/t3/exec/abc" :events () :live "w1" :elapsed 0) :expected-error TypeError)
```

Contract `f-preflight`:
```lisp
(fixture "enforced blocks" :input (:suite "tests/data/t3/exec/abc" :mode "enforced") :expected-output ((Diagnostic :code "S042" :severity error :subject "ch1 b") (Diagnostic :code "S043" :severity error :subject "a")) :notes "adapter uses new-state output and defaults() with enforcement mode :mode")
(fixture "spec-only warns" :input (:suite "tests/data/t3/exec/abc" :mode "spec-only") :expected-output ((Diagnostic :code "S042" :severity warning :subject "ch1 b") (Diagnostic :code "S043" :severity warning :subject "a")))
(fixture "no state" :input (:suite "tests/data/t3/exec/abc" :mode "enforced" :no-state true) :expected-output ((Diagnostic :code "S040" :severity error :subject "state")))
(fixture "manifest must be a dict" :input (:suite "tests/data/t3/exec/abc" :mode nil :raw-manifest 1) :expected-error TypeError)
```

Contract `f-replay-events`:
```lisp
(fixture "reconstruct equals live" :input (:suite "tests/data/t3/exec/abc" :events ((:kind "start" :task "a") (:kind "report-done" :task "a") (:kind "complete" :task "a"))) :expected-output "SAME" :notes "adapter replays the events log of the live state and returns SAME when the tasks, chunks, contracts and evidence equal the live state's, else DIFFERS")
(fixture "events must be a list" :input (:suite "tests/data/t3/exec/abc" :events nil :raw 3) :expected-error TypeError)
```

## Semantic Conventions
- `cv-time` (timezone): Timestamps are UTC ISO 8601 with a Z suffix.
- `cv-encoding` (encoding): All text is UTF-8; canonical forms end without a trailing newline.
- `cv-index` (index-base): Line and column numbers are 1-based.
- `cv-build-language` (other): Language: Hy 1.3.1 on Python 3.9 or later. The runtime dependency closure is hy==1.3.1 only; tests use pytest. Add no other dependency.
- `cv-build-package` (other): Package taskdagger in src layout: each module is the file NAME.hy in the taskdagger package folder under src. Import Hy before importing any .hy module from Python.
- `cv-build-adapters` (other): A fixture :entry pkg.mod:name names a Hy function, name hy-mangled (kind-of becomes kind_of). Adapters live at tests/adapters/MODULE.hy (MODULE is the module name with - replaced by _), one per module, owned by that module's builder.
- `cv-build-fixture-input` (other): A fixture :input is a keyword plist passed as keyword arguments to the :entry (keys hy-mangled; () means no arguments). true and false become bools, nil None, keyword-only lists dicts, other lists lists; other atoms stay nodes.
- `cv-build-fixture-compare` (other): Results compare as data: the result goes through to-data (None to nil, bool to true or false, list and tuple to list, dict to a sorted plist, dataclass to (TypeName :field value ...), Diagnostic to (Diagnostic :code :severity :subject) with :subject omitted when None) and is compared as canonical text with :expected-output. A list made only of Diagnostic forms compares as a multiset.
- `cv-build-fixture-error` (other): An :expected-error names the exception class, optionally with a code: (ReadError "R002") means class name ReadError and .code equal to R002. An adapter never raises itself; it passes error inputs straight to the function under test.
- `cv-build-paths` (other): Paths are relative to the project folder that holds the suite root and the package. Test data lives under tests/data/tN/ (N the tier) and is created by the first task whose fixtures name it. No file contains an absolute or home path.
- `cv-build-short-hash` (other): Short hashes are 16 hex characters, the first 16 of the full sha256.
- `cv-build-tests` (other): Unit tests run from the project folder with .venv/bin/python -m pytest TEST-PATH. Run sh tools/venv.sh once first: it creates .venv with hy 1.3.1 and pytest and editable-installs the package.
- `cv-build-report` (other): A unit's report goes to build/reports/TASK-ID.md: first line done or stuck, then the files written, the acceptance commands' output and, when stuck, every blocker found, not just the first.
Where a convention and a contract in the work order disagree, the contract governs, and the disagreement is a defect in one of them: report stuck rather than resolving it yourself, because a silent resolution hides the defect until integration.

## How-Nots
- `hn-trust-report`: v2 let a task be completed twice without being started and counted it twice (BG-002). A task moves only by a legal transition, and done requires reported evidence.
- `hn-verify-unrun`: v2 chunk-verify set both checks to passed without running anything (BG-010), even with a broken boundary.
- `hn-unlocked`: Several workers saving state at once lost updates in v2.

## Composability Requirements
- Composability is structural, not cosmetic: single responsibility, independently testable, dependencies injected, state separate from computation, helpers extractable. The contract is the complexity budget.

## Testing Requirements
Test path: tests/t3/test_state.py
- Tests are part of this task, not a follow-up: the task is not done until they pass. They cover only this task's own artifacts (src/taskdagger/state.hy, tests/adapters/state.hy).
- Test scope: assert over your own artifacts only. Do not scan directories other tasks will write into: a test that asserts the exact contents of a shared directory fails the moment a later task adds a file. Where you own a repo-wide invariant (a layout contract), assert the invariant (superset, boundary), not a snapshot of current contents.
- The contract fixtures are the floor of your test suite, not the ceiling: beyond them, write unit tests for internal correctness, meaning state transitions, side effects, sub-component interactions and semantic alignment with the conventions.
- Prefer tests that set up a realistic condition with exactly one provably correct outcome, so any deviation, from any failure mode anticipated or not, registers as a failure: one correct alignment state, infinitely many detectable wrongs. Avoid tests that only check whether one specific thing went wrong one specific way.

## Write Safety
- Write existing files atomically: write a temporary file, then rename it.
- If write, swap and cleanup fit in one tool call, write atomically everywhere. If the swap needs a separate call, use atomic writes strategically: every tool call re-sends your whole context, so a separate swap roughly doubles the write's token cost; weigh your token, quota and context situation first.
- For a very large write that quota or tokens could cut off midway, split it into several smaller appends or parts, so an interruption loses one part, not the whole operation.

## Chunk Context
- Chunk: `c-t3-exec`
- Members: `c-archive`, `c-manifest`, `c-state`, `c-store`
- Boundary contracts: none
- Cross-chunk stubs consumed: none
- Verification task: `i-t3-exec`

## Files
This order is generated from the tree alone, so it lists no file: read each artifact before you change it.

## Spec Citations
- wt-state
  text: Track task and chunk status through legal transitions only, with roll-up, contract break cascades, retries, evidence-backed verification, locked persistence and a consistency check.
  why chain: wt-state -> w-proof -> w-parallel
- w-proof
  text: A part is done when evidence shows it does what its contract says, not when its author says so. Every part is proven against its fixtures in isolation, and composition is proven again at each chunk and tier boundary.
- w-parallel
  text: Work that depends on other work should still start as soon as the interface between them is agreed. Freezing the contract, not finishing the upstream code, is what makes a task ready, so chains of dependent work become pools of parallel work.
- cv-records
  why: w-one-source and wt-tree: one records dir that the root names keeps every run record reachable from the root (dc-redo-tree).
  rule: ROOT/.taskdagger in any contract means RECORDS, the directory the root's (records :dir ...) names, default .taskdagger (resolved from the root by records-dir). Records are id-keyed s-expression files written by the tool, never authored and never JSON.
- dc-fix6-A
  chose: maturity-in-record-and-runnable-tree
  why: Fix round 6, group A (build/review/r6a.md all findings, r6d blocker 1, r6c-5, r6c-7; shared decisions S1, S2, S5 of the fix6 brief, executor). Contracts are compiled from the one tree and locked to it (wt-expand, 09:48), so their gate outcomes live in the freeze record the gate writes, and the record holds the whole expanded contract's digest; the tree's predicates and citations are code and run (09:41); conventions trace to a type 0 or need node (10:21).
- dc-fix6-D
  chose: cli-runs-from-the-project-folder
  why: Fix round 6, group D (reviews r6d; brief shared decision S3): the CLI runs from the project directory, finds the root at ./design/suite.tdg else ./suite.tdg, and resolves path arguments against the working directory; only tree-internal defaults are root-relative (dc-suite-root keeps the design folder as the root). The rest closes the end-to-end journey r6d walked: a legacy dag.json reaches a build, lint refuses what every command refuses, evidence is checked against its subject, and pack carries the run records.
- dc-fix6-b
  chose: plan-state-and-work-orders-follow-the-tree
  why: Fix round 6, group B (reviews r6b-1 to r6b-10, executor brief fix6). Each item restores what the contract or type 0's rulings already said: the lifecycle closes on the project's own design, work-order prose comes from tree nodes (2026-12-23 09:48 and 09:52), paths and settings come from the project folder, the root's records dir and the project's manifest, and the why reaches the worker.
- dc-granularity
  chose: decompose-by-default
  why: Every unit with nontrivial logic gets its own contract; quality_metric below the threshold is a warning, not a split gate; a dense cut means find a narrower waist.
  type 0 source: claude.ai chat aad05add (Python LSP integration), 2026-10-26 t40 and t42, Taskdagger Revisions artifact section 2
  type 0 quote: "rock solid clean code which is endlessly reusable and easily debuggable would more than offset the contract size, even if it were larger than the code output itself"
- dc-loader-forms
  chose: inject-forms
  why: c-loader exposes load-forms(dict name -> list of nodes); load-suite and load-texts call it. The CLI's legacy path calls bridge load-json-forms, then load-forms.
- dc-reneg-build1
  chose: contracts-follow-build-round-1
  why: Renegotiated 2026-12-23 after build round 1 of the redo (frozen, broken, re-frozen). Each choice follows the user's rulings: project forms are macros in the tree and must load, expand and lint (09:41, 09:48); the tree root reaches views at the package root (dc-redo-tree); tier direction holds by injection (dc-tier-direction).
- dc-reneg-build6
  chose: consumers-read-the-expansion
  why: Renegotiated 2026-12-24 for the last gap between the design and type 0's ruling that the spec compiles directly into contracts, locked to the spec (2026-12-23 09:48): only the freeze read the expanded model, so after the move to macro source the CLI would see no contracts (build/reports m-contracts-to-source.md, i-t5-surface.md; frozen, broken, re-frozen). c-expand gains expanded (moved from c-freeze-assembly) and load-expanded; every reader of contracts or of the tree for derived output loads through load-expanded.
- dc-settings
  chose: dotted-settings-from-c-manifest
  why: Settings are read only through c-manifest get-setting(manifest, 'a.b'); keys: readiness, enforcement.mode (spec-only|validated|enforced, default validated), enforcement.chunk-gate (default contract), enforcement.start-on-observed (default false), quality.threshold (int 0..100, default 50, from v2's 0.5).
- dc-tier-direction
  chose: inject-upward-dependencies
  why: A lower tier never imports a higher one. Converters, settings and clocks are passed in as parameters; the CLI wires them.
- dc-tiers
  chose: contains-children-are-tiers
  why: Every module contract in the project contract's :contains is a tier and a chunk; ordering only adds edges.
- wt-contracts
  text: Move contracts through observed, provisional, frozen and broken by legal transitions only; refuse to freeze a contract that fails the freeze gate, and explain each failure; promote observed contracts by fixtures or recorded ratification.
  why chain: wt-contracts -> w-parallel -> w-proof -> w-durable
- w-durable
  text: A contract outlives every implementation written for it. Fulfilled contracts are the durable unit of value: they can be cached, replayed and reused across projects, while implementations are disposable proofs that the contract can be met.
  type 0 source: claude.ai chat aad05add (Python LSP integration), 2026-10-26 t42, Taskdagger Revisions artifact section 1
  type 0 quote: "rock solid clean code which is endlessly reusable and easily debuggable would more than offset the contract size"
- wt-expand
  text: Load the tree by walking from the root, macro-expand it, and produce every contract with its fixtures, every fixture stub, every work-order section and every generated doc from the expansion; hash the canonical expanded output for identity and the freeze; fail lint when any expansion output was edited by hand.
  why chain: wt-expand -> w-one-source -> w-why-survives -> w-checkable
  type 0 source: this channel, 2026-12-23 09:48
  type 0 quote: "LOCKED TO THE SPEC ITSELF AND COMPILE DIRECTLY TO FUCKING CONTRACTS"
- w-one-source
  text: When the design, the contracts and the build plan live in separate documents they drift apart, and nothing notices. One tree holds all three, so the plan is derived from the design and cannot disagree with it.
  type 0 source: cbtdag session Session handoff setup, 2026-09-08
  type 0 quote: "writing multiple versions of the data is stupid, it should be one conceptual object which can be traversed"
- w-why-survives
  text: The what is derived from the why, and the how from the what. With the reasons intact, a lost design or a lost plan can be rebuilt; without them nothing can. Reasons, rejected options and their revisit conditions are recorded as first-class parts of the tree and are never generated.
  type 0 source: claude.ai chat 94999792 (Spec linter for citation verification) t24, 2026-10-17
  type 0 quote: "the how is derived from the what, and the what is derived from the why ... with the why, everything else can be rederived"
- w-checkable
  text: Specs fail quietly when their statements cannot be checked: undefined terms, dangling references, claims with no source, prose that names fields the schema lacks. Every statement in the tree is addressable and every reference is checked by code.
- wt-manifest
  text: Load and validate manifests with defaults, profiles and an override order; expose enforcement mode, limits, human gates and providers.
  why chain: wt-manifest -> w-portable -> w-proof
- w-portable
  text: Work must be movable and reusable anywhere: no hard-coded home paths, every unit self-contained, every dependency declared.
  type 0 source: type 0 saved memory (stated)
  type 0 quote: "Portability always: no hardcoded home paths, self-contained units"
- wt-model
  text: Load a suite into one typed tree with a single id namespace, collecting every error with its file, line and column instead of stopping at the first.
  why chain: wt-model -> w-checkable -> w-one-source
- wt-plan
  text: Derive tasks, dependency edges, chunks and tiers from the project contract's ordering and bindings, and validate the plan: no cycles, every task has a test path and unique artifacts, every tier has an integration task, chunk invariants hold, phases never depend on later phases.
  why chain: wt-plan -> w-one-source -> w-parallel
- wt-read
  text: Read .tdg files into position-tagged nodes under one grammar both an in-house reader and Hy's reader accept, and write any node back in canonical form whose SHA-256 is its identity. Reading never decides whether a form may be evaluated: every form is code that Hy can evaluate and macro-expand.
  why chain: wt-read -> w-one-source -> w-agent-first -> w-checkable
- w-agent-first
  text: Almost every file this system reads or writes is read by an agent, not a person. Formats are built for exact parsing and low token cost; human-facing documents are generated from them.
  type 0 source: type 0 saved memory (stated)
  type 0 quote: "Formats agents read/write optimized for token efficiency and AI ergonomics, not humans"
- wt-ready
  text: Compute which tasks may start under parallel, sequential or hybrid readiness and the contract, stub or verified chunk gate.
  why chain: wt-ready -> w-parallel
- wt-tree
  text: Hold a suite as one tree reached from one root form: load it by walking from the root, report any file the root does not reach, pack the whole tree into one literal s-expression file and unpack it back, render every human-facing view from it, and keep run records as id-keyed s-expressions the root points to.
  why chain: wt-tree -> w-one-source -> w-why-survives -> w-agent-first
  type 0 source: cbtdag session Session handoff setup, 2026-09-08
  type 0 quote: "writing multiple versions of the data is stupid, it should be one conceptual object which can be traversed"
- wt-vocab
  text: Define the base language: every base form, its positional arguments and its typed fields, shipped with the tool, with a base macro per form; check any node against a type. Project forms are macro definitions in the tree.
  why chain: wt-vocab -> w-checkable -> w-one-source
- wk-02
  text: 'taskdagger lint --suite greeter' reads every .tdg file with the in-house reader, checks each form against the vocabulary, and builds one tree. A typo ':fro (w1)' is reported as V006 with file, line and column, and the run still lists every other finding.
- wk-04
  text: Module contracts c-format and c-print are written with function contracts f-format-name (happy: (:name "ada") gives "Ada"; error: (:name 5) raises TypeError). freeze-check passes; freeze records hash-v2; generate-stub writes a stub that returns "Ada" for that input so c-print can build first.
- wk-05
  text: plan.tdg holds the project contract with (sequence c-format c-print). derive-plan gives two tiers with integration tasks i-format and i-print; check-plan is clean; the manifest sets enforcement.mode validated and quality.threshold 50, and get-setting reads them.
- wk-06
  text: new-state copies the settings into state.policy. Because f-format-name is frozen, ready-tasks returns both f-format-name and f-print-greeting at once: contract-gated parallelism. Each start is a legal transition; completing f-print-greeting needs its report-done first.
- wk-08
  text: Fixture runs are recorded as evidence. verify-chunk on c-format succeeds only after the chunk verification evidence S006 requires exists; archive-save stores f-format-name by hash with its evidence, and a later project's lookup returns hit.
- wk-13
  text: Before handing the design to reviewers, the user runs 'taskdagger pack --suite greeter --out greeter.tdgpack': one canonical s-expression file holding suite.tdg and every file its :contains lists, comments included. A reviewer runs 'taskdagger unpack greeter.tdgpack --out review/' and gets the same files. 'taskdagger render-views --check --suite greeter' reports nothing stale, so FEATURES.md and the prose view match the tree.
- wk-14
  text: The greeter suite defines one project macro, (macro fn-contract (ID SIG HAPPY) ...), in a file its root reaches, and writes f-format-name as a call to it. 'taskdagger expand --suite greeter' walks from the root, expands the call to base forms through the base language (its gloss renders, its (check ...) predicate runs, its citation evaluates to a verdict) and writes the contract, its fixture stub and its work-order section under the expansion dir. The user edits the generated contract by hand; 'taskdagger lint --suite greeter' reports L601 for that file, and re-running expand clears it.
- sc-greenfield
  text: A user starts a new project from a one-paragraph intent brief. scaffold-suite writes a suite that loads; the user adds whats, contracts and fixtures; lint reports each missing link until the tree is clean; freeze-check passes the boundary contracts; derive-plan gives tiers; ready lists the first wave; each worker gets a work order and reports done with tests; chunk verification records evidence; the bundle ships.
- sc-worker-lies
  text: A worker reports a task complete without having been started, then reports it again. The state machine refuses both moves with S001 (pending to completed is illegal), the chunk never reaches verifying, and verify-state shows no contradiction because nothing illegal was applied.
- sc-cycle
  text: A contract's ordering makes two tasks wait for each other. derive-plan keeps both tasks, check-plan reports P201 with the cycle path, and ready lists neither, so nothing silently stalls.
- sc-broken-boundary
  text: A provider discovers mid-build that a frozen boundary contract is wrong. break-contract blocks every consumer task that is not completed and flags the verified chunk; the contract is fixed through provisional back to frozen with a new hash; the consumers unblock and re-run against the new fixtures.
- sc-legacy
  text: A team brings a v2 dag.json with orchestrator-shaped contracts and old field names. The bridge normalises aliases, maps renegotiating to broken, keeps unknown keys in meta :legacy, and the same lint, plan and readiness run on it; converting back gives byte-identical canonical JSON.
- sc-big-suite
  text: A suite with 2,000 contracts and 10,000 fixtures loads, lints and derives its plan in one pass each, because every interpreter walks the same parsed tree once and graph checks are linear in nodes plus edges.
- sc-self-build
  text: taskdagger v3 is designed in its own format: this suite's contracts are checked by the code built from them, and a change to the vocabulary is itself a contract change that goes back through provisional, review and freeze.
- sc-stray-file
  text: A contributor drops notes.tdg into design/ without adding it to the root. The loader walks from design/suite.tdg, never sees notes.tdg as a member, and reports M010 naming it; nothing in it joins the tree silently. The contributor adds it to :contains or moves it out. Later the whole suite is packed into one file for review, unpacked into a scratch folder, and repacked to the same bytes; render-views --check confirms FEATURES.md and the errata still match the tree.
- sc-spec-compiles
  text: A project defines a macro for its repeated checker contracts in its tree and writes each checker as one short call. Expansion compiles every call into a full contract with fixtures, and the work orders and docs come out of the same expansion. A builder edits a generated contract by hand to make a test pass; lint re-expands the tree, finds the bytes differ and fails, so the fix has to go into the tree, where the contract is locked to the spec.

## Completion Protocol
Report exactly one of:
- DONE: a summary of what you built, the tests you ran and their result.
- STUCK: every blocker you found, not just the first, each with what you tried.
If the Semantic Conventions name a report file, write the report there.

