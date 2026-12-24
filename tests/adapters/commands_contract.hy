;; c-commands-contract fixture adapters (the shared drivers live in tests/adapters/cli.hy).
(import tests.adapters.cli :as drive
        taskdagger.loader
        taskdagger.expand
        taskdagger.store
        taskdagger.model)

(defn handler-names [module] (drive.handler-names module))
(defn run-cli-codes [argv [env None]] (drive.run-codes argv env))
(defn run-cli-codes-in-copy [argv suite] (drive.run-in-copy suite [argv]))

(defn frozen-in-tree [root id]
  "AssertionError unless the expanded tree stamps contract ID frozen from its freeze record entry (maturity lives in the
  record, never in source: dc-fix6-A, S1), the source has no :maturity of its own, and contract-status counts it frozen."
  (setv [src _] (taskdagger.loader.load-suite root)
        [m _] (taskdagger.expand.load-expanded root)
        mats (lfor f m.forms :if (= f.head "contract") (str (taskdagger.model.field f "maturity" "provisional"))))
  (assert (in id (taskdagger.store.load-ledger root)) f"{id} has no freeze record entry")
  (assert (= (taskdagger.model.field (get src.index id) "maturity" None) None) f"{id} states :maturity in source")
  (assert (= (str (taskdagger.model.field (get m.index id) "maturity" "")) "frozen") f"{id} not frozen in the tree")
  (setv r (drive.run-cli ["contract-status" "--sexp" "--suite" root]))
  (assert (= (.get (get (get r "out") "data") "frozen") (.count mats "frozen"))
          f"contract-status does not count {id} frozen"))

(defn run-cli-script [suite steps [edit None]]
  "Copy SUITE, run STEPS (EDIT before the last); for a freeze-contract first step followed by init --force, also check the freeze record, the stamped tree and contract-status say frozen."
  (setv freeze (when (and (isinstance steps #(list tuple)) steps (= (get (get steps 0) 0) "freeze-contract")
                          (in ["init" "--force"] (lfor s steps (list s))))
                 (get (get steps 0) 1)))
  (drive.run-in-copy suite steps edit (when freeze (fn [root last] (frozen-in-tree root freeze)))))
