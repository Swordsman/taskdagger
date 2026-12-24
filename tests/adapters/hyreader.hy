(import taskdagger.hyreader :as hr
        taskdagger.nodes [node-kind])

(defn source-kinds [text]
  "node-kind of each item of the first form read-hy-source gives for TEXT."
  (lfor x (get (hr.read-hy-source text) 0) (node-kind x)))
