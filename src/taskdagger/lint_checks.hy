"The tree's runnable forms run in lint: every (check ...) predicate and every (cite ...) the injected effects can reach (09:41 ruling, dc-fix6-A)."

(import os
        taskdagger.diag [Diagnostic]
        taskdagger.nodes [SList Sym Kw]
        taskdagger.model [Model field of-head]
        taskdagger.base [base-env run-check eval-cite node->model BaseError])

(setv CITE-EFFECTS #("read-file" "match-quote" "fetch"))

(defn err [code message subject [severity "error"]]
  (Diagnostic code severity message :subject subject))

(defn headed? [node head]
  (and (isinstance node SList) node (isinstance (get node 0) Sym) (= (str (get node 0)) head)))

(defn interface-checks [form]
  "The (check ...) nodes of contract FORM's (interface ... :checks (...)), in order; [] when it has none. A check form
  may only appear nested (c-loader M005), and :checks is an interface field."
  (setv iface (field form "interface") out [])
  (when (headed? iface "interface")
    (for [i (range 1 (- (len iface) 1))]
      (when (and (isinstance (get iface i) Kw) (= (str (get iface i)) "checks") (isinstance (get iface (+ i 1)) SList))
        (.extend out (lfor c (get iface (+ i 1)) :if (headed? c "check") c)))))
  out)

(defn contract-checks [model]
  "Every (check ...) node of every contract's interface, in load order."
  (lfor f (of-head model "contract") c (interface-checks f) c))

(defn check-diags [model env]
  "L540 for a check whose predicate raises (c-base X020), L541 for one that does not hold."
  (setv out [])
  (for [c (contract-checks model)]
    (setv r (run-check c model env))
    (cond (isinstance r Diagnostic)
          (.append out (err "L540" f"predicate raised: {r.message}" r.subject))
          (not (get r "held"))
          (.append out (err "L541" f"check {(get r "name")} does not hold for {(get r "of")}" f"check {(get r "name")}"))))
  out)

(defn rooted [model read]
  "READ with a relative path resolved against MODEL's root, as a cite's :file is written."
  (fn [path] (read (if (os.path.isabs path) path (os.path.join model.root path)))))

(defn cite-env [model effects]
  "The base env for citations: read-file rooted at MODEL's root, match-quote and fetch as injected."
  (setv effs (dfor [k v] (.items effects) :if (in k CITE-EFFECTS) k v))
  (when (in "read-file" effs) (setv (get effs "read-file") (rooted model (get effs "read-file"))))
  (base-env None effs))

(defn reachable? [cite effects]
  "True when EFFECTS can evaluate CITE: match-quote, and read-file for a :file cite or fetch for a :url cite."
  (setv items (list cite) by-file (any (gfor x items (= (str x) "file"))))
  (and (in "match-quote" effects) (in (if by-file "read-file" "fetch") effects)))

(defn cite-diags [model effects]
  "L542 for a cite whose quote is not at its source, L543 (warning) for one whose source cannot be read; cites the
  effects cannot reach are left to cite-verify."
  (setv env (cite-env model effects) out [])
  (for [claim (of-head model "claim") c (or (field claim "cites") []) :if (and (headed? c "cite") (reachable? c effects))]
    (setv v (try (eval-cite env (cut (node->model c) 1 None))
                 (except [e BaseError] None)))
    (cond (is v None) (.append out (err "L542" "cite is malformed" claim.id))
          (= v.verdict "mismatch") (.append out (err "L542" f"quote not found at its source {v.detail}" claim.id))
          (= v.verdict "unreachable") (.append out (err "L543" f"cite source unreachable: {v.detail}" claim.id "warning"))))
  out)

(defn check [model [effects None]]
  "Diagnostics of every runnable form of MODEL: checks always (they need no effect), cites only through EFFECTS."
  (when (not (isinstance model Model))
    (raise (TypeError f"check needs a Model, got {(. (type model) __name__)}")))
  (setv effects (or effects {}))
  (+ (check-diags model (base-env)) (if effects (cite-diags model effects) [])))
