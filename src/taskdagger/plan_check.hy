"Validates a derived plan; collects every finding, never stops at the first."

(import taskdagger.diag [Diagnostic sort-diags]
        taskdagger.model [Model field children of-head headed? id-node?]
        taskdagger.graph :as graph
        taskdagger.plan [Plan])

(setv DEFAULT-THRESHOLD 50)

(defn diag [code severity message subject]
  (Diagnostic code severity message :subject subject))

(defn setting [manifest path default]
  "Value at dotted PATH of a manifest dict, else DEFAULT."
  (setv cur manifest)
  (for [k (.split path ".")]
    (if (and (isinstance cur dict) (in k cur)) (setv cur (get cur k)) (return default)))
  cur)

(defn pairs [plan]
  (sorted (set (gfor e plan.edges #(e.src e.dst)))))

;; ---------------------------------------------------------------- graph shape

(defn cycle-checks [plan]
  "P201 for a cycle, subject the closed path starting at its smallest id."
  (setv c (graph.find-cycle (list plan.tasks) (pairs plan)))
  (when (not c) (return []))
  (setv ring (cut c 0 -1)
        i (.index ring (min ring))
        path (+ (cut ring i None) (cut ring 0 i) [(min ring)]))
  [(diag "P201" "error" "dependency cycle" (.join " -> " path))])

(defn dangling-checks [plan]
  (lfor t (.values plan.tasks) d t.deps :if (not-in d plan.tasks)
        (diag "P202" "error" f"{t.id} depends on {d}, which is no task" f"{t.id} {d}")))

(defn ordering-ids [node]
  "Every id an ordering names, with repeats."
  (cond (id-node? node) [(str node)]
        (headed? node) (lfor x (cut node (if (= (str (get node 0)) "gate") 2 1) None) y (ordering-ids x) y)
        True []))

(defn placement-checks [model]
  "P203 for an id placed twice in one contract's ordering."
  (setv out [])
  (for [f (of-head model "contract")]
    (setv seen #{} twice [])
    (for [i (ordering-ids (field f "ordering"))]
      (when (and (in i seen) (not-in i twice)) (.append twice i))
      (.add seen i))
    (for [i twice] (.append out (diag "P203" "error" f"{i} placed twice in {f.id}'s ordering" i))))
  out)

;; ---------------------------------------------------------------- tasks

(defn task-checks [plan]
  "P204 test-path, P211/P217/P218 effort band, P215 test-only build task."
  (setv out [])
  (for [t (.values plan.tasks)]
    (when (not t.test-path)
      (.append out (diag "P204" "error" "missing or empty test-path" t.id)))
    (cond (is t.effort None) (.append out (diag "P211" "info" "effort absent" t.id))
          (< t.effort 1) (.append out (diag "P218" "error" f"effort {t.effort} below 1" t.id))
          (>= t.effort 5) (.append out (diag "P217" "warning" f"effort {t.effort}: split it" t.id)))
    (when (and (= t.kind "build") t.artifacts (all (gfor a t.artifacts (.startswith a "tests/"))))
      (.append out (diag "P215" "error" "build task whose artifacts are all tests" t.id))))
  out)

(defn artifact-checks [plan]
  (setv owners {})
  (for [t (.values plan.tasks) a (sorted (set t.artifacts))]
    (.append (.setdefault owners a []) t.id))
  (lfor [a ts] (sorted (.items owners)) :if (> (len ts) 1)
        (diag "P205" "error" (+ "artifact claimed by " (.join " " ts)) a)))

(defn container-count [model id]
  (len (lfor f (of-head model "contract") :if (in id (lfor c (children model f.id) c.id)) f)))

(defn chunk-membership-checks [model plan]
  "P207: a task in no chunk, or contained by two contracts."
  (lfor t (.values plan.tasks)
        :if (or (is t.chunk None) (> (container-count model t.id) 1))
        (diag "P207" "error" "task in no chunk or in two" t.id)))

(defn phase-order [model id]
  (setv f (when id (.get model.index id)))
  (when (and f (= f.head "phase"))
    (setv o (field f "order"))
    (when (isinstance o int) (int o))))

(defn phase-checks [model plan]
  "P212: a task depends on a task of a later phase."
  (setv out [])
  (for [t (.values plan.tasks) d t.deps :if (in d plan.tasks)]
    (setv mine (phase-order model t.phase) theirs (phase-order model (. (get plan.tasks d) phase)))
    (when (and (is-not mine None) (is-not theirs None) (> theirs mine))
      (.append out (diag "P212" "error" f"{t.id} depends on later-phase {d}" f"{t.id} {d}"))))
  out)

;; ---------------------------------------------------------------- tiers and chunks

(defn tier-checks [plan]
  "P206 tier without an integration task; P214 shared resources without an earlier-or-same scaffold."
  (setv out [] scaffold-seen False)
  (for [tier plan.tiers]
    (setv ts (lfor t (.values plan.tasks) :if (= t.tier tier) t))
    (when (any (gfor t ts (= t.kind "scaffold"))) (setv scaffold-seen True))
    (when (not (any (gfor t ts (= t.kind "integration"))))
      (.append out (diag "P206" "error" "tier has no integration task" tier)))
    (when (and (any (gfor t ts t.shared-resources)) (not scaffold-seen))
      (.append out (diag "P214" "error" "tier lacks a scaffold owner for its runtime closure" tier))))
  out)

(defn components [nodes links]
  "Number of connected components of NODES under undirected LINKS."
  (setv root (dfor n nodes n n))
  (defn find [n]
    (while (!= (get root n) n) (setv n (get root n)))
    n)
  (for [[a b] links] (setv (get root (find a)) (find b)))
  (len (set (map find nodes))))

(defn chunk-checks [plan threshold]
  "P208 disconnected chunk, P209 verification task as member, P210 low quality metric."
  (setv out [])
  (for [c (.values plan.chunks)]
    (setv v c.verification-task
          nodes (set (+ (list c.members) (if v [v] [])))
          links (+ (lfor m c.members :if v #(m v))
                   (lfor e plan.edges :if (and (in e.src nodes) (in e.dst nodes)) #(e.src e.dst))))
    (when (> (components nodes links) 1)
      (.append out (diag "P208" "error" "chunk members form more than one component" c.id)))
    (when (and v (in v c.members))
      (.append out (diag "P209" "error" f"verification task {v} is a member" c.id)))
    (when (< c.quality-metric threshold)
      (.append out (diag "P210" "warning" f"quality-metric {c.quality-metric} below {threshold}" c.id))))
  out)

(defn shared-checks [plan]
  "P213: two tasks sharing a resource with no path between them."
  (setv ps (pairs plan) ids (list plan.tasks)
        reach (dfor i ids i (set (graph.reachable ids ps i)))
        tasks (sorted (gfor t (.values plan.tasks) :if t.shared-resources t) :key (fn [t] t.id))
        out [])
  (for [[i a] (enumerate tasks) b (cut tasks (+ i 1) None)]
    (when (and (& (set a.shared-resources) (set b.shared-resources))
               (not-in b.id (get reach a.id)) (not-in a.id (get reach b.id)))
      (.append out (diag "P213" "warning" "shared resource without ordering" f"{a.id} {b.id}"))))
  out)

(defn boundary-checks [model plan manifest]
  "P216: a bind across chunks from a non-frozen contract into a parallel consumer."
  (setv default (setting manifest "readiness" "parallel") out [])
  (for [e plan.edges :if (and (= e.kind "bind") (in e.src plan.tasks) (in e.dst plan.tasks))]
    (setv s (get plan.tasks e.src) d (get plan.tasks e.dst)
          f (.get model.index e.src))
    (when (and (!= s.chunk d.chunk) f (!= (str (field f "maturity")) "frozen")
               (= (or d.readiness default) "parallel"))
      (.append out (diag "P216" "warning" f"boundary contract {e.src} not frozen" f"{e.src} {e.dst}"))))
  out)

;; ---------------------------------------------------------------- entry

(defn check-plan [model plan [manifest None]]
  "Every plan finding, sorted by sort-diags."
  (when (not (isinstance model Model))
    (raise (TypeError f"check-plan needs a Model, got {(. (type model) __name__)}")))
  (when (not (isinstance plan Plan))
    (raise (TypeError f"check-plan needs a Plan, got {(. (type plan) __name__)}")))
  (setv threshold (setting manifest "quality.threshold" DEFAULT-THRESHOLD))
  (sort-diags (+ (cycle-checks plan) (dangling-checks plan) (placement-checks model)
                 (task-checks plan) (artifact-checks plan) (tier-checks plan)
                 (chunk-membership-checks model plan) (chunk-checks plan threshold)
                 (phase-checks model plan) (shared-checks plan) (boundary-checks model plan manifest))))
