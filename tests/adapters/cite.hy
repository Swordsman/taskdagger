(import os
        tempfile
        taskdagger.cite :as c
        taskdagger.loader [load-forms]
        taskdagger.expand [load-expanded]
        taskdagger.reader [read-text])

(setv SUITE "tests/data/t4/cite-suite")

(defn model-of [root text]
  (if (is-not text None)
      (get (load-forms {"s.tdg" (read-text text)} SUITE) 0)
      (get (load-expanded root) 0)))

(defn fake-fetcher [pages fail counter]
  (setv table (dfor [u s t] (or pages []) (str u) #((int s) (str t))))
  (fn [url]
    (setv (get counter 0) (+ (get counter 0) 1))
    (when fail (raise (ConnectionError "fake network down")))
    (.get table url #(404 ""))))

(defn summarise [res n]
  (setv [results diags] res)
  {"verdicts" (lfor r results [r.claim r.verdict]) "codes" (lfor d diags d.code) "fetches" n})

(defn verify-with-fake [[root None] [text None] [pages None] [twice False] [fail-second False] [fetch None]]
  (setv model (model-of root text))
  (when (is-not fetch None) (return (c.verify-claims model fetch)))
  (with [d (tempfile.TemporaryDirectory)]
    (setv cache (when twice (os.path.join d "cache.tdg")) counter [0])
    (setv res (c.verify-claims model (fake-fetcher pages False counter) cache "2026-01-01T00:00:00Z"))
    (when twice
      (setv counter [0]
            res (c.verify-claims model (fake-fetcher pages fail-second counter) cache "2026-01-02T00:00:00Z")))
    (summarise res (get counter 0))))

(defn request-user-agent [url]
  (.get-header (c.build-request url) "User-agent"))

(defclass FakeResp []
  (defn __init__ [self status body] (setv self.status status self.body body))
  (defn read [self] (.encode self.body "utf-8"))
  (defn __enter__ [self] self)
  (defn __exit__ [self #* a] False))

(defn default-fetch-fake [url [status 200] [body ""] [fail False]]
  (setv seen [])
  (defn opener [req [timeout None]]
    (.append seen req)
    (when fail (raise (OSError "fake network down")))
    (FakeResp status body))
  (setv [s t] (c.default-fetch url :opener opener))
  {"status" s "text" t "ua" (.get-header (get seen 0) "User-agent")})
