(import taskdagger.views :as v
        taskdagger.loader [load-texts]
        taskdagger.plan [derive-plan])

(defn source-of [text view [no-plan False]]
  (setv m (get (load-texts {"s.tdg" text}) 0))
  (if (and (= view "build-dag") (not no-plan)) (get (derive-plan m) 0) m))

(defn graph-of-text [text view]
  (v.graph-of (source-of text view) view))

(defn view-of-text [text view [fmt "mermaid"] [no-plan False]]
  ((get {"mermaid" v.mermaid "dot" v.dot "ascii" v.ascii} fmt) (source-of text view no-plan) view))
