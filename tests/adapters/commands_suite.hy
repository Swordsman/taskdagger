;; c-commands-suite fixture adapters (the shared drivers live in tests/adapters/cli.hy).
(import tests.adapters.cli :as drive)

(defn handler-names [module] (drive.handler-names module))
(defn run-cli-script [suite steps [edit None]] (drive.run-in-copy suite steps edit))
(defn run-cli-codes [argv [env None]] (drive.run-codes argv env))
