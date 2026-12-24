(import taskdagger.expand :as x
        taskdagger.loader [load-texts])

(defn texts-dict [texts]
  (dfor i (range 0 (len texts) 2) (get texts i) (get texts (+ i 1))))

(defn load [texts] (get (load-texts (texts-dict texts)) 0))

(defn macro-names [[texts None] [raw None]]
  (setv [table diags] (x.collect-macros (if (is texts None) raw (load texts))))
  {"names" (list table) "codes" (lfor d diags d.code)})

(setv FAKES {"view" (fn [m] {"V.md" "view\n"}) "dup-view" (fn [m] {"V.md" "again\n"})})

(defn expand-summary [[texts None] [raw None] [fakes None]]
  (when (is texts None) (return (x.expand-tree raw {})))
  (setv model (load texts)
        [table diags] (x.collect-macros model)
        e (x.expand-tree model table (tuple (gfor f (or fakes []) (get FAKES f)))))
  {"outputs" (sorted e.outputs)
   "contracts" (sorted (gfor [i n] e.forms :if (= (str (get n 0)) "contract") i))
   "codes" (lfor d (+ diags e.diagnostics) d.code)})

(defn reformat [text]
  (+ ";; a comment\n" (.replace text " :" "   :")))

(defn digest-facts [[texts None] [raw None]]
  (when (is texts None) (return (x.expansion-digest raw)))
  (setv a (x.expansion-digest (x.expand-tree (load texts) {}))
        b (x.expansion-digest (x.expand-tree (load (lfor [i t] (enumerate texts) (if (% i 2) (reformat t) t))) {})))
  {"equal" (= a b) "length" (len a)})

(defn digest-of [texts id]
  "contract-digest of ID with a fake hasher that returns write-canonical of the node."
  (import taskdagger.writer [write-canonical])
  (setv model (load texts) [table _] (x.collect-macros model))
  (x.contract-digest (x.expand-tree model table) id write-canonical))

(defn contract-ids [model]
  (sorted (gfor f model.forms :if (= f.head "contract") f.id)))

(defn expanded-summary [[texts None] [raw None]]
  "(:contracts SORTED-IDS :files FILES :expansion BOOL) of expanded over the model of TEXTS; RAW goes straight in."
  (when (is texts None) (return (x.expanded raw)))
  (setv [xmodel e] (x.expanded (load texts)))
  {"contracts" (contract-ids xmodel)
   "files" (sorted (sfor f xmodel.forms :if (= f.head "contract") f.file))
   "expansion" (is-not e None)})

(defn load-expanded-summary [root [maturity False]]
  "(:contracts SORTED-IDS :codes CODES) of load-expanded(ROOT); with MATURITY, (:codes CODES :maturity (ID M ...))."
  (when maturity (return (maturities root)))
  (setv [xmodel diags] (x.load-expanded root))
  {"contracts" (contract-ids xmodel) "codes" (lfor d diags d.code)})

(defn maturities [root]
  "(:codes CODES :maturity (ID M ...)) of load-expanded(ROOT): each contract's stamped maturity in load order."
  (import taskdagger.model [field])
  (setv [xmodel diags] (x.load-expanded root))
  {"codes" (lfor d diags d.code)
   "maturity" (lfor f xmodel.forms :if (= f.head "contract") y [f.id (str (field f "maturity"))] y)})
