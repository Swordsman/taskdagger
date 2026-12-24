(import os
        taskdagger.model :as m
        taskdagger.vocab [load-vocab]
        taskdagger.reader [read-text read-file]
        taskdagger.fsutil [find-suite-files])

(defn model-of-named [root named]
  "Model over NAMED (file -> nodes), built with the model's own constructors."
  (setv voc (load-vocab))
  (m.make-model root (list named)
                (lfor [f nodes] (.items named) x (m.collect-forms voc f nodes) x) voc))

(defn model-of-suite [suite]
  (model-of-named suite (dfor f (find-suite-files suite) f (read-file (os.path.join suite f)))))

(defn field-of [name [text None] [id None] [raw None]]
  "field of form ID in TEXT, or of RAW passed straight through."
  (if (is text None)
      (m.field raw name)
      (m.field (get (. (model-of-named "." {"t.tdg" (read-text text)}) index) id) name)))

(defn ids-of-text [text]
  (m.ids (get (read-text text) 0)))

(defn plist-of-text [text]
  (m.plist (get (read-text text) 0)))

(defn children-ids [suite id]
  (lfor f (m.children (model-of-suite suite) id) f.id))

(defn of-head-ids [suite head]
  (lfor f (m.of-head (model-of-suite suite) head) f.id))
