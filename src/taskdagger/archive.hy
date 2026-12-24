"Executable content-addressed archive: externally tested fulfillment, exact reuse, adoption, and lookup."

(import copy
        dataclasses
        dataclasses [dataclass]
        os
        shutil
        tempfile
        taskdagger.diag [Diagnostic]
        taskdagger.fsutil [atomic-write utc-now]
        taskdagger.fixtures [to-data from-data expand-fixtures import-entry run-fixture]
        taskdagger.nodes [Sym Kw Str SList]
        taskdagger.tree [records-dir]
        taskdagger.hashing [hash-input-from-form hash-v2 signature-hash]
        taskdagger.loader [load-forms]
        taskdagger.model [Model field children]
        taskdagger.plan [Plan]
        taskdagger.reader [read-file ReadError]
        taskdagger.writer [write-canonical])

(setv ENTRY-FILES ["contract.tdg" "entry.tdg" "evidence.tdg" "implementation_ref" "work_order.md"]
      INDEX "index.tdg"
      ADOPTIONS "adoptions.tdg"
      RECIPE 2)

(defclass ArchiveError [ValueError]
  "A refused save; .code is A001 (no passing evidence) or A002 (executor-authored)."
  (defn __init__ [self code message]
    (.__init__ (super) f"{code}: {message}")
    (setv self.code code)))

(defclass [(dataclass :frozen True)] Lookup []
  "A lookup verdict, the matched entry's short hash and every matched short hash."
  #^ str verdict
  #^ object short-hash
  #^ list matched)

(defclass [(dataclass :frozen True)] Fulfillment []
  "An externally accepted fulfillment: exact reuse, tested adoption, tested construction, or failure."
  #^ str contract
  #^ str status
  #^ object short-hash
  #^ object source-short
  #^ tuple evidence
  #^ int worker-calls)

;; ---------------------------------------------------------------- identity

(defn default-archive [root]
  (os.path.join root (records-dir root) "contract-archive"))

(defn contract-form [model id]
  "The contract Form ID; KeyError when MODEL has no such contract."
  (setv f (.get model.index id))
  (when (not (and f (= f.head "contract")))
    (raise (KeyError id)))
  f)

(defn identity [model form]
  "{hash short signature-hash} of FORM under recipe v2."
  (setv subset (hash-input-from-form model form) h (hash-v2 subset))
  {"hash" h.full "short" h.short "signature-hash" (. (signature-hash subset RECIPE) full)})

(defn convention-list [model ids]
  "Sorted [id rule] pairs; rule is None for an id the model does not declare."
  (sorted (lfor i (set ids)
                :setv f (.get model.index i)
                [i (if (and f (= f.head "convention")) (str (field f "rule")) None)])))

;; ---------------------------------------------------------------- entries and index

(defn check-archive [archive]
  (when (not (os.path.isdir archive))
    (raise (FileNotFoundError f"archive not found: {archive}")))
  archive)

(defn entry-dirs [archive]
  "Entry directory names; hidden temporary dirs of an unfinished write are not entries."
  (sorted (gfor d (os.listdir archive) :if (and (not (.startswith d ".")) (os.path.isdir (os.path.join archive d))) d)))

(defn plain [x]
  "from-data output with node atoms as plain str and int."
  (cond (isinstance x dict) (dfor [k v] (.items x) (str k) (plain v))
        (isinstance x list) (lfor y x (plain y))
        (isinstance x bool) x
        (isinstance x int) (int x)
        (isinstance x str) (str x)
        True x))

(defn record-line [head id data]
  "One canonical line (HEAD [ID] :k v ...) of dict DATA; ID is a node (Sym or Str) or None."
  (+ (write-canonical (SList (+ [(Sym head)] (if (is id None) [] [id]) (list (to-data data))))) "\n"))

(defn record-fields [node]
  "The dict of keyword pairs after a record's head and optional id."
  (setv items (cut node 1 None))
  (when (and items (not (isinstance (get items 0) Kw)))
    (setv items (cut items 1 None)))
  (setv d (plain (from-data (SList items))))
  (if (isinstance d dict) d {}))

(defn read-records [path head]
  "#(id fields) per top-level (HEAD ID ...) form of PATH; ValueError when another form is there."
  (setv out [])
  (for [n (read-file path)]
    (when (not (and (isinstance n list) (> (len n) 1) (= (str (get n 0)) head)))
      (raise (ValueError f"{path}: expected ({head} ID ...) forms")))
    (.append out #((str (get n 1)) (record-fields n))))
  out)

(defn entry-meta [archive d]
  "Fields of entry D's entry.tdg with :id, or None when absent or unreadable."
  (try (setv recs (read-records (os.path.join archive d "entry.tdg") "archive-entry"))
       (except [#(OSError ValueError ReadError)] (return None)))
  (when (= (len recs) 1)
    (setv [id fields] (get recs 0))
    (| {"id" id} fields)))

(defn build-index [archive]
  "short-hash -> {id hash signature-hash}, derived only from entry dirs."
  (dfor d (entry-dirs archive)
        :setv m (entry-meta archive d)
        :if m
        d {"id" (get m "id") "hash" (get m "hash") "signature-hash" (get m "signature-hash")}))

(defn index-text [idx]
  (.join "" (gfor s (sorted idx) (record-line "index-entry" (Str s) (get idx s)))))

(defn read-index [path]
  (dfor [s fields] (read-records path "index-entry") s fields))

(defn archive-reindex [archive]
  "Rebuild index.tdg from entry dirs; the number of entries indexed."
  (setv idx (build-index (check-archive archive)))
  (atomic-write (os.path.join archive INDEX) (index-text idx))
  (len idx))

(defn current-index [archive]
  "index.tdg, rebuilt first when missing, unreadable or its keys differ from the entry dirs."
  (when (not (os.path.isdir archive)) (return {}))
  (setv path (os.path.join archive INDEX)
        idx (try (read-index path) (except [#(OSError ValueError ReadError)] None)))
  (when (or (not (isinstance idx dict)) (!= (set idx) (set (entry-dirs archive))))
    (archive-reindex archive)
    (setv idx (read-index path)))
  idx)

;; ---------------------------------------------------------------- save

(defn evidence-dict [e]
  (if (dataclasses.is-dataclass e) (dataclasses.asdict e) (dict e)))

(defn evidence-line [e]
  "One canonical (Evidence :k v ...) line."
  (+ (write-canonical (SList (+ [(Sym "Evidence")] (list (to-data (evidence-dict e)))))) "\n"))

(defn evidence-for? [d id]
  "True when evidence dict D names ID as its contract or task."
  (or (= (.get d "contract") id) (= (.get d "task") id)))

(defn passing? [evidence id]
  (setv mine (lfor e evidence :setv d (evidence-dict e) :if (evidence-for? d id) d))
  (and mine (all (gfor d mine (is (.get d "ok") True)))))

(defn write-entry-files [dir form ident convs evidence work-order impl-ref executor-authored now]
  (atomic-write (os.path.join dir "contract.tdg") (+ (write-canonical form.node) "\n"))
  (atomic-write (os.path.join dir "entry.tdg")
                (record-line "archive-entry" (Sym form.id)
                             {"hash" (get ident "hash") "hash-recipe-version" RECIPE
                              "signature-hash" (get ident "signature-hash") "conventions" convs "saved-at" now
                              "executor-authored" executor-authored}))
  (atomic-write (os.path.join dir "work_order.md") work-order)
  (atomic-write (os.path.join dir "implementation_ref") (+ (.strip (.replace impl-ref "\n" " ")) "\n"))
  (atomic-write (os.path.join dir "evidence.tdg") (.join "" (map evidence-line evidence))))

(defn write-entry [dir #* args]
  "Write the entry into a temporary sibling dir and rename it to DIR, so DIR is complete or absent."
  (setv tmp (tempfile.mkdtemp :prefix ".tmp-" :dir (os.path.dirname dir)))
  (try (write-entry-files tmp #* args)
       (os.rename tmp dir)
       (except [OSError]
         (shutil.rmtree tmp :ignore-errors True)
         (when (not (os.path.isdir dir)) (raise)))))

(defn archive-save [archive model contract-id evidence [conventions #()] [work-order ""] [implementation-ref ""]
                    [executor-authored False] [force False] [now None]]
  "Save CONTRACT-ID with its evidence; the entry's short hash. A002 executor-authored, A001 without passing evidence."
  (setv form (contract-form model contract-id))
  (when executor-authored
    (raise (ArchiveError "A002" f"{contract-id} is executor-authored and cannot be archived")))
  (when (not (or force (passing? evidence contract-id)))
    (raise (ArchiveError "A001" f"{contract-id} has no passing evidence, or a failing item")))
  (setv ident (identity model form) dir (os.path.join archive (get ident "short")))
  (os.makedirs archive :exist-ok True)
  (when (not (os.path.isdir dir))
    (write-entry dir form ident (convention-list model conventions) evidence work-order implementation-ref
                 (bool executor-authored) (or now (utc-now))))
  (archive-reindex archive)
  (get ident "short"))

;; ---------------------------------------------------------------- lookup

(defn hash-hits [idx full]
  (sorted (gfor [s e] (.items idx) :if (= (get e "hash") full) s)))

(defn archive-lookup [archive model contract-id [conventions #()]]
  "Lookup verdict for CONTRACT-ID: hit, hit_convention_mismatch, partial_warm_start:n/m, warm_start_candidate or miss."
  (setv form (contract-form model contract-id) ident (identity model form) idx (current-index archive)
        exact (hash-hits idx (get ident "hash")))
  (when exact
    (setv s (get exact 0)
          stored (.get (or (entry-meta archive s) {}) "conventions" [])
          same (= (lfor p stored (list p)) (convention-list model conventions)))
    (return (Lookup (if same "hit" "hit_convention_mismatch") s exact)))
  (setv kids (lfor c (children model contract-id) :if (= c.head "contract") c))
  (when kids
    (setv hits (lfor c kids h (cut (hash-hits idx (get (identity model c) "hash")) 0 1) h))
    (when hits
      (return (Lookup f"partial_warm_start:{(len hits)}/{(len kids)}" None hits))))
  (setv near (sorted (gfor [s e] (.items idx) :if (= (get e "signature-hash") (get ident "signature-hash")) s)))
  (if near
      (Lookup "warm_start_candidate" (get near 0) near)
      (Lookup "miss" None [])))

;; ---------------------------------------------------------------- listing

(defn archive-list [archive]
  "{id short-hash saved-at} per entry, sorted by id."
  (sorted (gfor d (entry-dirs (check-archive archive))
                :setv m (entry-meta archive d)
                :if m
                {"id" (get m "id") "short-hash" d "saved-at" (.get m "saved-at")})
          :key (fn [e] #((get e "id") (get e "short-hash")))))

(defn archive-info [archive short-hash]
  "The fields of entry SHORT-HASH's entry.tdg (with :id); KeyError when absent."
  (setv m (if (os.path.isdir archive) (entry-meta archive short-hash) None))
  (when (is m None) (raise (KeyError short-hash)))
  m)

;; ---------------------------------------------------------------- verification

(defn entry-form [dir]
  "#(model form) from an entry's contract.tdg, or None."
  (try (setv nodes (read-file (os.path.join dir "contract.tdg")))
       (except [#(OSError ReadError)] (return None)))
  (setv model (get (load-forms {"contract.tdg" nodes}) 0)
        form (next (gfor f model.forms :if (and (= f.head "contract") (is f.parent None)) f) None))
  (when form #(model form)))

(defn entry-diag [archive d]
  "One A011 or A010 diagnostic for entry D, or None when it is sound."
  (setv dir (os.path.join archive d) meta (entry-meta archive d) parsed (entry-form dir)
        id (or (and meta (.get meta "id")) (and parsed (. (get parsed 1) id)) d)
        missing (lfor f ENTRY-FILES :if (not (os.path.isfile (os.path.join dir f))) f))
  (cond (or missing (is meta None) (is parsed None))
        (Diagnostic "A011" "error" f"entry {d} is missing {(or missing ["a readable contract"])}" :subject id)
        (!= (get (identity #* parsed) "hash") (.get meta "hash"))
        (Diagnostic "A010" "error" f"entry {d}: recomputed hash differs from entry.tdg" :subject id)
        True None))

(defn verify-hashes [archive]
  "One diagnostic per bad entry, sorted by subject."
  (sorted (gfor d (entry-dirs (check-archive archive)) :setv x (entry-diag archive d) :if x x)
          :key (fn [x] x.subject)))

(defn replay-report [archive model plan]
  "{task verdict verify-chunk} per plan task; verify-chunk is always true, replay never bypasses verification."
  (when (not (isinstance plan Plan))
    (raise (TypeError f"plan must be a Plan, got {(. (type plan) __name__)}")))
  (lfor t plan.tasks
        {"task" t "verdict" (. (archive-lookup archive model t) verdict) "verify-chunk" True}))

;; ---------------------------------------------------------------- executable fulfillment

(defn archive-adoptions [archive [contract-id None]]
  "Adoption records, optionally for CONTRACT-ID: a contract hash mapped to an existing fulfillment and its new evidence."
  (setv path (os.path.join archive ADOPTIONS))
  (when (not (os.path.isfile path)) (return []))
  (lfor [id fields] (read-records path "adoption")
        :if (or (is contract-id None) (= id contract-id))
        (| {"contract" id} fields)))

(defn record-adoption [archive model contract-id fulfillment-short candidate evidence now]
  "Record that CONTRACT-ID's current replay identity is fulfilled by FULFILLMENT-SHORT, without rewriting that entry."
  (setv form (contract-form model contract-id) hash (get (identity model form) "hash") rows {})
  (for [row (archive-adoptions archive)]
    (setv (get rows #((get row "contract") (get row "hash") (get row "fulfillment"))) row))
  (setv fields {"hash" hash "fulfillment" fulfillment-short "candidate" candidate
                "evidence" (lfor e evidence (evidence-dict e)) "saved-at" now}
        (get rows #(contract-id hash fulfillment-short)) (| {"contract" contract-id} fields))
  (os.makedirs archive :exist-ok True)
  (atomic-write (os.path.join archive ADOPTIONS)
                (.join "" (gfor key (sorted rows)
                                :setv row (get rows key)
                                (record-line "adoption" (Str (get row "contract"))
                                             (dfor [k v] (.items row) :if (!= k "contract") k v)))))
  fields)

(defn stored-evidence [archive short]
  "Evidence dictionaries of one entry; an unreadable file is no evidence."
  (try (lfor n (read-file (os.path.join archive short "evidence.tdg"))
             :if (and (isinstance n SList) n (= (str (get n 0)) "Evidence"))
             (record-fields n))
       (except [#(OSError ValueError ReadError)] [])))

(defn stored-candidate [archive short]
  "The importable pkg.mod:name reference of an archived fulfillment, or an empty string."
  (try (.strip (with [f (open (os.path.join archive short "implementation_ref") :encoding "utf-8")] (.read f)))
       (except [OSError] "")))

(defn snapshot-evidence [model contract fixtures candidate now]
  "Run the requesting CONTRACT's already-expanded FIXTURES against an archived or worker-supplied CANDIDATE reference."
  (setv resolve (fn [_] (import-entry candidate)) clock (fn [] now))
  (lfor fixture fixtures (run-fixture model contract fixture resolve clock)))

(defn accepted? [evidence]
  "True for a nonempty, entirely passing evidence sequence."
  (and evidence (all (gfor e evidence e.ok))))

(defn archive-fulfill [archive model contract-id worker [now None]]
  "Fulfill CONTRACT-ID by exact reuse, external testing of archived candidates, or external testing of one worker result.
  WORKER receives the id and returns an importable pkg.mod:name candidate. The requesting contract and expanded fixtures
  are snapshotted before any candidate or worker executes, so worker-side edits cannot change the deciding oracle. No
  failed candidate is archived. Exact reuse additionally requires a sound entry, passing stored evidence and a candidate."
  (when (not (callable worker)) (raise (TypeError "worker must be callable")))
  (setv at (or now (utc-now))
        original (contract-form model contract-id)
        contract (copy.deepcopy original)
        fixtures (copy.deepcopy (expand-fixtures model original))
        exact (archive-lookup archive model contract-id)
        exact-short (if (= exact.verdict "hit") exact.short-hash None))
  (when exact-short
    (setv ev (stored-evidence archive exact-short))
    (when (and (is (entry-diag archive exact-short) None)
               (passing? ev contract-id)
               (stored-candidate archive exact-short))
      (return (Fulfillment contract-id "reused-exact" exact-short None (tuple ev) 0))))
  (setv current-hash (get (identity model original) "hash"))
  (for [adoption (archive-adoptions archive contract-id)]
    (setv short (get adoption "fulfillment") ev (.get adoption "evidence" []))
    (when (and (= (get adoption "hash") current-hash)
               (is (entry-diag archive short) None)
               (passing? ev contract-id)
               (stored-candidate archive short))
      (return (Fulfillment contract-id "reused-exact" short short (tuple ev) 0))))
  (for [short (if (os.path.isdir archive) (entry-dirs archive) [])]
    (setv candidate (stored-candidate archive short))
    (when candidate
      (setv ev (snapshot-evidence model contract fixtures candidate at))
      (when (accepted? ev)
        (setv saved (archive-save archive model contract-id ev :implementation-ref candidate :now at))
        (record-adoption archive model contract-id short candidate ev at)
        (return (Fulfillment contract-id "reused-tested" saved short (tuple ev) 0)))))
  (setv candidate (worker contract-id)
        ev (snapshot-evidence model contract fixtures candidate at))
  (if (accepted? ev)
      (do (setv saved (archive-save archive model contract-id ev :implementation-ref candidate :now at))
          (Fulfillment contract-id "built-tested" saved None (tuple ev) 1))
      (Fulfillment contract-id "failed" None None (tuple ev) 1)))
