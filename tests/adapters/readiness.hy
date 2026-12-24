(import taskdagger.readiness [ready-tasks]
        taskdagger.plan [derive-plan]
        taskdagger.expand [load-expanded])

;; c-manifest defaults() and c-state new-state belong to a later tier; these are their documented policy defaults.
(setv POLICY-DEFAULTS {"readiness" "parallel" "chunk-gate" "contract" "mode" "validated" "start-on-observed" False})

(defn make-state [plan [frozen #()] [observed #()] [stubs #()] [completed #()] [chunks #()] [policy None] [omit #()]]
  {"tasks" (dfor i plan.tasks :if (not-in i omit) i {"status" (if (in i completed) "completed" "pending")})
   "contracts" (dfor i plan.tasks i {"maturity" (cond (in i frozen) "frozen" (in i observed) "observed" True "provisional")
                                    "stub" (in i stubs)})
   "chunks" (dfor c plan.chunks c {"status" (.get (dict (lfor [k v] chunks #(k v))) c "pending")})
   "policy" (| POLICY-DEFAULTS (dfor [k v] (.items (or policy {})) (.replace k "_" "-") v))})

(defn ready-from-lists [root #** kw]
  (setv plan (get (derive-plan (get (load-expanded root) 0)) 0))
  (ready-tasks plan (make-state plan #** kw)))
