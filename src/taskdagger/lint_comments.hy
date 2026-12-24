"No meaning in comments: a ; comment in a .tdg file may only be a bare section label (type 0's rule t0-no-comment-meaning)."

(import os
        re
        taskdagger.diag [Diagnostic]
        taskdagger.model [Model])

(setv LABEL-RX (re.compile r"^-{4,}\s*[A-Za-z0-9][A-Za-z0-9 ,'/-]*$")
      CODE "L550")

(defn comments-of [text]
  "(line, comment text after its semicolons, whole-line?) for every ; comment in TEXT, strings skipped."
  (when (not (isinstance text str))
    (raise (TypeError f"text must be str, got {(. (type text) __name__)}")))
  (setv out [] in-str False esc False i 0 n (len text) line 1 code-on-line False)
  (while (< i n)
    (setv c (get text i))
    (cond in-str (cond esc (setv esc False)
                       (= c "\\") (setv esc True)
                       (= c "\"") (setv in-str False))
          (= c "\"") (setv in-str True code-on-line True)
          (= c ";") (do (setv j (.find text "\n" i) j (if (= j -1) n j))
                        (.append out #(line (.strip (.lstrip (cut text i j) ";")) (not code-on-line)))
                        (setv i (- j 1)))
          (= c "\n") None
          (not (.isspace c)) (setv code-on-line True))
    (when (= c "\n") (+= line 1) (setv code-on-line False))
    (+= i 1))
  out)

(defn bare-label? [comment whole-line]
  "True for an empty comment or a whole-line section label: four or more dashes, then plain words only (letters, digits, spaces, commas, apostrophes, slashes, dashes)."
  (or (not comment) (and whole-line (bool (re.match LABEL-RX comment)))))

(defn check-text [name text]
  "L550 for each comment in TEXT (file NAME) that is more than a bare section label."
  (lfor [line c whole] (comments-of text) :if (not (bare-label? c whole))
        (Diagnostic CODE "error" "a ; comment carries meaning; put it in the tree as data" :subject f"{name}:{line}")))

(defn check [model]
  "check-text over every reached source file of MODEL that exists under its root."
  (when (not (isinstance model Model))
    (raise (TypeError f"check needs a Model, got {(. (type model) __name__)}")))
  (setv out [])
  (for [rel model.files]
    (setv p (os.path.join model.root rel))
    (when (and (.endswith rel ".tdg") (os.path.isfile p))
      (with [f (open p :encoding "utf-8")] (.extend out (check-text rel (.read f))))))
  out)
