(import os
        re
        tempfile
        multiprocessing
        taskdagger.fsutil :as fs)

(defn resolve-rel [rel]
  "resolve-in-root against the current root, returned relative to it."
  (os.path.relpath (fs.resolve-in-root "." rel) (os.path.abspath ".")))

(defn atomic-write-roundtrip [text [subdir None] [mode None]]
  "atomic-write TEXT into a temp dir (optionally a SUBDIR of it) and read it back; with MODE the target exists first with that mode, which must survive."
  (with [d (tempfile.TemporaryDirectory)]
    (setv path (os.path.join d (or subdir "") "out.txt"))
    (when (is-not mode None)
      (with [f (open path "w")] (.write f "old"))
      (os.chmod path mode))
    (fs.atomic-write path text)
    (when (and (is-not mode None) (!= (& (. (os.stat path) st_mode) 0o7777) mode))
      (raise (AssertionError f"mode changed to {(oct (& (. (os.stat path) st_mode) 0o7777))}")))
    (with [f (open path :encoding "utf-8" :newline "")] (.read f))))

(defn hold-lock [path ready release]
  (with [_ (fs.locked path)]
    (.set ready)
    (.wait release 30)))

(defn lock-contention [hold [timeout 10.0]]
  "Acquire a lock, contended by a child process when HOLD; 'acquired' on success."
  (with [d (tempfile.TemporaryDirectory)]
    (setv path (os.path.join d "target")
          ctx (multiprocessing.get-context "fork")
          ready (.Event ctx)
          release (.Event ctx)
          child None)
    (when hold
      (setv child (.Process ctx :target hold-lock :args #(path ready release)))
      (.start child)
      (.wait ready 10))
    (try
      (with [_ (fs.locked path timeout)] "acquired")
      (finally
        (when child
          (.set release)
          (.join child 10))))))

(defn utc-now-shape [#** kwargs]
  "Whether utc-now output has the ISO Z shape; extra kwargs go straight to utc-now."
  (bool (re.fullmatch r"\d{4}-\d\d-\d\dT\d\d:\d\d:\d\dZ" (fs.utc-now #** kwargs))))
