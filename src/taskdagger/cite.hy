"Checks that each claim's quote appears verbatim at its url or local file."

(import os
        re
        urllib.request
        urllib.parse [urlparse]
        dataclasses [dataclass]
        taskdagger.diag [Diagnostic]
        taskdagger.fsutil [resolve-in-root atomic-write utc-now]
        taskdagger.model [field of-head plist]
        taskdagger.nodes [SList Sym Kw Str]
        taskdagger.reader [read-file]
        taskdagger.writer [write-canonical]
        taskdagger.tree [records-dir])

(defclass [(dataclass :frozen True)] CiteResult []
  "The verdict for one well-formed cite."
  #^ str claim
  #^ str source
  #^ str verdict
  #^ str detail)

(setv USER-AGENT "taskdagger-cite/3"
      TIMEOUT 20
      BLOCKED-STATUS (frozenset [401 403 429])
      BOT-MARKERS #("captcha" "cf-chl" "just a moment" "enable javascript")
      CODES {"missing-file" #("Q001" "error") "mismatch" #("Q002" "error")
             "blocked" #("Q003" "warning") "unreachable" #("Q004" "warning")})

;; ---------------------------------------------------------------- matching and fetching

(defn squash [text]
  (.strip (re.sub r"\s+" " " text)))

(defn match-quote [quote text]
  "True when QUOTE, whitespace-normalised, is a substring of normalised TEXT."
  (when (not (and (isinstance quote str) (isinstance text str)))
    (raise (TypeError "match-quote needs two strings")))
  (in (squash quote) (squash text)))

(defn build-request [url]
  "The urllib Request for URL with the taskdagger User-Agent; ValueError unless http or https."
  (when (or (not (isinstance url str)) (not-in (. (urlparse url) scheme) #("http" "https")))
    (raise (ValueError f"cite url must be http or https: {url !r}")))
  (urllib.request.Request url :headers {"User-Agent" USER-AGENT}))

(defn default-fetch [url [timeout TIMEOUT] [opener urllib.request.urlopen]]
  "(status text) for URL via OPENER; OSError on network failure."
  (with [resp (opener (build-request url) :timeout timeout)]
    (setv status (int (or (getattr resp "status" None) (.getcode resp)))
          body (.read resp))
    #(status (if (isinstance body bytes) (.decode body "utf-8" "replace") body))))

;; ---------------------------------------------------------------- verdicts

(defn bot-page? [text]
  (setv low (.lower text))
  (any (gfor m BOT-MARKERS (in m low))))

(defn url-verdict [status text quote]
  "[verdict detail] for a fetched page."
  (cond (in status BLOCKED-STATUS) ["blocked" f"http {status}"]
        (!= status 200) ["unreachable" f"http {status}"]
        (match-quote quote text) ["ok" ""]
        (bot-page? text) ["blocked" "bot page"]
        True ["mismatch" "quote not found"]))

(defn file-verdict [root rel quote]
  (setv path (try (resolve-in-root root rel) (except [ValueError] None)))
  (if (or (is path None) (not (os.path.isfile path)))
      ["missing-file" "no such file"]
      (with [f (open path :encoding "utf-8")]
        (if (match-quote quote (.read f)) ["ok" ""] ["mismatch" "quote not found"]))))

;; ---------------------------------------------------------------- cache

(defn default-cache-path [root]
  "ROOT/RECORDS/cite-cache.tdg, RECORDS the root's records dir (cv-records)."
  (os.path.join root (records-dir root) "cite-cache.tdg"))

(defn entry-of [node]
  "[key {verdict detail at}] of one (cite-verdict SOURCE QUOTE :verdict V :detail D :at T) form."
  (setv kv (dfor i (range 3 (len node) 2) (str (get node i)) (str (get node (+ i 1)))))
  [(cache-key (str (get node 1)) (str (get node 2)))
   {"verdict" (get kv "verdict") "detail" (get kv "detail") "at" (get kv "at")}])

(defn read-cache [path]
  "The cache dict from an s-expression cache file, {} when absent."
  (if (and path (os.path.isfile path))
      (dict (gfor n (read-file path) :if (and (isinstance n SList) n (= (get n 0) "cite-verdict")) (entry-of n)))
      {}))

(defn cache-form [key entry]
  (setv [source quote] (.split key "\n" 1))
  (SList [(Sym "cite-verdict") (Str source) (Str quote)
          (Kw "verdict") (Str (get entry "verdict")) (Kw "detail") (Str (get entry "detail"))
          (Kw "at") (Str (get entry "at"))]))

(defn write-cache [path cache]
  "Write CACHE as one cite-verdict form per line, sorted by key, atomically."
  (os.makedirs (or (os.path.dirname (os.path.abspath path)) ".") :exist-ok True)
  (atomic-write path (.join "" (gfor k (sorted cache) (+ (write-canonical (cache-form k (get cache k))) "\n")))))

(defn cache-key [source quote] (+ source "\n" quote))

(defn last-seen [name old]
  (setv v (get old "verdict") at (get old "at"))
  ["unreachable" f"{name}; last {v} at {at}"])

(defn url-check [url quote fetch cache now]
  "[verdict detail] for a url cite; records ok and mismatch in CACHE (a dict) when given."
  (setv key (cache-key url quote))
  (try (setv [status text] (fetch url))
       (except [e OSError]
         (setv name (. (type e) __name__) old (when (is-not cache None) (.get cache key)))
         (return (if old
                     (last-seen name old)
                     ["unreachable" name]))))
  (setv v (url-verdict status text quote))
  (when (and (is-not cache None) (in (get v 0) #("ok" "mismatch")))
    (setv (get cache key) {"verdict" (get v 0) "detail" (get v 1) "at" now}))
  v)

;; ---------------------------------------------------------------- driver

(defn cite-parts [node]
  "dict of a (cite ...) node's fields."
  (dfor [k v] (.items (plist (SList (cut node 1 None)))) k (str v)))

(defn malformed [claim]
  (Diagnostic "Q005" "error" "cite needs exactly one of :url and :file" :subject claim))

(defn verdict-diag [r]
  (setv code (.get CODES r.verdict))
  (when code
    (Diagnostic (get code 0) (get code 1) f"{r.verdict}: {r.source} ({r.detail})" :subject r.claim)))

(defn check-cite [model claim node fetch cache now]
  "CiteResult for one cite, or a Q005 Diagnostic."
  (setv c (cite-parts node) url (.get c "url") file (.get c "file") quote (.get c "quote" ""))
  (when (= (is url None) (is file None)) (return (malformed claim)))
  (setv v (if url (url-check url quote fetch cache now) (file-verdict model.root file quote)))
  (CiteResult claim (or url file) (get v 0) (get v 1)))

(defn verify-claims [model [fetch default-fetch] [cache None] [now None]]
  "(results diagnostics) for every cite in MODEL; CACHE is an s-expression cache path or None for no cache."
  (when (not (callable fetch))
    (raise (TypeError f"fetch must be callable, got {(. (type fetch) __name__)}")))
  (setv store (when cache (read-cache cache)) at (or now (utc-now)) results [] diags [])
  (for [claim (of-head model "claim") node (or (field claim "cites") [])]
    (setv r (check-cite model claim.id node fetch store at))
    (if (isinstance r Diagnostic)
        (.append diags r)
        (do (.append results r)
            (setv d (verdict-diag r))
            (when d (.append diags d)))))
  (when cache (write-cache cache store))
  #(results diags))
