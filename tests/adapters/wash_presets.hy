(import os
        tempfile
        taskdagger.wash [Pass]
        taskdagger.wash_presets :as p
        taskdagger.wash_presets.v2_wash :as v2
        taskdagger.nodes [Kw])

(defn ordered [#* kvs]
  (lfor [i x] (enumerate kvs) (if (= (% i 2) 0) (Kw x) x)))

(defn preset-summary [name]
  (setv pr (p.load-preset name))
  (ordered "name" pr.name "has-prompt" (is-not pr.prompt-path None)))

(defn v2-closed-of [yields]
  (v2.v2-closed (tuple (gfor [i y] (enumerate yields) (Pass (+ i 1) 0 (int y))))))

(defn check-of [[name None] [text None] [raw None]]
  (cond (is-not raw None) (p.check-preset raw)
        (is-not name None) (p.check-preset (p.load-preset name))
        True (with [tmp (tempfile.TemporaryDirectory)]
               (setv path (os.path.join tmp "prompt.md"))
               (with [f (open path "w" :encoding "utf-8")] (.write f text))
               (p.check-preset (p.Preset "custom" path v2.run v2.parse-items)))))
