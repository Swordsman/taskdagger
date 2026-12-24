"Runs a contract's fixtures against its :entry and returns evidence. Makes every fixture in every suite executable."

(import dataclasses
        importlib
        dataclasses [dataclass]
        typing [Optional]
        hy
        taskdagger.nodes [Sym Kw Str Int SList node-kind]
        taskdagger.diag [Diagnostic]
        taskdagger.writer [write-canonical]
        taskdagger.reader [read-file]
        taskdagger.fsutil [resolve-in-root utc-now]
        taskdagger.model [split-node field headed?])

(defclass [(dataclass :frozen True)] Evidence []
  "The outcome of one fixture: contract, label, ok, detail, canonical actual and time."
  #^ str contract
  #^ str label
  #^ bool ok
  #^ str detail
  #^ (get Optional str) actual
  #^ str at)

(defclass EntryError [Exception]
  "An :entry that cannot be imported or found."
  (defn __init__ [self message]
    (.__init__ (super) message)
    (setv self.code "X001")))

;; ---------------------------------------------------------------- data conversion

(defn kw-plist? [node]
  "True for a non-empty even list whose even positions are keywords and at least one value is not a keyword."
  (and (isinstance node SList) node (= (% (len node) 2) 0)
       (all (gfor k (cut node None None 2) (isinstance k Kw)))
       (any (gfor v (cut node 1 None 2) (not (isinstance v Kw))))))

(defn plist-pairs [node]
  "(key, value) pairs of keyword plist NODE; ValueError on a duplicate key."
  (setv keys (lfor k (cut node None None 2) (str k)))
  (when (!= (len keys) (len (set keys)))
    (raise (ValueError f"duplicate plist key in {(write-canonical node)}")))
  (lfor i (range 0 (len node) 2) #((get node i) (get node (+ i 1)))))

(defn from-data [node]
  "Python value of a fixture node."
  (setv kind (node-kind node))
  (cond (kw-plist? node)
        (dfor [k v] (plist-pairs node) (str k) (from-data v))
        (= kind "list") (lfor x node (from-data x))
        (and (= kind "sym") (in node #("true" "false"))) (= node "true")
        (and (= kind "sym") (= node "nil")) None
        True node))

(defn record-data [name pairs]
  "(NAME :k v ...) from (key, value) PAIRS."
  (SList (+ [(Sym name)] (lfor [k v] pairs x [(Kw (hy.unmangle k)) (to-data v)] x))))

(defn diag-data [d]
  (setv items [(Sym "Diagnostic") (Kw "code") (Str d.code) (Kw "severity") (Sym d.severity)])
  (when (is-not d.subject None)
    (+= items [(Kw "subject") (Str d.subject)]))
  (SList items))

(defn to-data [x]
  "Node form of a result value; TypeError for unsupported values."
  (cond (is x None) (Sym "nil")
        (isinstance x bool) (Sym (if x "true" "false"))
        (isinstance x int) (Int (int x))
        (isinstance x #(Sym Kw Str)) x
        (isinstance x str) (Str x)
        (isinstance x #(list tuple)) (SList (lfor y x (to-data y)))
        (isinstance x dict)
        (SList (lfor [k v] (sorted (gfor [k v] (.items x) #((str k) v)) :key (fn [p] (get p 0)))
                     y [(Kw k) (to-data v)] y))
        (isinstance x Diagnostic) (diag-data x)
        (and (dataclasses.is-dataclass x) (not (isinstance x type)))
        (record-data (. (type x) __name__) (lfor f (dataclasses.fields x) #(f.name (getattr x f.name))))
        True (raise (TypeError f"to-data: unsupported value of type {(. (type x) __name__)}"))))

;; ---------------------------------------------------------------- comparison

(defn diag-forms? [node]
  "True for a non-empty list made only of (Diagnostic ...) forms."
  (and (isinstance node SList) node
       (all (gfor y node (and (headed? y) (= (get y 0) "Diagnostic"))))))

(defn map-normal [node]
  "NODE with every keyword plist's pairs sorted by key, at every depth."
  (cond (kw-plist? node)
        (SList (lfor [k v] (sorted (plist-pairs node)
                                   :key (fn [p] (str (get p 0))))
                     y [k (map-normal v)] y))
        (isinstance node SList) (SList (lfor y node (map-normal y)))
        True node))

(defn canonical-pair [actual expected]
  "Canonical texts to compare; Diagnostic lists compare as multisets, keyword plists as maps."
  (setv actual (map-normal actual) expected (map-normal expected))
  (if (and (diag-forms? expected) (isinstance actual SList))
      #((+ "(" (.join " " (sorted (map write-canonical actual))) ")")
        (+ "(" (.join " " (sorted (map write-canonical expected))) ")"))
      #((write-canonical actual) (write-canonical expected))))

(defn error-spec [spec]
  "(class name, code or None) of an :expected-error value."
  (if (isinstance spec SList)
      #((str (get spec 0)) (if (> (len spec) 1) (str (get spec 1)) None))
      #((str spec) None)))

(defn error-actual [e]
  "Canonical (ClassName \"code\") text of an exception."
  (setv code (getattr e "code" None))
  (write-canonical (SList (+ [(Sym (. (type e) __name__))] (if (isinstance code str) [(Str code)] [])))))

;; ---------------------------------------------------------------- running

(defn import-entry [entry]
  "The callable named by 'pkg.mod:name' (name hy-mangled); EntryError when missing."
  (setv [mod _ name] (.partition (str entry) ":"))
  (try (setv m (importlib.import-module mod))
       (except [e ImportError]
         (raise (EntryError f"cannot import entry module {mod}: {e}"))))
  (setv f (getattr m (hy.mangle name) None))
  (when (is f None)
    (raise (EntryError f"entry module {mod} has no function {name}")))
  f)

(defn entry-of [contract]
  "The :entry string of CONTRACT's interface, or None."
  (setv iface (field contract "interface"))
  (when (headed? iface)
    (setv e (.get (get (split-node iface) 1) "entry"))
    (when (isinstance e Str) (str e))))

(defn kwargs-of [inp]
  "Keyword arguments from a fixture :input (top-level keys hy-mangled); ValueError when it is not a keyword plist."
  (if (or (is inp None) (and (isinstance inp SList) (not inp)))
      {}
      (do (setv v (from-data inp))
          (if (isinstance v dict)
              (dfor [k x] (.items v) (hy.mangle k) x)
              (raise (ValueError "fixture :input is not a keyword plist"))))))

(defn judge-error [e fields]
  "(ok, detail) for a raised exception E."
  (when (not-in "expected-error" fields)
    (return #(False f"raised {(. (type e) __name__)}: {e}")))
  (setv [want code] (error-spec (get fields "expected-error"))
        got (. (type e) __name__)
        got-code (getattr e "code" None))
  (cond (!= got want) #(False f"raised {got}, expected {want}")
        (and code (!= (getattr e "code" None) code)) #(False f"code {got-code !r}, expected {code !r}")
        True #(True "")))

(defn judge-output [result fields]
  "(ok, detail, actual) for a normal return."
  (when (in "expected-error" fields)
    (setv spec (write-canonical (get fields "expected-error")))
    (return #(False f"returned normally, expected {spec}" None)))
  (try (setv data (to-data result))
       (except [e TypeError] (return #(False (str e) None))))
  (setv [got want] (canonical-pair data (get fields "expected-output")))
  #((= got want) (if (= got want) "" f"got {got} want {want}") (write-canonical data)))

(defn outcome [contract fixture resolve]
  "(ok, detail, actual) of running FIXTURE against CONTRACT's entry."
  (setv fields (get (split-node fixture) 1))
  (when (= (in "expected-output" fields) (in "expected-error" fields))
    (return #(False "malformed fixture" None)))
  (setv entry (entry-of contract))
  (when (is entry None)
    (return #(False "no entry" None)))
  (try (setv f (resolve entry) kwargs (kwargs-of (.get fields "input")))
       (except [e Exception] (return #(False (str e) None))))
  (try (setv result (f #** kwargs))
       (except [e Exception]
         (return (+ (judge-error e fields) #((error-actual e))))))
  (judge-output result fields))

(defn fixture-label [fixture]
  (setv args (get (split-node fixture) 0))
  (if args (str (get args 0)) "?"))

(defn run-fixture [model contract fixture [resolve import-entry] [now utc-now]]
  "Evidence for one fixture node of CONTRACT."
  (setv [ok detail actual] (outcome contract fixture resolve))
  (Evidence (or contract.id "?") (fixture-label fixture) ok detail actual (now)))

(defn expand-fixtures [model contract]
  "CONTRACT's fixture nodes in order, fixture-file forms replaced by the fixtures they hold."
  (setv out [])
  (for [fx (or (field contract "fixtures") [])]
    (if (and (headed? fx) (= (get fx 0) "fixture-file"))
        (.extend out (lfor n (read-file (resolve-in-root model.root (str (get fx 1))))
                           :if (and (headed? n) (= (get n 0) "fixture")) n))
        (.append out fx)))
  out)

(defn run-contract [model contract-id [resolve import-entry] [now utc-now]]
  "Evidence per fixture of CONTRACT-ID, in order; one failed item when it has no :entry."
  (setv contract (get model.index contract-id))
  (if (is (entry-of contract) None)
      [(Evidence contract-id "no entry" False "no entry" None (now))]
      (lfor fx (expand-fixtures model contract) (run-fixture model contract fx resolve now))))
