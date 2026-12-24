(import os
        tempfile
        taskdagger.scaffold :as sc
        taskdagger.expand [load-expanded]
        taskdagger.lint [lint]
        taskdagger.nodes [Kw])

(defn errors [diags] (len (lfor d diags :if (= d.severity "error") d)))

(defn scaffold-tmp [brief [occupied False]]
  (with [tmp (tempfile.TemporaryDirectory)]
    (when occupied
      (with [f (open (os.path.join tmp "x.txt") "w")] (.write f "x")))
    (setv files (sc.scaffold-suite (str brief) tmp)
          [m load-diags] (load-expanded (os.path.join tmp "design"))
          lint-diags (get (lint m :load-diagnostics load-diags) 1))
    ;; an ordered plist, not a dict: the fixture lists :load-errors before :lint-errors
    [(Kw "files") files (Kw "load-errors") (errors load-diags) (Kw "lint-errors") (errors lint-diags)
     (Kw "whys") (lfor f m.forms :if (= f.head "why") f.id)]))
