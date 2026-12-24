"v-t5-docs-design: c-doclint over every document of chunk c-t5-docs-design, plus c-derive check-views on the
package root for the members' artifacts. Members and artifacts come from the derived plan (c-plan)."

(import os
        taskdagger.derive [check-views]
        taskdagger.doclint [doc-lint]
        taskdagger.fixtures [kwargs-of]
        taskdagger.expand [load-expanded]
        taskdagger.model [field split-node]
        taskdagger.plan [derive-plan])

(setv CHUNK "c-t5-docs-design"
      DESIGN "design"
      SKILL-PREFIX "skill/"
      CLEAN-LABEL "real file clean"
      VIEW-CODES #("D010" "D011"))

(defn fixture-parts [fx]
  "(label input expected-output) of one fixture node."
  (setv [args fields] (split-node fx))
  #((str (get args 0)) (.get fields "input") (.get fields "expected-output")))

(defn clean-settings [model cid]
  "kwargs (path headings budget) of CID's \"real file clean\" fixture; a contract without one (d-readme)
   uses its first fixture whose expected output is ()."
  (setv parts (lfor fx (field (get model.index cid) "fixtures") (fixture-parts fx))
        hit (or (next (gfor p parts :if (= (get p 0) CLEAN-LABEL) p) None)
                (next (gfor p parts :if (and (isinstance (get p 2) list) (not (get p 2))) p))))
  (kwargs-of (get hit 1)))

(defn rebase [path root]
  "PATH under skill/ moved under ROOT; any other path stays relative to the package root."
  (if (.startswith path SKILL-PREFIX) (os.path.join root (cut path (len SKILL-PREFIX) None)) path))

(defn members-of [plan chunk]
  "{member-id: artifacts} of CHUNK's docs tasks in PLAN."
  (dfor t (. (get plan.chunks chunk) members)
        :setv task (get plan.tasks t)
        :if (= task.kind "docs")
        t task.artifacts))

(defn member-diags [model cid root]
  (setv kw (clean-settings model cid))
  (lfor d (doc-lint (rebase (str (get kw "path")) root) (list (get kw "headings")) (.get kw "budget") :skill-root root)
        [cid d.code d.subject]))

(defn view-diags [members design]
  "(member-id code artifact) for each D010/D011 of check-views on DESIGN whose path is a member's artifact."
  (setv owner (dfor [cid arts] (.items members) a arts (os.path.normpath a) cid))
  ;; check-views subjects are relative to DESIGN; artifacts to the package root, DESIGN's parent.
  (lfor d (check-views design)
        :setv rel (os.path.relpath (os.path.join design d.subject) (os.path.dirname (os.path.abspath design)))
        :if (and (in d.code VIEW-CODES) (in rel owner))
        [(get owner rel) d.code rel]))

(defn verify-chunk [root chunk [design DESIGN]]
  "Sorted (member-id code subject) over CHUNK's documents under ROOT and their views; () when clean."
  (setv model (get (load-expanded design) 0)
        members (members-of (get (derive-plan model) 0) chunk)
        lint-rows (lfor cid (sorted members) row (member-diags model cid root) row))
  (sorted (+ lint-rows (view-diags members design))))

(defn verify [root]
  (verify-chunk root CHUNK))
