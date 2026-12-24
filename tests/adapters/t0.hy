(import os
        dataclasses [replace]
        taskdagger.fsutil [find-suite-files]
        taskdagger.reader [ReadError read-text]
        taskdagger.writer [WriteError write-canonical]
        taskdagger.hyreader [dual-check]
        taskdagger.diag [Diagnostic])

(defn round-trip-diags [nodes rel]
  "Diagnostics for nodes that do not read back from their canonical text."
  (setv out [])
  (for [n nodes]
    (try
      (when (!= (read-text (write-canonical n) rel) [n])
        (.append out (Diagnostic :code "R200" :severity "error" :subject rel :pos n.pos
                                 :message "canonical text does not read back to the same node")))
      (except [e WriteError]
        (.append out (Diagnostic :code e.code :severity "error" :subject rel :pos n.pos :message (str e))))))
  out)

(defn check-file [root rel]
  "Diagnostics for one suite file: read, canonical round trip, dual-check; subject = REL."
  (with [f (open (os.path.join root rel) :encoding "utf-8")]
    (setv text (.read f)))
  (try
    (setv nodes (read-text text rel))
    (except [e ReadError]
      (return [(Diagnostic :code e.code :severity "error" :subject rel :pos e.pos :message e.message)])))
  (+ (round-trip-diags nodes rel)
     (lfor d (dual-check text rel) (replace d :subject rel))))

(defn integration [root]
  "Every diagnostic over all .tdg files under ROOT."
  (lfor rel (find-suite-files root) d (check-file root rel) d))
