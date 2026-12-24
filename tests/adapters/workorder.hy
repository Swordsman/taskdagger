(import os
        shutil
        tempfile
        taskdagger.workorder :as wo
        taskdagger.expand [load-expanded]
        taskdagger.plan [derive-plan]
        taskdagger.manifest [defaults]
        taskdagger.nodes [Kw])

(setv CLOCK "2026-12-22T00:00:00Z")

(defn order-text [suite task [template None]]
  (setv m (get (load-expanded (str suite)) 0) p (get (derive-plan m) 0))
  (wo.generate-work-order m p (str task) (defaults) :now CLOCK :template (if (is template None) None (str template))))

(defn headings [text]
  (lfor l (.splitlines text) :if (.startswith l "## ") (cut l 3 None)))

(defn section-lines [text name]
  (setv [_ secs] (wo.split-sections text))
  (lfor [h body] secs :if (= h name) l body :if (.strip l) l))

(defn work-order-headings [suite task [section None] [template None]]
  "H2 headings (or SECTION's non-empty lines) of TASK's order; TEMPLATE, when given, is the work-order template text."
  (setv text (order-text suite task template))
  (if section (section-lines text section) (headings text)))

(defn split-headings [[suite None] [task None] [text None]]
  (setv [impl tests] (wo.split-adversarial (if (is-not text None) text (order-text suite task))))
  [[(Kw "implementation") (headings impl)] [(Kw "tests") (headings tests)]])

(defn gate-question-codes [suite id]
  (wo.gate-questions (get (load-expanded (str suite)) 0) (str id)))

(defn write-work-order-tmp [task text [root None]]
  "ROOT, when given, is copied into the temporary root first, so its records dir applies."
  (with [tmp (tempfile.TemporaryDirectory)]
    (when (is-not root None) (shutil.copytree (str root) tmp :dirs-exist-ok True))
    (setv p (wo.write-work-order tmp (str task) (str text)))
    (with [f (open (os.path.join tmp p) :encoding "utf-8")]
      (setv same (= (.read f) (str text))))
    [(Kw "path") p (Kw "same-text") same]))

(defn work-order-paths [[suite None] [raw None] [task None] [section None]]
  "(:paths SORTED :index-rows N :stamped BOOL) of work-orders over the expanded SUITE and its plan; RAW goes straight in.
  With TASK and SECTION: that section's non-empty lines of TASK's order instead."
  (when (is suite None) (return (wo.work-orders raw None (defaults))))
  (when (is-not task None) (return (work-orders-headings suite task section)))
  (setv m (get (load-expanded (str suite)) 0) p (get (derive-plan m) 0) out (wo.work-orders m p (defaults)))
  {"paths" (sorted out)
   "index-rows" (len (lfor l (.splitlines (get out "index.md")) :if (.startswith l "| ") :if (not (.startswith l "| Tier")) l))
   "stamped" (all (gfor [k t] (.items out) :if (!= k "index.md") (in "\nGenerated: suite " t)))})

(defn work-orders-headings [suite task [section None]]
  "Headings (or SECTION's non-empty lines) of TASK's order as work-orders generates it, from the tree alone."
  (setv m (get (load-expanded (str suite)) 0) p (get (derive-plan m) 0) out (wo.work-orders m p (defaults))
        text (next (gfor [k t] (.items out) :if (.endswith k f"/{task}.md") t)))
  (if section (section-lines text section) (headings text)))
