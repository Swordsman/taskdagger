(import os
        shutil
        tempfile
        taskdagger.loader [load-suite]
        taskdagger.expand [collect-macros expand-tree]
        taskdagger.lint-expansion [check-expansion])

(defn fake-generator [model]
  "Stand-ins for a work-order section and a stub."
  {"wo/f-a.md" "# f-a\n" "gen/stubs/f-a.py" "# stub f-a\n"})

(setv GENERATORS #(fake-generator))

(defn write-expansion [root]
  "Write a fresh expansion (core plus the fake generator) under ROOT."
  (setv [model _] (load-suite root)
        [table _] (collect-macros model))
  (for [[p t] (.items (. (expand-tree model table GENERATORS) outputs))]
    (setv full (os.path.join root p))
    (os.makedirs (os.path.dirname full) :exist-ok True)
    (with [h (open full "w" :encoding "utf-8" :newline "")] (.write h t))))

(defn apply-step [root step]
  "(edit P) appends a space, (delete P) removes P, (add P) creates P."
  (setv [op p] [(str (get step 0)) (os.path.join root (str (get step 1)))])
  (cond (= op "edit") (with [h (open p "a" :encoding "utf-8")] (.write h " "))
        (= op "delete") (os.remove p)
        (= op "add") (with [h (open p "w" :encoding "utf-8")] (.write h "x\n"))))

(defn check-tmp [root [mutate None] [generators True]]
  "check-expansion on a fresh temp copy of ROOT, after the MUTATE step; with GENERATORS false the check runs with none."
  (when (not (os.path.isdir root))
    (return (check-expansion root GENERATORS)))
  (with [d (tempfile.TemporaryDirectory)]
    (setv tmp (os.path.join d "suite"))
    (shutil.copytree root tmp)
    (write-expansion tmp)
    (when mutate (apply-step tmp mutate))
    (check-expansion tmp (if generators GENERATORS #()))))
