(import importlib)

(defn skeleton-check [module]
  "Import MODULE and return its __version__ (None when it has none)."
  (getattr (importlib.import-module module) "__version__" None))
