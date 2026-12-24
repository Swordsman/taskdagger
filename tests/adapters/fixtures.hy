(import ast
        taskdagger.fixtures :as fx
        taskdagger.loader [load-texts]
        taskdagger.expand [load-expanded]
        taskdagger.reader [read-text]
        taskdagger.writer [write-canonical]
        taskdagger.nodes [Kw])

(defclass ZErr [Exception]
  (defn __init__ [self code]
    (.__init__ (super) code)
    (setv self.code code)))

(defn add2 [a b]
  "Sample keyword entry: a + b."
  (+ a b))

(defn raise-z [#** kwargs]
  "Sample entry that always raises ZErr with code Z1."
  (raise (ZErr "Z1")))

(defn unordered []
  "Sample entry returning a dict whose keys and nested plist are out of order."
  {"b" 1 "a" [(Kw "y") 2 (Kw "x") 3]})

(defn echo-path [* test-path]
  "Sample Hy keyword-only entry."
  test-path)

(setv HEADER "(suite s :title \"t\" :version \"1\" :status draft)"
      SAMPLES
      {"pass" #("tests.adapters.fixtures:add2" ":input (:a 1 :b 2) :expected-output 3")
       "wrong" #("tests.adapters.fixtures:add2" ":input (:a 1 :b 2) :expected-output 4")
       "error-code" #("tests.adapters.fixtures:raise-z" ":input (:a 1) :expected-error (ZErr \"Z1\")")
       "no-entry" #("nope.mod:f" ":input (:a 1 :b 2) :expected-output 3")
       "unordered" #("tests.adapters.fixtures:unordered" ":expected-output (:b 1 :a (:x 3 :y 2))")
       "kwargs" #("tests.adapters.fixtures:echo-path" ":input (:test-path \"p\") :expected-output \"p\"")
       "both-expectations" #("tests.adapters.fixtures:add2" ":input (:a 1 :b 2) :expected-output 3 :expected-error ZErr")})

(defn fixed-now [] "2026-01-01T00:00:00Z")

(defn to-data-canonical [py]
  (write-canonical (fx.to-data (ast.literal-eval py))))

(defn from-data-repr [[text None] [py None]]
  (if (is py None)
      (repr (fx.from-data (get (read-text text) 0)))
      (fx.from-data (ast.literal-eval py))))

(defn sample-model [name]
  "Model holding contract f-s built from sample NAME (KeyError when unknown)."
  (setv [entry body] (get SAMPLES name)
        text (+ HEADER " (contract f-s :level function :maturity frozen :interface (interface :entry \""
                entry "\") :fixtures ((fixture \"s\" " body ")))"))
  (get (load-texts {"s.tdg" text}) 0))

(defn run-sample-fixture [sample]
  (setv m (sample-model sample)
        c (get m.index "f-s")
        e (fx.run-fixture m c (get (fx.expand-fixtures m c) 0) :now fixed-now))
  {"ok" e.ok})

(defn run-contract-oks [suite id]
  (lfor e (fx.run-contract (get (load-expanded suite) 0) id :now fixed-now) e.ok))
