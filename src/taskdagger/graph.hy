"Generic pure graph algorithms over (nodes, edges); edge (a b) means a comes before b. Ties break by lexicographic node order."

(import heapq
        collections [Counter])

(setv MAX-ROUNDS 100)

(defclass GraphError [ValueError]
  "A graph input or shape error; .code is G001 (unknown node), G002 (cycle) or G003 (bad weight)."
  (defn __init__ [self code message]
    (.__init__ (super) f"{code}: {message}")
    (setv self.code code)))

;; ---------------------------------------------------------------- input

(defn normalise [nodes edges]
  "Sorted unique node strs and edge pairs; G001 for an edge end not in NODES."
  (setv ns (sorted (sfor n nodes (str n)))
        known (set ns)
        es [])
  (for [e edges]
    (setv [a b] [(str (get e 0)) (str (get e 1))])
    (for [x [a b] :if (not-in x known)]
      (raise (GraphError "G001" f"edge ({a} {b}) names unknown node {x}")))
    (.append es #(a b)))
  #(ns es))

(defn successors [ns es]
  "Node -> sorted unique successors."
  (setv out (dfor n ns n (set)))
  (for [[a b] es] (.add (get out a) b))
  (dfor [n s] (.items out) n (sorted s)))

(defn predecessors [ns es]
  (setv out (dfor n ns n (set)))
  (for [[a b] es] (.add (get out b) a))
  (dfor [n s] (.items out) n (sorted s)))

(defn kahn [ns es]
  "Placeable nodes in Kahn order, smallest ready node first."
  (setv succ (successors ns es)
        indeg (dfor n ns n (len (get (predecessors ns es) n)))
        ready (lfor n ns :if (= (get indeg n) 0) n)
        order [])
  (heapq.heapify ready)
  (while ready
    (setv n (heapq.heappop ready))
    (.append order n)
    (for [m (get succ n)]
      (-= (get indeg m) 1)
      (when (= (get indeg m) 0) (heapq.heappush ready m))))
  order)

;; ---------------------------------------------------------------- public

(defn find-cycle [nodes edges]
  "First cycle found by DFS (sorted starts and successors) as a closed path, else None."
  (setv [ns es] (normalise nodes edges)
        succ (successors ns es)
        state (dfor n ns n 0))
  (defn visit [n stack]
    (setv (get state n) 1)
    (.append stack n)
    (for [m (get succ n)]
      (when (= (get state m) 1)
        (return (+ (cut stack (.index stack m) None) [m])))
      (when (= (get state m) 0)
        (setv found (visit m stack))
        (when found (return found))))
    (.pop stack)
    (setv (get state n) 2)
    None)
  (for [n ns :if (= (get state n) 0)]
    (setv found (visit n []))
    (when found (return found)))
  None)

(defn topo-order [nodes edges]
  "{'order': placed nodes, 'cycle': find-cycle path or None}; never raises on a cycle."
  (setv [ns es] (normalise nodes edges)
        order (kahn ns es))
  {"order" order "cycle" (if (< (len order) (len ns)) (find-cycle ns es) None)})

(defn levels [nodes edges]
  "{'levels': node -> level, 'unplaced': sorted nodes on or after a cycle}."
  (setv [ns es] (normalise nodes edges)
        pred (predecessors ns es)
        out {})
  (for [n (kahn ns es)]
    (setv (get out n) (if (get pred n) (+ 1 (max (gfor p (get pred n) (get out p)))) 0)))
  {"levels" out "unplaced" (lfor n ns :if (not-in n out) n)})

(defn check-weights [ns weights]
  "Node -> int weight (default 1); G003 for a negative or non-int weight."
  (setv w (dfor n ns n 1))
  (for [[k v] (.items (or weights {}))]
    (when (or (isinstance v bool) (not (isinstance v int)) (< v 0))
      (raise (GraphError "G003" f"weight of {k} must be a non-negative int, got {v !r}")))
    (setv (get w (str k)) v))
  w)

(defn critical-path [nodes edges [weights None]]
  "{'path': maximum-weight path, 'length': its weight}; G002 on a cycle."
  (setv [ns es] (normalise nodes edges)
        w (check-weights ns weights)
        order (kahn ns es)
        pred (predecessors ns es)
        best {} back {})
  (when (< (len order) (len ns))
    (raise (GraphError "G002" f"cycle: {(find-cycle ns es)}")))
  (for [n order]
    (setv choice None)
    (for [p (get pred n)]
      (when (or (is choice None) (> (get best p) (get best choice))) (setv choice p)))
    (setv (get back n) choice
          (get best n) (+ (get w n) (if choice (get best choice) 0))))
  (when (not ns) (return {"path" [] "length" 0}))
  (setv end (get ns 0))
  (for [n ns :if (> (get best n) (get best end))] (setv end n))
  (setv path [] cur end)
  (while (is-not cur None)
    (.insert path 0 cur)
    (setv cur (get back cur)))
  {"path" path "length" (get best end)})

(defn reachable [nodes edges start]
  "Sorted nodes reachable from START by one or more edges; G001 for an unknown START."
  (setv [ns es] (normalise nodes edges)
        succ (successors ns es)
        start (str start))
  (when (not-in start succ)
    (raise (GraphError "G001" f"unknown start node {start}")))
  (setv seen (set) todo (list (get succ start)))
  (while todo
    (setv n (.pop todo))
    (when (not-in n seen)
      (.add seen n)
      (.extend todo (get succ n))))
  (sorted seen))

(defn next-label [own neighbour-labels]
  "Most frequent label among the node's own and its neighbours'; the smallest label when tied."
  (setv counts (Counter (+ [own] neighbour-labels))
        top (max (.values counts)))
  (get (sorted (gfor [l c] (.items counts) :if (= c top) l)) 0))

(defn communities [nodes edges]
  "Groups from synchronous label propagation over the undirected graph, sorted internally and by first member."
  (setv [ns es] (normalise nodes edges)
        nbrs (dfor n ns n (set)))
  (for [[a b] es :if (!= a b)]
    (.add (get nbrs a) b)
    (.add (get nbrs b) a))
  (setv label (dfor n ns n n))
  (for [_ (range MAX-ROUNDS)]
    (setv new (dfor n ns n (next-label (get label n) (lfor m (sorted (get nbrs n)) (get label m)))))
    (when (= new label) (break))
    (setv label new))
  (setv groups {})
  (for [n ns] (.append (.setdefault groups (get label n) []) n))
  (sorted (lfor g (.values groups) (sorted g)) :key (fn [g] (get g 0))))
