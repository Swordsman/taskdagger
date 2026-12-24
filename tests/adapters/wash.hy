(import shutil
        os
        re
        tempfile
        taskdagger.wash :as w
        taskdagger.wash_presets [check-text]
        taskdagger.manifest [defaults]
        taskdagger.nodes [Kw])

(setv UNSET (object))

(defn ordered [#* kvs]
  "An ordered keyword plist (fixtures list keys in authored, not sorted, order)."
  (lfor [i x] (enumerate kvs) (if (= (% i 2) 0) (Kw x) x)))

(defn manifest-with [slot]
  (setv m (defaults))
  (when (is-not slot UNSET) (setv (get (get m "wash") "slot") slot))
  m)

(defn slot-summary [[slot UNSET]]
  (setv s (w.resolve-slot (manifest-with slot)))
  (ordered "kind" s.kind "target" s.target))

(defn wash-start-summary [phase about washer [existing #()]]
  (setv r (w.start phase about washer (w.resolve-slot) :existing (tuple existing)))
  (ordered "id" r.id "closed" r.closed "tokens" r.tokens))

(defn allowed-with-slot [phase boundary [slot UNSET] [task-override None]]
  (w.allowed phase boundary (manifest-with slot) task-override))

;; ---------------------------------------------------------------- fake model and entries

(defn parse-lines [text]
  "Fake parser: every non-empty line is one item."
  #((lfor line (.splitlines text) :if (.strip line) #("A" (.strip line))) False))

(defn close-after-two [record call-model options]
  "Fake program: one model call per pass, every line an item, closed after its second pass."
  (setv [items _] (parse-lines (call-model (w.scope-line record)))
        new (w.append-pass record items False 0))
  #(new (>= (len new.passes) 2)))

(defn never-stop [record]
  "Fake :stop entry: never closes, so the caller decides how many generations run."
  False)

(defn fake-model [script]
  "A call-model that records prompts and replies per SCRIPT."
  (setv sent [] n [0])
  (defn call [prompt]
    (.append sent prompt)
    (setv (get n 0) (+ 1 (get n 0)) k (get n 0))
    (cond (= script "empty") ""
          (= script "three-items") (.join "\n" (lfor i (range 3) f"item {k}.{i}"))
          (= script "monotone") (.join "\n" (lfor i (range 2) f"point {k}.{i}"))
          True (raise (ValueError f"unknown script {script}"))))
  #(call sent))

(defn prompt-facts [record prompt]
  (setv low (.lower prompt))
  (ordered "scope-first" (= (get (.splitlines prompt) 0) (w.scope-line record))
           "names-stop" (bool (or (check-text prompt) (in "budget" low) (re.search r"\bitems?\s+count" low)))))

(defn run-fake [slot script passes [force False]]
  (setv m (manifest-with slot) s (w.resolve-slot m) [call sent] (fake-model script)
        r (w.start "worker" "parser module" "w9" s) recs [r]
        opts (if (in s.kind ["prompt" "skill"]) {"parse" "tests.adapters.wash:parse-lines"} {}))
  (for [_ (range passes)]
    (when (and (. (get recs -1) closed) (not force)) (break))
    (.append recs (w.run-pass (get recs -1) call opts)))
  (assert (all (gfor [a b] (zip recs (cut recs 1 None)) (= (cut b.items 0 (len a.items)) a.items))))
  (setv last (get recs -1))
  (ordered "closed" last.closed "passes" (len last.passes) "items" (len last.items)
           "prompt-facts" (prompt-facts r (get sent 0))))

;; ---------------------------------------------------------------- store

(defn settings [setting]
  (setv m (defaults))
  (when (is-not setting None) (setv (get (get m "wash") "record-path") setting))
  m)

(defn env-dict [env]
  (dfor i (range 0 (len (or env [])) 2) (get env i) (get env (+ i 1))))

(defn wash-save [[env None] [setting None] [raw None] [root None]]
  "ROOT, when given, is copied into the temporary root first, so its records dir applies."
  (with [tmp (tempfile.TemporaryDirectory)]
    (when (is-not root None) (shutil.copytree (str root) tmp :dirs-exist-ok True))
    (setv rec (if (is-not raw None) raw (w.start "design" "x" "w1" (w.resolve-slot)))
          p (w.save-record tmp rec (settings setting) (env-dict env)))
    (ordered "path" p "exists" (os.path.isfile (os.path.join tmp p)))))

(defn wash-roundtrip [[env None] [load None]]
  (with [tmp (tempfile.TemporaryDirectory)]
    (setv rec (w.append-pass (w.start "design" "x" "w1" (w.Slot "prompt" "p.md" "m:f" {"parse" "a:b" "n" 3}))
                             [#("A" "`f-a` one") #("C" "maybe")] False 10)
          e (env-dict env))
    (w.save-record tmp rec None e)
    {"equal" (= (w.load-record tmp (or load rec.id) None e) rec)}))
