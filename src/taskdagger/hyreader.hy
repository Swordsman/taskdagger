"Reader built on hy.read-many: ordinary Hy source into nodes, and the proof that canonical text means the same to Hy."

(import hy
        hy.models [Symbol Keyword String Integer Expression]
        taskdagger.nodes [Pos Sym Kw Str Int SList Code node-kind]
        taskdagger.reader [ReadError read-text]
        taskdagger.diag [Diagnostic])

(defn model-pos [model origin]
  "Pos of a Hy MODEL, or None when Hy gave no usable position."
  (setv line (getattr model "start_line" None)
        col (getattr model "start_column" None))
  (if (and (isinstance line int) (isinstance col int) (>= line 1) (>= col 1))
      (Pos origin line col)
      None))

(defn convert [model origin]
  "Node for one Hy MODEL; ReadError R100 for any model outside the one grammar."
  (setv pos (model-pos model origin)
        t (type model))
  (cond (is t Symbol) (Sym (str model) pos)
        (is t Keyword) (Kw model.name pos)
        (is t String) (Str (str model) pos)
        (is t Integer) (Int (int model) pos)
        (is t Expression) (SList (lfor m model (convert m origin)) pos)
        True (raise (ReadError "R100" f"Hy model {t.__name__} is outside the grammar" pos))))

(defn read-hy [text [origin "<text>"]]
  "Every top-level form of TEXT read by Hy's reader, as nodes; never compiles or evaluates."
  (lfor m (hy.read-many text :filename origin) (convert m origin)))

(defn source-slice [model lines]
  "Source text of MODEL cut from LINES by its start and end position, or None."
  (setv sl (getattr model "start_line" None) sc (getattr model "start_column" None)
        el (getattr model "end_line" None) ec (getattr model "end_column" None))
  (when (not (all (gfor v [sl sc el ec] (and (isinstance v int) (>= v 1)))))
    (return None))
  (when (> el (len lines)) (return None))
  (if (= sl el)
      (cut (get lines (- sl 1)) (- sc 1) ec)
      (.join "\n" (+ [(cut (get lines (- sl 1)) (- sc 1) None)]
                     (cut lines sl (- el 1))
                     [(cut (get lines (- el 1)) 0 ec)]))))

(defn convert-source [model origin lines]
  "Node for one Hy MODEL of ordinary source; models the canonical grammar cannot spell become Code."
  (setv pos (model-pos model origin)
        t (type model))
  (cond (in t #(Symbol Keyword String Integer)) (convert model origin)
        (is t Expression) (SList (lfor m model (convert-source m origin lines)) pos)
        True (Code model (or (source-slice model lines) (hy.repr model)) pos)))

(defn read-hy-source [text [origin "<text>"]]
  "Every top-level form of ordinary Hy TEXT as nodes; Hy-only syntax becomes Code; never compiles."
  (when (not (isinstance text str))
    (raise (TypeError f"read-hy-source needs str text, got {(. (type text) __name__)}")))
  (setv lines (.split text "\n"))
  (lfor m (hy.read-many text :filename origin) (convert-source m origin lines)))

(defn same-kind-and-value? [a b]
  (and (= (node-kind a) (node-kind b))
       (or (= (node-kind a) "list") (= a b))))

(defn first-difference [a b [path #()]]
  "Index path of the first place where node lists A and B differ, or None."
  (for [i (range (max (len a) (len b)))]
    (setv here (+ path #(i)))
    (when (or (>= i (len a)) (>= i (len b)))
      (return here))
    (setv x (get a i) y (get b i))
    (when (not (same-kind-and-value? x y))
      (return here))
    (when (= (node-kind x) "list")
      (setv sub (first-difference x y here))
      (when (is-not sub None) (return sub))))
  None)

(defn path-text [path]
  (.join "/" (map str path)))

(defn try-read [reader text origin errors]
  "[nodes None] on success, [None error] when READER raises one of ERRORS."
  (try
    #((reader text origin) None)
    (except [e errors] #(None e))))

(defn dual-check [text [origin "<text>"]]
  "[] when both readers agree; R200 when they differ; R201 when exactly one fails."
  (setv [mine my-err] (try-read read-text text origin ReadError)
        [theirs hy-err] (try-read read-hy text origin Exception))
  (cond (and my-err hy-err) []
        (or my-err hy-err)
          [(Diagnostic :code "R201" :severity "error" :subject origin
                       :pos (getattr (or my-err hy-err) "pos" None)
                       :message (+ (if my-err "in-house reader" "Hy reader")
                                   f" alone refuses the text: {(or my-err hy-err)}"))]
        True
          (do (setv diff (first-difference mine theirs))
              (if (is diff None)
                  []
                  [(Diagnostic :code "R200" :severity "error" :subject (path-text diff)
                               :message f"readers disagree at form path {(path-text diff)}")]))))
