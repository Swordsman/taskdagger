(import os
        tempfile
        hy
        taskdagger.store :as sto
        tests.adapters.state [setup]
        taskdagger.state [new-state])

(defn abc-state []
  (setv [plan model man] (setup "tests/data/t3/exec/abc"))
  (new-state plan model man "2026-01-01T00:00:00Z"))

(defn store-init-dirs [[root None]]
  (when (is-not root None) (return (sto.init-layout root)))
  (with [tmp (tempfile.TemporaryDirectory)]
    (sto.init-layout tmp)
    (sto.init-layout tmp)
    (setv td (os.path.join tmp ".taskdagger"))
    (sorted (gfor d (os.listdir td) :if (os.path.isdir (os.path.join td d)) d))))

(defn store-save-sequence [expected]
  (setv s (abc-state))
  (with [tmp (tempfile.TemporaryDirectory)]
    (lfor e expected (sto.save-state tmp s e))))

(defn write-raw [tmp text]
  (os.makedirs (os.path.join tmp ".taskdagger"))
  (with [f (open (os.path.join tmp ".taskdagger" "state.tdg") "w" :encoding "utf-8")] (.write f text)))

(defn store-load [case]
  (setv s (abc-state))
  (with [tmp (tempfile.TemporaryDirectory)]
    (cond (= case "saved") (sto.save-state tmp s None)
          (= case "corrupt") (write-raw tmp "(oops")
          (= case "schema2") (write-raw tmp (sto.state-text (| s {"schema" 2}))))
    (setv got (sto.load-state tmp))
    {"revision" (get got "revision")
     "same" (all (gfor k ["tasks" "chunks" "contracts"] (= (get got k) (get s k))))}))

(defn store-checkpoints [events]
  (with [tmp (tempfile.TemporaryDirectory)]
    (lfor [i e] (enumerate events) (sto.append-checkpoint tmp (+ i 1) e
                                                          "2026-01-01T00:00:00Z"))))
