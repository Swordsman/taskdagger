(import os
        sys
        uuid
        importlib
        hy
        shutil
        tempfile
        taskdagger.stubs :as st
        taskdagger.expand [load-expanded])

(setv SUITE "tests/data/t4/stub-suite")

(defn exec-python-stub [text]
  "The one function a python stub text defines."
  (setv ns {})
  (exec text ns)
  (next (gfor [k v] (.items ns) :if (callable v) v)))

(defn import-hy-stub [text name]
  "The function NAME of a Hy stub TEXT, imported from a temporary directory outside the package."
  (with [tmp (tempfile.TemporaryDirectory)]
    (setv mod-name f"td_stub_{(. (uuid.uuid4) hex)}" path (os.path.join tmp (+ mod-name ".hy")))
    (with [f (open path "w" :encoding "utf-8")] (.write f text))
    (sys.path.insert 0 tmp)
    (try (setv m (importlib.import-module mod-name))
         (finally (.remove sys.path tmp) (.pop sys.modules mod-name None)))
    (getattr m (hy.mangle name))))

(defn stub-behaviour [suite id [call None] [language "python"]]
  (setv m (get (load-expanded (str suite)) 0)
        text (st.generate-stub m (str id) (str language))
        f (if (= language "hy")
              (import-hy-stub text (get (.partition (st.entry-of (get m.index (str id))) ":") 2))
              (exec-python-stub text)))
  (f #** (or call {})))

(defn write-stub-tmp [id [twice False]]
  (with [tmp (tempfile.TemporaryDirectory)]
    (setv root (os.path.join tmp "suite"))
    (shutil.copytree SUITE root)
    (setv m (get (load-expanded root) 0)
          first (st.write-stub root m (str id)))
    (if twice (st.write-stub root m (str id)) first)))
