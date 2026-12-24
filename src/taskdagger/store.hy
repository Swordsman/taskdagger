"Runtime layout under the root's records dir and locked, revision-checked state persistence with a checkpoint log and the freeze record, all as s-expressions."

(import copy
        importlib
        urllib.parse
        os
        hy
        taskdagger.fsutil [resolve-in-root atomic-write locked utc-now]
        taskdagger.tree [records-dir]
        taskdagger.nodes [Sym Kw Str SList node-kind]
        taskdagger.reader [read-file ReadError SYMBOL-CHARS]
        taskdagger.writer [write-canonical]
        taskdagger.fixtures [to-data from-data])

(setv SCHEMA 3
      DIRS ["stubs" "work-orders" "contract-archive" "fixture-reports" "manifests" "wash"]
      FILES {"state" "state.tdg" "checkpoints" "checkpoints.tdg" "ledger" "freezes.tdg"}
      ;; state keys whose value is always a dict; an empty dict writes as () and reads back as [].
      DICT-KEYS (frozenset ["tasks" "chunks" "contracts" "metrics" "by-status" "policy" "per-contract"]))

(defclass StateError [ValueError]
  "A persistence error; .code is T002 schema mismatch, T003 unreadable state or ledger, T004 event without kind."
  (defn __init__ [self code message]
    (.__init__ (super) f"{code}: {message}")
    (setv self.code code)))

(defclass StaleStateError [StateError]
  "T001: the revision on disk differs from the expected one; the caller reloads and retries."
  (defn __init__ [self message]
    (.__init__ (super) "T001" message)))

;; ---------------------------------------------------------------- layout

(defn check-root [root]
  (when (not (os.path.isdir root))
    (raise (FileNotFoundError f"root not found: {root}")))
  root)

(defn td-path [root name]
  "Absolute path of NAME under ROOT's records dir, kept inside ROOT."
  (resolve-in-root root (os.path.join (records-dir root) name)))

(defn layout [root]
  "name -> root-relative path of every runtime directory and file."
  (setv rec (records-dir root))
  (| (dfor d DIRS d (+ rec "/" d))
     (dfor [k f] (.items FILES) k (+ rec "/" f))))

(defn init-layout [root]
  "Create the missing runtime directories under ROOT (idempotent); name -> root-relative path."
  (check-root root)
  (for [d DIRS] (os.makedirs (td-path root d) :exist-ok True))
  (layout root))

;; ---------------------------------------------------------------- data <-> s-expressions

(defn plain [x]
  "Python value of from-data output with node atoms turned into plain str and int."
  (cond (isinstance x dict) (dfor [k v] (.items x) (str k) (plain v))
        (isinstance x list) (lfor y x (plain y))
        (isinstance x bool) x
        (isinstance x int) (int x)
        (isinstance x str) (str x)
        True x))

(defn fix-dicts [x [key None]]
  "X with empty lists under DICT-KEYS turned back into dicts, at every depth."
  (cond (isinstance x dict) (dfor [k v] (.items x) k (fix-dicts v k))
        (and (isinstance x list) (in key DICT-KEYS) (= x [])) {}
        (isinstance x list) (lfor y x (fix-dicts y))
        True x))

(defn encode-key [k]
  "Keyword text for the record key K: every character a keyword cannot hold (SYMBOL-CHARS), and %, as %XX, so ids such
  as the bridge's project:NAME are written and read back unchanged (dc-fix6-D, r6d-3)."
  (.join "" (gfor c (str k) (if (and (in c SYMBOL-CHARS) (!= c "%")) c
                                  (.join "" (gfor b (.encode c "utf-8") (.format "%{:02X}" b)))))))

(defn decode-key [k]
  "The record key whose keyword text is K (encode-key inverted)."
  (if (in "%" k) (urllib.parse.unquote k :errors "strict") k))

(defn encode-keys [x]
  (cond (isinstance x dict) (dfor [k v] (.items x) (encode-key k) (encode-keys v))
        (isinstance x #(list tuple)) (lfor y x (encode-keys y))
        True x))

(defn decode-keys [x]
  (cond (isinstance x dict) (dfor [k v] (.items x) (decode-key k) (decode-keys v))
        (isinstance x list) (lfor y x (decode-keys y))
        True x))

(defn record-text [head data [id None]]
  "One canonical line (HEAD [ID] :k v ...) of the dict DATA; keys and ID through encode-key."
  (write-canonical (SList (+ [(Sym head)] (if (is id None) [] [(Sym (encode-key id))]) (list (to-data (encode-keys data)))))))

(defn record-data [node]
  "The dict of keyword pairs after a record form's head (and id when present)."
  (setv items (cut node 1 None))
  (when (and items (not (isinstance (get items 0) Kw)))
    (setv items (cut items 1 None)))
  (fix-dicts (decode-keys (plain (from-data (SList items))))))

(defn state-text [state]
  (+ (record-text "run-state" state) "\n"))

(defn read-records [path head]
  "The top-level nodes of PATH, each headed HEAD; T003 on a read error or another head."
  (try (setv nodes (read-file path))
       (except [e #(ReadError UnicodeDecodeError)]
         (raise (StateError "T003" f"unreadable record {path}: {e}"))))
  (for [n nodes]
    (when (not (and (isinstance n list) n (= (str (get n 0)) head)))
      (raise (StateError "T003" f"{path}: expected ({head} ...) forms"))))
  nodes)

(defn read-state-file [path]
  "State dict of the one (run-state ...) form at PATH; FileNotFoundError when absent, T003 when unreadable."
  (setv nodes (read-records path "run-state"))
  (when (!= (len nodes) 1)
    (raise (StateError "T003" f"state {path} must hold exactly one run-state form")))
  (setv data (record-data (get nodes 0)))
  (when (not (isinstance data dict))
    (raise (StateError "T003" f"state {path} is not a keyword list")))
  data)

;; ---------------------------------------------------------------- state file

(defn disk-revision [path]
  (if (os.path.isfile path) (.get (read-state-file path) "revision") None))

(defn load-state [root]
  "The state dict saved under ROOT."
  (setv s (read-state-file (td-path (check-root root) (get FILES "state"))))
  (when (!= (.get s "schema") SCHEMA)
    (raise (StateError "T002" f"state schema {(.get s "schema")} is not {SCHEMA}")))
  s)

(defn ensure-records [root]
  (check-root root)
  (os.makedirs (td-path root "") :exist-ok True))

(defn save-state [root state expected-revision]
  "Write STATE with revision expected+1 (1 when None) under the state lock; T001 when the disk revision differs."
  (when (not (isinstance state dict))
    (raise (TypeError f"state must be a dict, got {(. (type state) __name__)}")))
  (ensure-records root)
  (setv path (td-path root (get FILES "state")))
  (with [_ (locked (td-path root "state"))]
    (setv on-disk (disk-revision path))
    (when (!= on-disk expected-revision)
      (raise (StaleStateError f"revision on disk {on-disk}, expected {expected-revision}")))
    (setv new (if (is expected-revision None) 1 (+ expected-revision 1))
          out (copy.deepcopy state))
    (setv (get out "revision") new)
    (atomic-write path (state-text out)))
  new)

;; ---------------------------------------------------------------- checkpoints

(defn sink-of [manifest]
  "The log.sink setting of MANIFEST, records when no manifest is given."
  (if (is manifest None) "records" (get (get manifest "log") "sink")))

(defn call-program [entry event]
  (setv [mod name] (.split entry ":"))
  ((getattr (importlib.import-module mod) (hy.mangle name)) (to-data event)))

(defn append-checkpoint [root revision event [now None] [manifest None]]
  "Append one canonical (checkpoint :revision N :at T :event PLIST) line; the line count after appending.
  A (program ENTRY) log sink is also called with the event form."
  (when (not (and (isinstance event dict) (in "kind" event)))
    (raise (StateError "T004" "checkpoint event has no kind")))
  (ensure-records root)
  (setv path (td-path root (get FILES "checkpoints"))
        line (record-text "checkpoint" {"revision" revision "at" (or now (utc-now)) "event" event})
        sink (sink-of manifest))
  (with [_ (locked (td-path root "state"))]
    (with [f (open path "a" :encoding "utf-8")]
      (.write f (+ line "\n")))
    (setv n (with [f (open path :encoding "utf-8")]
              (sum (gfor l f (bool (.strip l)))))))
  (when (and (isinstance sink list) (= (get sink 0) "program"))
    (call-program (get sink 1) event))
  n)

(defn load-checkpoints [root]
  "Checkpoint dicts {revision at event} in file order; [] when absent."
  (setv path (td-path (check-root root) (get FILES "checkpoints")))
  (if (os.path.isfile path)
      (lfor n (read-records path "checkpoint") (record-data n))
      []))

;; ---------------------------------------------------------------- freeze record

(defn ledger-entry? [v]
  (and (isinstance v dict) (isinstance (.get v "hash") str)))

(defn load-ledger [root]
  "The freeze record under ROOT: contract id -> {recipe hash at by}; {} when absent, T003 when unreadable."
  (setv path (td-path (check-root root) (get FILES "ledger")))
  (when (not (os.path.isfile path)) (return {}))
  (setv out {})
  (for [n (read-records path "freeze")]
    (when (< (len n) 2)
      (raise (StateError "T003" f"freeze record {path} has a form without an id")))
    (setv entry (record-data n))
    (when (not (ledger-entry? entry))
      (raise (StateError "T003" f"freeze record {path} has an entry without a hash")))
    (setv (get out (decode-key (str (get n 1)))) entry))
  out)

(defn ledger-text [ledger]
  (.join "" (gfor k (sorted ledger)
                  (+ (record-text "freeze" (| {"recipe" 2} (get ledger k)) k) "\n"))))

(defn save-ledger [root ledger]
  "Write LEDGER (contract id -> {hash at by}) as one (freeze ID ...) line per id, sorted; the entry count."
  (when (not (and (isinstance ledger dict) (all (gfor v (.values ledger) (ledger-entry? v)))))
    (raise (TypeError "ledger must map contract ids to {hash at by}")))
  (ensure-records root)
  (with [_ (locked (td-path root "state"))]
    (atomic-write (td-path root (get FILES "ledger")) (ledger-text ledger)))
  (len ledger))

(defn record-freeze [root contract-id hash [by None] [now None] [content None]]
  "Add or replace CONTRACT-ID's freeze entry {recipe hash content at by}: HASH the replay key (recipe v2), CONTENT the
  digest of the whole expanded contract (c-expand content-digest, S2); the updated ledger. A re-freeze after
  renegotiation replaces a broken entry, :broken included."
  (setv entry {"recipe" 2 "hash" hash})
  (when (is-not content None) (setv (get entry "content") content))
  (setv (get entry "at") (or now (utc-now)) (get entry "by") by)
  (setv ledger (| (load-ledger root) {contract-id entry}))
  (save-ledger root ledger)
  ledger)

(defn record-break [root contract-id reason [by None] [now None]]
  "Mark CONTRACT-ID's freeze entry broken with REASON (renegotiation, S1), keeping its hashes; the updated ledger.
  KeyError when the contract has no entry: only a frozen contract breaks, and every frozen contract has one."
  (setv ledger (load-ledger root))
  (when (not-in contract-id ledger) (raise (KeyError f"no freeze entry for {contract-id}")))
  (setv entry (dict (get ledger contract-id)))
  (setv (get entry "broken") reason (get entry "at") (or now (utc-now)) (get entry "by") by)
  (setv (get ledger contract-id) entry)
  (save-ledger root ledger)
  ledger)
