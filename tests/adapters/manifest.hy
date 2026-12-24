(import os
        tempfile
        hy
        taskdagger.manifest :as mf)

(defn manifest-defaults-pick []
  (setv d (mf.defaults))
  {"chunk-gate" (mf.get-setting d "enforcement.chunk-gate") "mode" (mf.get-setting d "enforcement.mode")
   "retry-max" (mf.get-setting d "retry.max") "threshold" (mf.get-setting d "quality.threshold")
   "worker-wash" (mf.get-setting d "wash.worker")})

(defn manifest-get-setting [keys]
  (lfor k keys (mf.get-setting (mf.defaults) k)))

(defn load-result [root profile cli]
  (setv [m diags] (mf.load-manifest root profile cli))
  {"codes" (lfor d diags d.code) "retry-max" (mf.get-setting m "retry.max")})

(defn manifest-load-retry [[texts None] [profile None] [cli None] [root None]]
  (when (is-not root None) (return (load-result root profile cli)))
  (with [tmp (tempfile.TemporaryDirectory)]
    (setv d (os.path.join tmp ".taskdagger" "manifests"))
    (os.makedirs d)
    (setv items (or texts []))
    (for [i (range 0 (len items) 2)]
      (with [f (open (os.path.join d (get items i)) "w" :encoding "utf-8")]
        (.write f (get items (+ i 1)))))
    (load-result tmp profile cli)))

(defn manifest-validate-over-defaults [[patch None] [raw None]]
  (if (is-not raw None)
      (mf.validate-manifest raw)
      (mf.validate-manifest (mf.merge-layers [(mf.defaults) (or patch {})]))))

(defn manifest-task-settings [overrides task]
  (setv m (mf.defaults))
  (setv (get m "task-overrides") overrides)
  (setv s (mf.task-settings m task))
  {"drone" (get s "drone") "retry-max" (get s "retry-max") "wash" (get s "wash")})

(defn manifest-human-gates [patterns ids]
  (setv m (mf.defaults))
  (setv (get m "human-gates") (lfor p patterns {"pattern" p}))
  (mf.human-gates m ids))

(defn manifest-file-index [root include entries]
  (setv m (mf.defaults))
  (setv (get m "file-index") {"enabled" True "include" include
                              "entries" (dfor p entries p {"identity" p "purpose" "test" "connections" []})})
  (mf.check-file-index m root))
