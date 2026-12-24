;; c-commands-exec fixture adapters (the shared drivers live in tests/adapters/cli.hy).
(import tests.adapters.cli :as drive)

(defn handler-names [module] (drive.handler-names module))
(defn run-cli-script [suite steps] (drive.run-in-copy suite steps))
