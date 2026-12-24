(import os shutil tempfile
        taskdagger.derive :as d
        taskdagger.loader [load-texts])

(defn view-body [kind text [template None] [whole False]]
  "Render KIND from TEXT; without WHOLE drop the two header lines."
  (setv [model _] (load-texts {"suite.tdg" text})
        r (d.render-view model kind #() template))
  (if whole r (.join "\n" (cut (.split r "\n") 2 None))))

(defn copy-root [root dst]
  (if (os.path.isdir root) (do (shutil.copytree root dst) dst) root))

(defn write-views-tmp [root]
  (with [t (tempfile.TemporaryDirectory)]
    (d.write-views (copy-root root (os.path.join t "r")))))

(defn mutate [root op]
  (setv [verb p] [(str (get op 0)) (os.path.join root (str (get op 1)))])
  (cond (= verb "edit") (with [f (open p "a" :encoding "utf-8")] (.write f "edited\n"))
        (= verb "delete") (os.remove p)))

(defn check-views-tmp [root [mutate None]]
  (with [t (tempfile.TemporaryDirectory)]
    (setv r (copy-root root (os.path.join t "r")))
    (when (os.path.isdir r) (d.write-views r))
    (when (is-not mutate None) ((get (globals) "mutate") r mutate))
    (d.check-views r)))

(defn rendered-units [root]
  "(:paths SORTED :units LINES) of rendered(ROOT): the rendered paths and every 'Build units' or tier line of its views."
  (setv [out _] (d.rendered root))
  {"paths" (sorted out)
   "units" (lfor [_ t] (sorted (.items out)) l (.splitlines t) :if (or (.startswith l "Build units") (.startswith l "- 1.")) l)})
