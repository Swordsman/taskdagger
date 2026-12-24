(import os
        tempfile
        taskdagger.pack [pack-tree unpack-tree]
        taskdagger.loader [load-suite]
        taskdagger.expand [load-expanded]
        taskdagger.model [children]
        taskdagger.fixtures [run-contract entry-of])

(setv SELF-ENTRY "tests.adapters.t1:integration")

(defn leaves [model cid]
  "Leaf contracts under CID (itself when it has no children), in contains order."
  (setv kids (children model cid))
  (if kids
      (lfor k kids l (leaves model k.id) l)
      [(get model.index cid)]))

(defn tier-leaves [model tiers]
  "Leaves under TIERS, excluding this integration contract (running it would recurse)."
  (lfor t tiers l (leaves model t) :if (!= (entry-of l) SELF-ENTRY) l))

(defn pack-roundtrip [root]
  "() when pack-tree of an unpacked copy of ROOT equals pack-tree of ROOT, else [first differing path]."
  (setv packed (pack-tree root))
  (with [d (tempfile.TemporaryDirectory)]
    (setv out (os.path.join d (os.path.basename (os.path.normpath root))))
    (setv paths (unpack-tree packed out)
          again (pack-tree out)))
  (if (= again packed)
      []
      (lfor [a b] (zip (.split packed "(file ") (.split again "(file ")) :if (!= a b) (get (.split a "\"") 1))))

(defn integration [root [tiers None] [pack False]]
  "Without TIERS: V/M diagnostics of load-suite(ROOT). With TIERS: failing (id label) pairs of every leaf's fixtures.
  With PACK: pack-roundtrip of ROOT."
  (when pack (return (cut (pack-roundtrip root) 0 1)))
  (if (is tiers None)
      (lfor d (get (load-suite root) 1) :if (.startswith d.code #("V" "M")) d)
      (do (setv model (get (load-expanded root) 0))
          (lfor l (tier-leaves model tiers) e (run-contract model l.id) :if (not e.ok) [e.contract e.label]))))
