(import importlib
        taskdagger.loader [load-texts])

(defn texts-dict [texts]
  "Flat list name text name text ... as a dict."
  (dfor i (range 0 (len texts) 2) (get texts i) (get texts (+ i 1))))

(defn check-codes [module texts [only None] [reserved None]]
  "Diagnostics of taskdagger.MODULE's check over TEXTS, kept to the codes in ONLY when given."
  (setv model (get (load-texts (texts-dict texts)) 0)
        mod (importlib.import-module f"taskdagger.{module}")
        diags (if (is reserved None) (mod.check model) (mod.check model (tuple reserved))))
  (if (is only None) diags (lfor d diags :if (in d.code only) d)))
