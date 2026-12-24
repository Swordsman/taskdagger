"Advisory re-chunking: proposes chunk boundaries along communities when a chunk's quality-metric is low."

(import dataclasses [dataclass]
        taskdagger.plan [Plan]
        taskdagger.graph :as graph)

(defclass [(dataclass :frozen True)] Proposal []
  "A suggested split of CHUNK (whose metric is METRIC) into GROUPS of member task ids."
  #^ str chunk
  #^ int metric
  #^ tuple groups)

(defn check-threshold [threshold]
  (when (or (isinstance threshold bool) (not (isinstance threshold int)) (< threshold 0) (> threshold 100))
    (setv e (ValueError f"P301: threshold must be an int 0..100, got {threshold !r}"))
    (setv e.code "P301")
    (raise e)))

(defn groups-of [plan chunk]
  "Communities over the bind and order edges among CHUNK's members."
  (setv ms (set chunk.members)
        es (sorted (set (gfor e plan.edges :if (and (in e.kind #("bind" "order")) (in e.src ms) (in e.dst ms))
                              #(e.src e.dst)))))
  (tuple (gfor g (graph.communities (sorted ms) es) (tuple g))))

(defn suggest-chunks [plan [threshold 50]]
  "One Proposal per chunk whose quality-metric is below THRESHOLD; never changes the plan."
  (when (not (isinstance plan Plan))
    (raise (TypeError f"suggest-chunks needs a Plan, got {(. (type plan) __name__)}")))
  (check-threshold threshold)
  (lfor [cid c] (sorted (.items plan.chunks)) :if (< c.quality-metric threshold)
        (Proposal cid c.quality-metric (groups-of plan c))))
