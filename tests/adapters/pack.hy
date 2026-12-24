(import tempfile
        os
        taskdagger.pack :as p
        taskdagger.reader [read-text]
        taskdagger.writer [write-canonical])

(defn pack-summary [root]
  (setv text (p.pack-tree root)
        form (get (read-text text) 0)
        files (lfor x form :if (and (isinstance x list) x (= (str (get x 0)) "file")) x))
  {"files" (lfor f files (str (get f 1)))
   "verbatim" (all (gfor f files (= (str (get f 2)) (with [h (open (os.path.join root (str (get f 1))) :encoding "utf-8" :newline "")] (.read h)))))
   "canonical" (= text (+ (write-canonical form) "\n"))})

(defn read-all [root paths]
  (lfor q paths (with [f (open (os.path.join root q) :encoding "utf-8" :newline "")] (.read f))))

(defn roundtrip [[root None] [text None] [records False]]
  "(:repack-equal B :same-bytes B) of packing ROOT and unpacking it; with :records true (:records PATHS :same-bytes B)
  for the run records the pack carried; with :text the unpacked paths of TEXT."
  (with [d (tempfile.TemporaryDirectory)]
    (setv out (os.path.join d "out"))
    (when (is root None) (return (p.unpack-tree text out)))
    (setv packed (p.pack-tree root)
          paths (p.unpack-tree packed out))
    (if records
        (do (setv recs (lfor [q _] (p.pack-records packed) q))
            {"records" recs "same-bytes" (= (read-all out recs) (read-all root recs))})
        {"repack-equal" (= (p.pack-tree out) packed)
         "same-bytes" (= (read-all out paths) (read-all root paths))})))
