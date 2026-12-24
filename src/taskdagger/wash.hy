"Wash as a hot-swappable slot: resolve what fills it, gate when it may run, record passes. Holds no stop rule and never calls a model itself."

(import dataclasses
        dataclasses [dataclass]
        importlib
        os
        re
        hy
        taskdagger.nodes [Sym Kw Str Int SList]
        taskdagger.reader [read-text]
        taskdagger.writer [write-canonical]
        taskdagger.manifest [defaults get-setting records-path]
        taskdagger.fsutil [resolve-in-root atomic-write locked])

(setv PHASES ["design" "blueprint" "executor" "worker"]
      BOUNDARIES ["phase-start" "phase-end" "before-chunk-verification" "before-integration"
                  "before-escalation" "stuck-report"]
      KINDS ["session-sweep" "artifact-review"]
      SLOT-KINDS ["prompt" "program" "skill" "preset" "none"]
      DEFAULT-PARSE "taskdagger.wash_presets.v2_wash:parse-items"
      PRESETS-MODULE "taskdagger.wash_presets")

(defclass WashError [ValueError]
  "Y001 empty about, Y002 record closed, Y003 unknown phase, Y004 not at a gate boundary, Y005 no washer, Y007 bad slot."
  (defn __init__ [self code message]
    (.__init__ (super) f"{code}: {message}")
    (setv self.code code)))

(defclass [(dataclass :frozen True)] Slot []
  #^ str kind
  #^ object target
  #^ object stop
  #^ dict options)

(defclass [(dataclass :frozen True)] Item []
  #^ int n
  #^ str tag
  #^ str text)

(defclass [(dataclass :frozen True)] Pass []
  #^ int n
  #^ int tokens
  #^ int new-items)

(defclass [(dataclass :frozen True)] WashRecord []
  #^ str id
  #^ str washer
  #^ str phase
  #^ str about
  #^ str kind
  #^ Slot slot
  #^ int tokens
  #^ tuple passes
  #^ tuple items
  #^ bool closed
  #^ bool escalate)

;; ---------------------------------------------------------------- slot

(defn slot-error [msg] (WashError "Y007" msg))

(defn plist->dict [xs]
  "A keyword plist (list or dict) as a dict with unmangled string keys."
  (cond (is xs None) {}
        (isinstance xs dict) (dict xs)
        (% (len xs) 2) (raise (slot-error f"options must be a keyword list: {xs !r}"))
        True (dfor i (range 0 (len xs) 2) (.lstrip (str (get xs i)) ":") (get xs (+ i 1)))))

(defn entry-ok? [entry]
  (and (isinstance entry str) (= (.count entry ":") 1) (all (.split entry ":"))))

(defn preset-names []
  (. (importlib.import-module PRESETS-MODULE) PRESETS))

(defn parse-slot-form [form options]
  "A Slot from a manifest wash.slot value."
  (when (or (is form None) (and (isinstance form str) (= form "none")))
    (return (Slot "none" None None options)))
  (when (or (isinstance form str) (not form))
    (raise (slot-error f"unknown wash slot {form !r}")))
  (setv kind (str (get form 0)) rest (list (cut form 1 None)))
  (when (not-in kind SLOT-KINDS) (raise (slot-error f"unknown wash slot kind {kind !r}")))
  (when (= kind "none")
    (when rest (raise (slot-error "slot none takes no target")))
    (return (Slot "none" None None options)))
  (when (or (not rest) (not (isinstance (get rest 0) str)) (not (.strip (get rest 0))))
    (raise (slot-error f"slot {kind} needs a target")))
  (setv target (str (get rest 0)) extra (plist->dict (cut rest 1 None))
        stop (.pop extra "stop" None))
  (when (and (is-not stop None) (not-in kind ["prompt" "skill"]))
    (raise (slot-error f"slot {kind} takes no :stop entry")))
  (when (and (is-not stop None) (not (entry-ok? (str stop))))
    (raise (slot-error f"stop entry must be module:function, got {stop !r}")))
  (when extra (raise (slot-error f"unknown slot keys {(sorted extra)}")))
  (when (and (= kind "program") (not (entry-ok? target)))
    (raise (slot-error f"program entry must be module:function, got {target !r}")))
  (when (and (= kind "preset") (not-in target (preset-names)))
    (raise (slot-error f"unknown preset {target !r}")))
  (Slot kind target (if (is stop None) None (str stop)) options))

(defn resolve-slot [[manifest None] [root "."]]
  "The Slot the manifest's wash.slot names; prompt paths must stay inside ROOT."
  (setv m (or manifest (defaults))
        options (plist->dict (get-setting m "wash.options"))
        slot (parse-slot-form (get-setting m "wash.slot") options))
  (when (= slot.kind "prompt")
    (try (resolve-in-root root slot.target)
         (except [e ValueError] (raise (slot-error f"prompt path {slot.target !r}: {e}")))))
  slot)

(defn no-wash? [slot]
  (or (= slot.kind "none") (and (= slot.kind "preset") (= slot.target "none"))))

;; ---------------------------------------------------------------- start and gates

(defn check-phase [phase]
  (when (not-in phase PHASES)
    (raise (WashError "Y003" f"unknown phase {phase !r}; expected one of {PHASES}")))
  phase)

(defn next-id [washer phase existing]
  (setv rx (re.compile (+ (re.escape f"{washer}-{phase}-") r"\d+")))
  (+ f"{washer}-{phase}-" (str (+ 1 (len (lfor e existing :if (re.fullmatch rx (str e)) e))))))

(defn start [phase about washer slot [kind "session-sweep"] [existing #()] [env None]]
  "A new open WashRecord; an empty WASHER falls back to env TASKDAGGER_WASH_ID."
  (when (or (not (isinstance about str)) (not (.strip about)))
    (raise (WashError "Y001" "wash about must be a non-blank string")))
  (check-phase phase)
  (setv washer (or washer (.get (if (is env None) os.environ env) "TASKDAGGER_WASH_ID")))
  (when (not washer)
    (raise (WashError "Y005" "missing washer identity")))
  (when (not-in kind KINDS) (raise (ValueError f"unknown wash kind {kind !r}")))
  (when (not (isinstance slot Slot))
    (raise (TypeError f"slot must be a Slot, got {(. (type slot) __name__)}")))
  (WashRecord (next-id washer phase existing) washer phase about kind slot 0 #() #() False False))

(defn allowed [phase boundary [manifest None] [task-override None]]
  "True at a gate BOUNDARY when PHASE washing is on and the slot is filled; a task override wins over the phase setting."
  (when (not-in boundary BOUNDARIES)
    (raise (WashError "Y004" f"{boundary !r} is not a wash gate boundary")))
  (check-phase phase)
  (setv m (or manifest (defaults)))
  (cond (no-wash? (resolve-slot m)) False
        (is-not task-override None) (bool task-override)
        True (bool (get-setting m f"wash.{phase}"))))

;; ---------------------------------------------------------------- passes

(defn scope-line [record]
  f"Scope: phase {record.phase}, about {record.about}.")

(defn load-entry [entry]
  "The callable a 'module:function' entry names (function name hy-mangled)."
  (when (not (entry-ok? entry)) (raise (slot-error f"bad entry {entry !r}")))
  (setv [mod name] (.split entry ":"))
  (try (getattr (importlib.import-module mod) (hy.mangle name))
       (except [e [ImportError AttributeError]] (raise (slot-error f"cannot load {entry !r}: {e}")))))

(defn slot-text [slot options]
  (if (= slot.kind "skill")
      f"Use the skill {slot.target}."
      (do (setv path (resolve-in-root (.get options "root" ".") slot.target))
          (when (not (os.path.isfile path)) (raise (slot-error f"prompt file not found: {slot.target}")))
          (with [f (open path :encoding "utf-8")] (.read f)))))

(defn reply-parts [reply]
  "(text, tokens) from a model reply: a str, or a (text, tokens) pair."
  (if (isinstance reply str) #(reply 0) #((get reply 0) (int (get reply 1)))))

(defn append-pass [record pairs escalate tokens]
  "RECORD with one more Pass whose items are PAIRS (tag, text) appended."
  (when (< tokens 0) (raise (ValueError f"tokens must be >= 0, got {tokens}")))
  (setv base (len record.items)
        new (tuple (gfor [i [tag text]] (enumerate pairs) (Item (+ base i 1) (str tag) (str text)))))
  (dataclasses.replace record
    :tokens (+ record.tokens tokens)
    :passes (+ record.passes #((Pass (+ 1 (len record.passes)) tokens (len new))))
    :items (+ record.items new)
    :escalate (or record.escalate (bool escalate))))

(defn text-pass [record call-model options]
  "One generation of a prompt or skill slot: scope line first, then the slot's text; parse and append. Closed when the generation ends unless the slot's :stop entry decides."
  (setv slot record.slot
        [text tokens] (reply-parts (call-model (+ (scope-line record) "\n" (slot-text slot options))))
        [pairs escalate] ((load-entry (.get options "parse" DEFAULT-PARSE)) text)
        new (append-pass record pairs escalate tokens))
  (dataclasses.replace new :closed (if slot.stop (bool ((load-entry slot.stop) new)) True)))

(defn extends? [old new]
  (and (= (cut new.passes 0 (len old.passes)) old.passes)
       (= (cut new.items 0 (len old.items)) old.items)
       (= #(new.id new.washer new.phase new.about new.kind new.slot)
          #(old.id old.washer old.phase old.about old.kind old.slot))))

(defn entry-pass [record call-model options run]
  "One pass of a program or preset entry, which returns (record, closed)."
  (setv [new closed] (run record call-model options))
  (when (not (and (isinstance new WashRecord) (extends? record new)))
    (raise (ValueError "a wash entry must return the record with passes and items only appended")))
  (dataclasses.replace new :closed (bool closed)))

(defn run-pass [record call-model [options None]]
  "Run one pass through RECORD's slot; earlier passes and items are kept unchanged."
  (when (not (isinstance record WashRecord))
    (raise (TypeError f"record must be a WashRecord, got {(. (type record) __name__)}")))
  (when record.closed
    (raise (WashError "Y002" f"wash record {record.id} is closed")))
  (setv opts (| (dict record.slot.options) (plist->dict options)) slot record.slot)
  (cond (= slot.kind "none") (dataclasses.replace record :closed True)
        (in slot.kind ["prompt" "skill"]) (text-pass record call-model opts)
        (= slot.kind "program") (entry-pass record call-model opts (load-entry slot.target))
        (= slot.kind "preset")
        (entry-pass record call-model opts
                    (. ((. (importlib.import-module PRESETS-MODULE) load-preset) slot.target) run))
        True (raise (slot-error f"unknown slot kind {slot.kind !r}"))))

;; ---------------------------------------------------------------- store

(setv TYPES {"WashRecord" WashRecord "Pass" Pass "Item" Item "Slot" Slot})

(defn to-node [x]
  (cond (is x None) (Sym "nil")
        (isinstance x bool) (Sym (if x "true" "false"))
        (isinstance x int) (Int x)
        (isinstance x str) (Str x)
        (isinstance x #(tuple list)) (SList (lfor y x (to-node y)))
        (isinstance x dict)
        (SList [(Sym "Dict") #* (lfor k (sorted x) y [(Str (str k)) (to-node (get x k))] y)])
        (dataclasses.is-dataclass x)
        (SList [(Sym (. (type x) __name__))
                #* (lfor f (dataclasses.fields x) y [(Kw (hy.unmangle f.name)) (to-node (getattr x f.name))] y)])
        True (raise (TypeError f"cannot store {(. (type x) __name__)}"))))

(defn from-node [node]
  (cond (isinstance node Sym) (get {"true" True "false" False "nil" None} (str node))
        (isinstance node Int) (int node)
        (isinstance node Str) (str node)
        (and node (isinstance (get node 0) Sym) (= (str (get node 0)) "Dict"))
        (dfor i (range 1 (len node) 2) (str (get node i)) (from-node (get node (+ i 1))))
        (and node (isinstance (get node 0) Sym) (in (str (get node 0)) TYPES))
        ((get TYPES (str (get node 0)))
          #** (dfor i (range 1 (len node) 2) (hy.mangle (str (get node i))) (from-node (get node (+ i 1)))))
        True (tuple (map from-node node))))

(defn record-dir [root manifest env]
  "ROOT-relative wash record dir: env TASKDAGGER_WASH_DIR, else the wash.record-path setting resolved against RECORDS."
  (or (.get (if (is env None) os.environ env) "TASKDAGGER_WASH_DIR")
      (records-path root (get-setting (or manifest (defaults)) "wash.record-path"))))

(defn record-rel [root record-id manifest env]
  (+ (.rstrip (record-dir root manifest env) "/") "/" record-id ".tdg"))

(defn save-record [root record [manifest None] [env None]]
  "Write RECORD as canonical data under the wash record dir; root-relative path."
  (when (not (isinstance record WashRecord))
    (raise (TypeError f"record must be a WashRecord, got {(. (type record) __name__)}")))
  (setv rel (record-rel root record.id manifest env) full (resolve-in-root root rel))
  (os.makedirs (os.path.dirname full) :exist-ok True)
  (with [_ (locked full)]
    (atomic-write full (+ (write-canonical (to-node record)) "\n")))
  rel)

(defn load-record [root id [manifest None] [env None]]
  "The WashRecord saved as ID; FileNotFoundError when absent."
  (setv full (resolve-in-root root (record-rel root id manifest env)))
  (when (not (os.path.isfile full))
    (raise (FileNotFoundError f"wash record not found: {id}")))
  (with [f (open full :encoding "utf-8")]
    (from-node (get (read-text (.read f) full) 0))))

(defn worker-counts [root [manifest None] [env None]]
  "(washer, passes, tokens, closed) of every worker-phase record, sorted by washer."
  (when (not (os.path.isdir root))
    (raise (FileNotFoundError f"root not found: {root}")))
  (setv d (resolve-in-root root (record-dir root manifest env)))
  (when (not (os.path.isdir d)) (return []))
  (setv recs (lfor name (sorted (os.listdir d)) :if (.endswith name ".tdg")
                   :setv r (load-record root (cut name 0 -4) manifest env)
                   :if (= r.phase "worker") r))
  (sorted (lfor r recs #(r.washer (len r.passes) r.tokens r.closed)) :key (fn [t] (get t 0))))
