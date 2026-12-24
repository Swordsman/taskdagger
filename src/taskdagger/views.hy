"Graph views of the model or plan in Mermaid, DOT and ASCII, sharing node ids across views."

(import re
        dataclasses [dataclass]
        taskdagger.model [Model field ids of-head children]
        taskdagger.plan [Plan])

(defclass ViewError [ValueError]
  "A view that cannot be drawn; .code is VW001, .subject the node id."
  (defn __init__ [self code message [subject None]]
    (.__init__ (super) message)
    (setv self.code code self.message message self.subject subject)))

(defclass [(dataclass :frozen True)] Graph []
  "Sorted nodes (form ids), sorted edges (src dst), sorted groups (name members)."
  #^ tuple nodes
  #^ tuple edges
  #^ tuple groups)

(setv VIEWS #("contract-hierarchy" "build-dag" "why-chain")
      WHY-HEADS #("why" "what" "how" "contract"))

(defn node-id [form-id]
  "FORM-ID with every character outside [A-Za-z0-9_] replaced by _."
  (re.sub r"[^A-Za-z0-9_]" "_" (str form-id)))

;; ---------------------------------------------------------------- graph extraction

(defn need [source cls view]
  (when (not (isinstance source cls))
    (raise (ValueError f"view {view} needs a {(. cls __name__)}, got {(. (type source) __name__)}"))))

(defn hierarchy-parts [model]
  (setv forms (of-head model "contract"))
  [(lfor f forms f.id)
   (lfor f forms c (children model f.id) #(f.id c.id))
   []])

(defn why-parts [model]
  (setv forms (lfor h WHY-HEADS f (of-head model h) :if f.id f))
  [(lfor f forms f.id)
   (lfor f forms t (ids (field f "for")) #(f.id t))
   []])

(defn dag-parts [plan]
  (setv chunks {})
  (for [[tid t] (.items plan.tasks)]
    (when (is-not t.chunk None)
      (.append (.setdefault chunks t.chunk []) tid)))
  [(list plan.tasks)
   (lfor e plan.edges #(e.src e.dst))
   (lfor [c ms] (.items chunks) #(c (tuple (sorted ms))))])

(defn view-parts [source view]
  (cond (= view "contract-hierarchy") (do (need source Model view) (hierarchy-parts source))
        (= view "why-chain") (do (need source Model view) (why-parts source))
        (= view "build-dag") (do (need source Plan view) (dag-parts source))
        True (raise (ValueError f"unknown view {view !r}; expected one of {VIEWS}"))))

(defn check-collisions [names]
  (setv seen {})
  (for [n (sorted names)]
    (setv k (node-id n))
    (when (and (in k seen) (!= (get seen k) n))
      (raise (ViewError "VW001" f"ids {(get seen k)} and {n} share node id {k}" k)))
    (setv (get seen k) n)))

(defn graph-of [source view]
  "The Graph of SOURCE (a Model, or a Plan for build-dag) for VIEW."
  (setv [nodes edges groups] (view-parts source (str view))
        all-nodes (set (+ (list nodes) (lfor e edges x e x))))
  (check-collisions all-nodes)
  (Graph (tuple (sorted all-nodes)) (tuple (sorted (set edges))) (tuple (sorted groups))))

;; ---------------------------------------------------------------- renderers

(defn mermaid-text [g]
  (setv out ["graph TD"])
  (for [n g.nodes] (.append out f"  {(node-id n)}[\"{n}\"]"))
  (for [[name ms] g.groups]
    (.append out f"  subgraph {(node-id name)}")
    (for [m ms] (.append out f"    {(node-id m)}"))
    (.append out "  end"))
  (for [[a b] g.edges] (.append out f"  {(node-id a)} --> {(node-id b)}"))
  (+ (.join "\n" out) "\n"))

(defn dot-text [g view]
  (setv name (.replace view "-" "_") out [f"digraph {name} {{"])
  (for [n g.nodes] (.append out f"  {(node-id n)} [label=\"{n}\"];"))
  (for [[grp ms] g.groups]
    (setv body (.join " " (gfor m ms (+ (node-id m) ";"))))
    (.append out f"  subgraph cluster_{(node-id grp)} {{ {body} }}"))
  (for [[a b] g.edges] (.append out f"  {(node-id a)} -> {(node-id b)};"))
  (.append out "}")
  (+ (.join "\n" out) "\n"))

(defn ascii-walk [node kids seen depth out]
  (setv pad (* "  " depth))
  (if (in node seen)
      (.append out f"{pad}{node} (see above)")
      (do (.add seen node)
          (.append out f"{pad}{node}")
          (for [k (.get kids node [])] (ascii-walk k kids seen (+ depth 1) out)))))

(defn ascii-text [g]
  (setv kids {} targets (set (gfor [_ b] g.edges b)) seen (set) out [])
  (for [[a b] g.edges] (.append (.setdefault kids a []) b))
  (for [r (+ (lfor n g.nodes :if (not-in n targets) n) (list g.nodes))]
    (when (not-in r seen) (ascii-walk r kids seen 0 out)))
  (+ (.join "\n" out) "\n"))

(defn mermaid [source view] (mermaid-text (graph-of source view)))
(defn dot [source view] (dot-text (graph-of source view) (str view)))
(defn ascii [source view] (ascii-text (graph-of source view)))
