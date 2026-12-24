;; c-commands-query fixture adapters (the shared drivers live in tests/adapters/cli.hy).
(import tests.adapters.cli :as drive)

(defn handler-names [module] (drive.handler-names module))
(defn run-cli [argv [env None]] (drive.run-cli argv env))
(defn run-cli-codes [argv [env None]] (drive.run-codes argv env))
