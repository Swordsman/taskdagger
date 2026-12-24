(import taskdagger.seams [suggest-chunks]
        taskdagger.plan [derive-plan]
        taskdagger.expand [load-expanded])

(defn seams-of [root [threshold 50]]
  (suggest-chunks (get (derive-plan (get (load-expanded root) 0)) 0) threshold))
