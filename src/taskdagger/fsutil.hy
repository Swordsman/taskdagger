"File system layout rules: suite discovery, root-relative paths, atomic writes, locks, clock."

(import os
        time
        fcntl
        tempfile
        contextlib [contextmanager]
        datetime [datetime timezone]
        pathlib [Path PurePosixPath])

(setv SKIP-DIRS #{"archive" "node_modules"}
      LOCK-POLL 0.05)

(defclass PathError [ValueError]
  "A path is absolute (F001) or escapes the root (F002)."
  (defn __init__ [self code message]
    (.__init__ (super) message)
    (setv self.code code)))

(defclass LockTimeout [TimeoutError]
  "A lock was not acquired within the timeout (F003)."
  (defn __init__ [self message]
    (.__init__ (super) message)
    (setv self.code "F003")))

(defn skip-dir? [name]
  (or (.startswith name ".") (in name SKIP-DIRS)))

(defn find-suite-files [root]
  "Sorted root-relative POSIX paths of every *.tdg under ROOT."
  (setv base (Path root))
  (when (not (.is-dir base))
    (raise (FileNotFoundError f"suite root not found: {root}")))
  (setv found [])
  (for [[dirpath dirnames filenames] (os.walk base)]
    (setv (cut dirnames None None) (sorted (gfor d dirnames :if (not (skip-dir? d)) d)))
    (for [f filenames :if (.endswith f ".tdg")]
      (.append found (.as-posix (.relative-to (/ (Path dirpath) f) base)))))
  (sorted found))

(defn resolve-in-root [root rel]
  "Absolute normalised path of REL inside ROOT; PathError F001 if absolute, F002 if it escapes."
  (when (or (.is-absolute (PurePosixPath rel)) (os.path.isabs rel))
    (raise (PathError "F001" f"absolute path not allowed: {rel}")))
  (setv base (os.path.normpath (os.path.abspath root))
        full (os.path.normpath (os.path.join base rel)))
  (when (not (= (os.path.commonpath [base full]) base))
    (raise (PathError "F002" f"path escapes root: {rel}")))
  full)

(defn current-umask []
  (setv m (os.umask 0))
  (os.umask m)
  m)

(defn target-mode [target]
  "Permission bits of the existing TARGET, else 0644 with the umask applied."
  (if (os.path.exists target)
      (& (. (os.stat target) st_mode) 0o7777)
      (& 0o644 (bnot (current-umask)))))

(defn fsync-dir [d]
  "fsync directory D so a rename in it is durable."
  (setv fd (os.open d os.O_RDONLY))
  (try (os.fsync fd) (finally (os.close fd))))

(defn atomic-write [path text]
  "Write TEXT (UTF-8) to PATH via temp file, fsync and os.replace, keeping the target's mode, then fsync the directory."
  (setv target (os.path.abspath path)
        [fd tmp] (tempfile.mkstemp :dir (os.path.dirname target)
                                   :prefix (+ "." (os.path.basename target) ".")
                                   :suffix ".tmp"))
  (try
    (with [f (os.fdopen fd "w" :encoding "utf-8" :newline "")]
      (.write f text)
      (.flush f)
      (os.fsync (.fileno f)))
    (os.chmod tmp (target-mode target))
    (os.replace tmp target)
    (fsync-dir (os.path.dirname target))
    (except [BaseException]
      (when (os.path.exists tmp) (os.unlink tmp))
      (raise)))
  None)

(defn try-flock [fd]
  "True when an exclusive non-blocking flock on FD succeeds."
  (try
    (fcntl.flock fd (| fcntl.LOCK_EX fcntl.LOCK_NB))
    True
    (except [BlockingIOError] False)))

(defn [contextmanager] locked [path [timeout 10.0]]
  "Hold an exclusive lock on PATH + '.lock'; LockTimeout F003 after TIMEOUT seconds."
  (setv fd (os.open (+ path ".lock") (| os.O_RDWR os.O_CREAT) 0o644)
        deadline (+ (time.monotonic) timeout))
  (try
    (while (not (try-flock fd))
      (when (>= (time.monotonic) deadline)
        (raise (LockTimeout f"lock not acquired within {timeout}s: {path}")))
      (time.sleep LOCK-POLL))
    (try
      (yield)
      (finally (fcntl.flock fd fcntl.LOCK_UN)))
    (finally (os.close fd))))

(defn utc-now []
  "Current UTC time as ISO 8601, seconds precision, Z suffix."
  (.strftime (datetime.now timezone.utc) "%Y-%m-%dT%H:%M:%SZ"))
