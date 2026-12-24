"The base language: tool-side Hy macros and runtime that define and evaluate tree forms. Effects are injected; nothing above t1 is imported."

(import types
        dataclasses [dataclass]
        hy
        hy.models [Expression Symbol Keyword String Integer List]
        taskdagger.diag [Diagnostic]
        taskdagger.nodes [SList Sym Kw Str Int Code node-kind]
        taskdagger.writer [write-canonical WriteError]
        taskdagger.vocab [load-vocab])

(setv EFFECT-NAMES (frozenset ["fetch" "clock" "read-file" "match-quote" "gloss"])
      HELPER-NAMES (frozenset ["form-of" "sym" "kw" "true" "false"])
      RUNTIME "__td_base__")

(defclass BaseError [Exception]
  "X001 wrong kind for a slot, X003 project macro takes a base head, X021 missing effect."
  (defn __init__ [self code message [subject None]]
    (.__init__ (super) f"{code}: {message}")
    (setv self.code code self.subject subject)))

(defclass [(dataclass :frozen True)] Verdict []
  "A citation's verdict: ok, mismatch or unreachable, and a detail line."
  #^ str verdict
  #^ str detail)

(defclass [(dataclass :frozen True)] Record []
  "The canonical record a base form evaluates to: its head and its nodes."
  #^ str head
  #^ SList node)

(defn base-heads []
  "Every head the shipped vocab files declare."
  (frozenset (. (load-vocab) forms)))

;; ---------- nodes <-> Hy models ----------

(defn model->node [m]
  "Node for Hy model M; a bracket list is a list (canonical has no brackets); other Hy-only syntax becomes Code."
  (cond (isinstance m #(Expression List)) (SList (lfor x m (model->node x)))
        (isinstance m Keyword) (Kw (. m name))
        (isinstance m Symbol) (Sym (str m))
        (isinstance m String) (Str (str m))
        (and (isinstance m Integer) (not (isinstance m bool))) (Int (int m))
        True (Code m (hy.repr m))))

(defn node->model [node]
  "Hy model for NODE: its canonical text read with Hy, or built directly when it holds Code."
  (empty-as-list (try (hy.read (write-canonical node))
                      (except [WriteError] (build-model node)))))

(defn empty-as-list [m]
  "M with every empty expression () made the empty list [], which is what canonical () means; Hy cannot compile ()."
  (cond (and (isinstance m Expression) (= (len m) 0)) (List [])
        (isinstance m Expression) (Expression (lfor x m (empty-as-list x)))
        True m))

(defn build-model [node]
  (setv k (node-kind node))
  (cond (= k "list") (Expression (lfor x node (build-model x)))
        (= k "sym") (Symbol (str node))
        (= k "kw") (Keyword (str node))
        (= k "str") (String (str node))
        (= k "int") (Integer (int node))
        True node.model))

;; ---------- helpers macro bodies may use ----------

(defn form-of [head #* args #** fields]
  "The form (HEAD ARG ... :KEY VALUE ...) as a Hy model; keyword arguments (Hy :key value in a call) become fields in order."
  (Expression (+ [(Symbol head)] (list args)
                 (lfor [k v] (.items fields) x [(Keyword (hy.unmangle k)) v] x))))

(defn sym [text] (Symbol text))

(defn kw [text] (Keyword text))

;; ---------- the Env ----------

(defclass Env []
  "A base environment: a fresh Hy module holding base macros, project macros, helpers and injected effects."
  (defn __init__ [self module heads effects]
    (setv self.module module self.heads heads self.effects effects))
  (defn names [self]
    "Every name the Env holds: macros, helpers and effects."
    (| (set (gfor k (. self.module _hy_macros) (hy.unmangle k)))
       (set (gfor k (. self.module __dict__) :if (not (.startswith k "_")) (hy.unmangle k)))))
  (defn effect [self name subject]
    "The injected effect NAME, or BaseError X021."
    (when (not-in name self.effects)
      (raise (BaseError "X021" f"{subject} needs the effect {name}, which was not injected" name)))
    (get self.effects name)))

(defn kw-pairs [args]
  "Keyword name -> value model of ARGS (Hy models)."
  (setv out {} i 0 items (list args))
  (while (< i (len items))
    (if (and (isinstance (get items i) Keyword) (< (+ i 1) (len items)))
        (do (setv (get out (. (get items i) name)) (get items (+ i 1))) (+= i 2))
        (+= i 1)))
  out)

(defn quoted [x] (Expression [(Symbol "quote") x]))

(defn runtime-call [fname #* args]
  "Expansion calling runtime function FNAME of the env."
  (Expression (+ [(Expression [(Symbol ".") (Symbol RUNTIME) (Symbol fname)])] (list args))))

(defn record-macro [head]
  "Base macro for HEAD: expands to the form's canonical record."
  (fn [#* args] (runtime-call "record" (String head) (quoted (Expression args)))))

(defn quoting-macro [fname head]
  (fn [#* args] (runtime-call fname (String head) (quoted (Expression args)))))

(defn project-macro-form [env args]
  "(defmacro NAME [PARAMS] BODY ...) for (macro NAME (PARAMS) :key val ... BODY ...); X003 for a base head."
  (setv items (list args)
        name (str (get items 0))
        params (get items 1)
        i 2)
  (when (in name env.heads)
    (raise (BaseError "X003" f"project macro {name} takes a base head" name)))
  (while (and (< i (len items)) (isinstance (get items i) Keyword)) (+= i 2))
  (Expression (+ [(Symbol "defmacro") (Symbol name) (List (list params))] (cut items i None))))

;; ---------- runtime the base macros call ----------

(defn slot-str [head kws name]
  "The str in slot NAME of KWS, None when absent, BaseError X001 when not a string."
  (setv v (.get kws name))
  (when (and (is-not v None) (not (isinstance v String)))
    (raise (BaseError "X001" f"({head} :{name} ...) needs a string" head)))
  (if (is v None) None (str v)))

(defn verdict-of [result]
  "Verdict from a match-quote result: a verdict str or a (verdict, detail) pair."
  (if (isinstance result str)
      (Verdict result "")
      (Verdict (str (get result 0)) (str (get result 1)))))

(defn eval-cite [env args]
  "Verdict of a (cite :url U :file F :quote Q) form whose args are Hy models."
  (setv kws (kw-pairs args)
        url (slot-str "cite" kws "url")
        path (slot-str "cite" kws "file")
        quote (slot-str "cite" kws "quote"))
  (when (is quote None)
    (raise (BaseError "X001" "(cite ...) needs :quote" "cite")))
  (setv source (if (is-not path None) (env.effect "read-file" "cite") (env.effect "fetch" "cite"))
        matcher (env.effect "match-quote" "cite"))
  (try (setv text (source (if (is-not path None) path url)))
       (except [e Exception] (return (Verdict "unreachable" (str e)))))
  (verdict-of (matcher text quote)))

(defn cite-args? [m]
  (and (isinstance m Expression) m (= (str (get m 0)) "cite")))

(defn eval-claim [env args]
  "The verdicts of a claim's cites, in order."
  (setv cites (.get (kw-pairs args) "cites"))
  (if (isinstance cites #(Expression List))
      (lfor c cites :if (cite-args? c) (eval-cite env (cut c 1 None)))
      []))

(defn make-runtime [env]
  "The runtime object base expansions call."
  (types.SimpleNamespace
    :record (fn [head args] (Record head (model->node (Expression (+ [(Symbol head)] (list args))))))
    :cite (fn [head args] (eval-cite env args))
    :claim (fn [head args] (eval-claim env args))
    :gloss (fn [head args] ((env.effect "gloss" head) (model->node (Expression args))))))

(defn install-base-macros [env]
  (setv table (. env.module _hy_macros))
  (for [h env.heads]
    (setv (get table (hy.mangle h)) (record-macro h)))
  (setv (get table "cite") (quoting-macro "cite" "cite")
        (get table "claim") (quoting-macro "claim" "claim")
        (get table "gloss") (quoting-macro "gloss" "gloss")
        (get table "macro") (fn [#* args] (project-macro-form env args))))

(defn check-effects [effects]
  (when (not (isinstance effects dict))
    (raise (TypeError f"effects must be a dict, got {(. (type effects) __name__)}")))
  (setv unknown (- (set effects) EFFECT-NAMES))
  (when unknown
    (raise (TypeError f"unknown effects: {(sorted unknown)}")))
  effects)

(defn base-env [[macros None] [effects None]]
  "Env with the base macros, the project MACROS (name -> (macro ...) node) and the injected EFFECTS."
  (setv effs (check-effects (if (is effects None) {} effects))
        heads (base-heads))
  (for [name (or macros {})]
    (when (in name heads)
      (raise (BaseError "X003" f"project macro {name} takes a base head" name))))
  (setv module (types.ModuleType "taskdagger_env"))
  (setv module._hy_macros {} env (Env module heads effs))
  (setattr module RUNTIME (make-runtime env))
  (for [[name f] [["form-of" form-of] ["sym" sym] ["kw" kw] ["true" True] ["false" False]]]
    (setattr module (hy.mangle name) f))
  (for [[name f] (.items effs)]
    (setattr module (hy.mangle name) f))
  (install-base-macros env)
  (for [node (.values (or macros {}))]
    (eval-form node env))
  env)

(defn base-error-in [e]
  "The BaseError E is or wraps (Hy wraps macro-time errors), else None."
  (setv seen 0)
  (while (and (is-not e None) (< seen 10))
    (when (isinstance e BaseError) (return e))
    (setv e (or e.__cause__ e.__context__) seen (+ seen 1)))
  None)

(defn eval-form [node env]
  "Value of NODE evaluated in ENV; BaseError passes through unwrapped."
  (try (hy.eval (node->model node) :module env.module)
       (except [e Exception]
         (setv b (base-error-in e))
         (if b (raise b) (raise)))))

(defn check-parts [check]
  "NAME, ID and PRED node of a (check NAME :of ID PRED) node."
  (setv items (list check) name (str (get items 1)) i 2 of None pred None)
  (while (< i (len items))
    (setv x (get items i))
    (cond (and (isinstance x Kw) (< (+ i 1) (len items)))
            (do (when (= (str x) "of") (setv of (str (get items (+ i 1))))) (+= i 2))
          True (do (setv pred x) (+= i 1))))
  #(name of pred))

(defclass FieldView [dict]
  "A form's fields by name; a missing field reads as None."
  (defn __missing__ [self key] None))

(defn run-check [check model env]
  "(:name :of :held) for a check whose predicate runs, else Diagnostic X020."
  (setv [name of pred] (check-parts check)
        form (.get model.index of)
        node (FieldView (if form form.fields {})))
  (try (setv held (bool (hy.eval (node->model pred)
                                  :globals (| (dict (. env.module __dict__)) {"model" model "node" node})
                                  :module env.module)))
       (except [e Exception]
         (return (Diagnostic "X020" "error" f"check {name} raised {(. (type e) __name__)}: {e}"
                             :subject f"check {name}"))))
  {"name" name "of" of "held" held})
