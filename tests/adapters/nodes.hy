(import taskdagger.nodes :as nodes)

(defn kind-of [[type None] [text None] [value None]]
  "node-kind of a node built from TYPE and TEXT, or of the raw VALUE."
  (nodes.node-kind (if type ((getattr nodes type) text) value)))
