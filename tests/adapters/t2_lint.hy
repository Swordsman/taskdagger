(import ast
        sys
        pathlib [Path]
        taskdagger.loader [load-texts]
        taskdagger.expand [load-expanded]
        taskdagger.lint [lint]
        taskdagger.diag [sort-diags])

(setv HEADER "(suite s :title \"t\" :version \"1\" :status draft) (open-question oq :text \"q\") ")

;; Each defect test in tools/test_check_tdg.py, by its suite text's distinctive head, and the codes
;; (loader or lint) that are the built toolchain's report of the same defect.
;; A case with codes () is a clean case: none of the CLEAN-PREFIX codes may be reported.
(setv CASE-CODES [["bogus" #("V")]
                  ["phase p1" #("M001" "L101")]
                  ["contract f-a" #("L405")]
                  ["suite s0" #("L510")]
                  [":by type0 :source \"s\")" #("L520" "L524")]
                  ["rule-not n1" #()]
                  [":section \"B\"" #("L533")]
                  ["trace tr" #("L530")]]
      CLEAN-PREFIX "L53")

(defn defects [diags]
  (sort-diags (lfor d diags :if (in d.severity #("error" "warning")) d)))

(defn lint-root [root]
  "Error and warning diagnostics of lint (all rule sets) over the suite at ROOT."
  (setv [model load] (load-expanded root))
  (defects (get (lint model :load-diagnostics load :root root) 1)))

(defn class-strings [tree]
  "NAME -> str for every class-level string constant (such as RulesTests.BASE)."
  (dfor n (ast.walk tree) :if (isinstance n ast.ClassDef)
        a n.body :if (and (isinstance a ast.Assign) (= (len a.targets) 1) (isinstance (get a.targets 0) ast.Name))
        (. (get a.targets 0) id) (ast.literal-eval a.value)))

(defn text-of [node consts]
  "The str NODE builds from literals, self.NAME constants, + and str.replace; None when it cannot tell."
  (cond (isinstance node ast.Constant) (when (isinstance node.value str) node.value)
        (isinstance node ast.Attribute) (.get consts node.attr)
        (and (isinstance node ast.BinOp) (isinstance node.op ast.Add))
        (do (setv a (text-of node.left consts) b (text-of node.right consts))
            (when (and (is-not a None) (is-not b None)) (+ a b)))
        (and (isinstance node ast.Call) (isinstance node.func ast.Attribute) (= node.func.attr "replace") (= (len node.args) 2))
        (do (setv base (text-of node.func.value consts)
                  args (lfor x node.args (text-of x consts)))
            (when (and (is-not base None) (all (gfor x args (is-not x None)))) (.replace base #* args)))
        True None))

(defn case-texts [path]
  "The suite texts passed to suite_of(...) in a check_tdg test file."
  (setv tree (ast.parse (.read-text (Path path))) consts (class-strings tree))
  (lfor n (ast.walk tree)
        :if (and (isinstance n ast.Call) (isinstance n.func ast.Name) (= n.func.id "suite_of") n.args)
        t [(text-of (get n.args 0) consts)] :if (is-not t None)
        t))

(defn case-suite [text]
  "TEXT as a suite: used alone when it declares its own suite header, else after HEADER."
  (if (.startswith (.lstrip text) "(suite ") text (+ HEADER text)))

(defn case-flagged? [text]
  "True when loading and linting TEXT reports every code mapped to its check_tdg case."
  (setv [model load] (load-texts {"s.tdg" (case-suite text)})
        found (lfor d (+ load (get (lint model) 1)) :if (in d.severity #("error" "warning")) d.code)
        want (next (gfor [k codes] CASE-CODES :if (in k text) codes) None))
  (cond (is want None) False
        (= want #()) (not (any (gfor f found (.startswith f CLEAN-PREFIX))))
        True (all (gfor c want (any (gfor f found (.startswith f c)))))))

(defn checker-clean? [root]
  "True when tools/check_tdg.py reports nothing structural on ROOT's taskdagger folder."
  (when (not-in "tools" sys.path) (.insert sys.path 0 "tools"))
  (import check-tdg)
  (setv [_ results] (check-tdg.run "."))
  (not (any (.values results))))

(defn agreement [root cases]
  (and (checker-clean? root) (= (lint-root root) []) (all (map case-flagged? (case-texts cases)))))

(defn integration [root [only None] [check None] [cases None]]
  "Lint defects at ROOT (filtered to ONLY), or the bootstrap-agreement verdict."
  (if (= check "bootstrap-agreement")
      (agreement root cases)
      (lfor d (lint-root root) :if (or (is only None) (in d.code only)) d)))
