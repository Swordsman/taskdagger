"Renders the views a suite root declares from the tree, writes them and checks them byte for byte (dc-redo-tree)."

(import os
        collections [Counter]
        taskdagger.diag [Diagnostic]
        taskdagger.fsutil [atomic-write]
        taskdagger.nodes [SList Sym Kw]
        taskdagger.model [field of-head]
        taskdagger.expand [load-expanded]
        taskdagger.lint [lint]
        taskdagger.plan [derive-plan]
        taskdagger.render [render-docs suite-digest header])

(setv LINE-KINDS #("features" "errata" "plan-summary" "gate-sweep")
      RULE-STATUSES #("restored" "told" "type0"))

;; ---------------------------------------------------------------- node helpers

(defn headed? [x [head None]]
  (and (isinstance x SList) x (isinstance (get x 0) Sym) (or (is head None) (= (str (get x 0)) head))))

(defn kws [node]
  "Keyword fields of NODE as {name: value}; items that are not keyword pairs are skipped."
  (setv out {} i 1)
  (while (< i (len node))
    (if (and (isinstance (get node i) Kw) (< (+ i 1) (len node)))
        (do (setv (get out (str (get node i))) (get node (+ i 1))) (+= i 2))
        (+= i 1)))
  out)

(defn body [node start]
  "List items of NODE from index START that are not keyword values."
  (setv out [] i start)
  (while (< i (len node))
    (setv x (get node i))
    (cond (isinstance x Kw) (+= i 2)
          (isinstance x SList) (do (.append out x) (+= i 1))
          True (+= i 1)))
  out)

(defn text [x] (if (is x None) "" (str x)))
(defn cell [x] (.replace (text x) "|" "\\|"))

(defn finish [digest lines]
  "Header, blank line, LINES; no trailing spaces, one final newline."
  (setv whole (.rstrip (.join "\n" (+ [(header digest) ""] lines))))
  (+ (.join "\n" (gfor l (.split whole "\n") (.rstrip l))) "\n"))

;; ---------------------------------------------------------------- features, errata

(defn features [model]
  (setv feats (of-head model "feature") order [])
  (for [f feats]
    (setv b (text (field f "bucket")))
    (when (not-in b order) (.append order b)))
  (setv out ["# Feature inventory" ""])
  (for [b order]
    (.extend out [f"## {b}" "" "| fid | feature | status | change | sources | note | by |" "|---|---|---|---|---|---|---|"])
    (for [f feats :if (= (text (field f "bucket")) b)]
      (setv note (if (= (text (field f "status")) "out") (field f "reason") (field f "note"))
            cells [(get f.node 1) (field f "text") (field f "status") (field f "change")
                   (.join ", " (map str (or (field f "sources") []))) note (field f "by")])
      (.append out (+ "| " (.join " | " (map cell cells)) " |")))
    (.append out ""))
  (.extend out ["## Decisions on conflicts and vague items" ""])
  (.extend out (lfor d (of-head model "inventory-decision") (+ (str (get d.node 1)) ". " (text (field d "text")))))
  out)

(defn errata [model]
  (setv out ["# Build errata" ""])
  (for [d (of-head model "decision") e (or (field d "errata") [])]
    (if (isinstance e SList)
        (.extend out (lfor s e f"  - {s}"))
        (.append out f"- {e}")))
  out)

;; ---------------------------------------------------------------- plan summary

(defn step-ids [step]
  "Every id under one ordering step."
  (cond (not (isinstance step SList)) #{(str step)}
        True (do (setv items (if (headed? step "gate") (cut step 2 None) (cut step 1 None)) r (set))
                 (for [x items] (|= r (step-ids x)))
                 r)))

(defn waves [seq]
  "Top-level waves of an ordering (sequence ...): each step's ids sorted; a gate's steps splice in."
  (setv out [])
  (for [s (cut seq 1 None)]
    (cond (headed? s "gate") (.extend out (waves (SList (+ [(get s 0)] (list (cut s 2 None))))))
          (isinstance s SList) (.append out (sorted (step-ids s)))
          True (.append out [(str s)])))
  out)

(defn tier-members [form]
  (setv o (field form "ordering"))
  (if o
      (lfor w (waves o) m w m)
      (lfor m (cut (field form "hierarchy") 1 None) (str m))))

(defn suite-form [model]
  (next (gfor f model.forms :if (= f.head "suite") f) None))

(defn outputs-lines [model]
  (setv s (suite-form model) rows (or (and s (field s "outputs")) []))
  (if (not rows)
      []
      (+ ["" "Generated outputs:" "" "| output | path | generator | drift check | interim tool | until |" "|---|---|---|---|---|---|"]
         (lfor r rows :setv f (kws r)
               (+ f"| {(get r 1)} | " (.join " | " (gfor k ["path" "generator" "check" "interim" "until"] (cell (.get f k)))) " |")))))

(defn plan-summary [model plan]
  (setv cs (dfor f (of-head model "contract") f.id f)
        proj (next (gfor f (.values cs) :if (= (text (field f "level")) "project") f))
        desc (text (.get (kws (field proj "interface")) "description"))
        out ["# Plan summary" "" f"Project: {proj.id}: {desc}" "" "Tiers in wave order:"])
  (for [[k wave] (enumerate (waves (field proj "ordering")) 1) tier wave]
    (.append out (+ f"- {k}. {tier}: " (.join " " (tier-members (get cs tier))))))
  (.extend out ["" f"Build units: {(len plan.tasks)}" "" "Conventions:"])
  (.extend out (lfor c (of-head model "convention") (+ "- " c.id ": " (text (field c "rule")))))
  (+ out (outputs-lines model)))

;; ---------------------------------------------------------------- gate sweep

(defn gate-sweep [model plan checks]
  (setv feats (of-head model "feature") contracts (of-head model "contract")
        rows [["files reached" (len model.files)] ["addressable ids" (len model.index)]
              ["contracts" (len contracts)]
              ["fixtures" (sum (gfor c contracts (len (or (field c "fixtures") []))))]
              ["features in" (sum (gfor f feats (int (= (text (field f "status")) "in"))))]
              ["features out" (sum (gfor f feats (int (= (text (field f "status")) "out"))))]
              ["build units" (len plan.tasks)] ["tiers" (len plan.tiers)]]
        counts (Counter (gfor d checks #(d.code (str d.severity)))))
  (+ ["# Gate sweep" "" "| item | count |" "|---|---|"]
     (lfor [a b] rows f"| {a} | {b} |")
     ["" "## Check results" ""]
     (or (lfor [[code sev] n] (sorted (.items counts)) f"- {code} {sev}: {n}") ["No diagnostics."])))

;; ---------------------------------------------------------------- template

(defn template-form [model tid]
  (setv t (next (gfor f (of-head model "template") :if (= f.id tid) f) None))
  (when (is t None) (raise (ValueError f"no template {tid}")))
  t)

(defn placed-rules [node]
  "Ids of every (rule ID) block anywhere in template NODE."
  (setv out (set))
  (for [x node :if (isinstance x SList)]
    (if (and (headed? x "rule") (= (len x) 2))
        (.add out (str (get x 1)))
        (|= out (placed-rules x))))
  out)

(defn render-template [model tid]
  "The template's blocks: md, (rule ID), section, (rules); empty blocks dropped, joined by one empty line."
  (setv t (template-form model tid)
        rules (of-head model "rule")
        by-id (dfor r rules r.id r)
        placed (placed-rules t.node))
  (defn bullets [section]
    (.join "\n" (gfor r rules
                      :if (and (= (text (field r "in")) tid) (= (text (field r "section")) (text section))
                               (in (text (field r "status")) RULE-STATUSES) (not-in r.id placed))
                      (+ "- " (text (field r "text"))))))
  (defn block [b section]
    (setv h (str (get b 0)))
    (cond (= h "md") (str (get b 1))
          (= h "rule") (text (field (get by-id (str (get b 1))) "text"))
          (= h "use-rule") (text (field (get by-id (str (get b 1))) "text"))
          (= h "rules") (bullets section)
          (= h "section") (join-blocks (+ [f"## {(get b 1)}"] (lfor x (body b 2) (block x (str (get b 1))))))
          True (raise (ValueError f"template {tid}: unknown block {h}"))))
  (+ (.rstrip (join-blocks (lfor b (body t.node 2) (block b None))) "\n") "\n"))

(defn template-text [model tid]
  "render-template of TID when MODEL holds template TID, else None (callers then use a shipped copy)."
  (if (any (gfor f (of-head model "template") (= f.id tid))) (render-template model tid) None))

(defn join-blocks [parts]
  (.join "\n\n" (gfor p parts :if p p)))

;; ---------------------------------------------------------------- render-view

(defn render-view [model kind [checks #()] [template None]]
  "A str for features, errata, plan-summary, gate-sweep and template; render-docs output for docs; ValueError otherwise."
  (cond (= kind "docs") (render-docs model "human")
        (= kind "template") (if (is template None)
                                (raise (ValueError "kind template needs the view's :template id"))
                                (render-template model (str template)))
        (in kind LINE-KINDS)
        (finish (suite-digest model)
                (cond (= kind "features") (features model)
                      (= kind "errata") (errata model)
                      (= kind "plan-summary") (plan-summary model (get (derive-plan model) 0))
                      True (gate-sweep model (get (derive-plan model) 0) (list checks))))
        True (raise (ValueError f"unknown view kind {kind}"))))

;; ---------------------------------------------------------------- write and check

(defn views-of [model]
  "[(path kind template)] of the root's :views, in declared order."
  (setv s (suite-form model) vs (or (and s (field s "views")) []))
  (lfor v vs :setv f (kws v) #((str (get v 1)) (text (.get f "render")) (.get f "template"))))

(defn rendered [root]
  "{root-relative path: text} of every declared view, plus the docs view directories."
  (setv [model load-diags] (load-expanded root)
        views (views-of model)
        [_ lint-diags] (lint model :load-diagnostics load-diags)
        checks (+ (list load-diags) (list lint-diags))
        out {})
  (for [[path kind tid] views]
    (setv r (render-view model kind checks tid))
    (if (isinstance r dict)
        (for [[rel t] (.items r)] (setv (get out (os.path.normpath (os.path.join path rel))) t))
        (setv (get out path) r)))
  #(out (lfor [path kind _] views :if (= kind "docs") path)))

(defn write-views [root]
  "Render and write every declared view under ROOT; the written root-relative paths, sorted."
  (setv [out _] (rendered root))
  (for [[rel t] (.items out)]
    (setv p (os.path.join root rel))
    (os.makedirs (os.path.dirname (os.path.abspath p)) :exist-ok True)
    (atomic-write p t))
  (sorted out))

(defn read-text-or-none [p]
  (when (os.path.isfile p)
    (with [f (open p :encoding "utf-8" :newline "")] (.read f))))

(defn extra-md [root dirs out]
  (lfor d dirs
        :setv top (os.path.join root d)
        [dp _ fs] (if (os.path.isdir top) (os.walk top) [])
        name (sorted fs)
        :if (.endswith name ".md")
        :setv rel (os.path.normpath (os.path.relpath (os.path.join dp name) root))
        :if (not-in rel out)
        rel))

(defn check-views [root]
  "D010 missing, D011 stale, D012 extra .md under a docs view directory; subject = root-relative path."
  (setv [out dirs] (rendered root) diags [])
  (for [rel (sorted out)]
    (setv have (read-text-or-none (os.path.join root rel)))
    (cond (is have None) (.append diags (Diagnostic "D010" "error" "view file missing" :subject rel))
          (!= have (get out rel)) (.append diags (Diagnostic "D011" "error" "view stale; run write-views" :subject rel))))
  (for [rel (extra-md root dirs out)]
    (.append diags (Diagnostic "D012" "error" "file not produced by the docs view" :subject rel)))
  diags)
