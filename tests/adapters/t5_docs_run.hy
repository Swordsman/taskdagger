"v-t5-docs-run: c-doclint over every document of chunk c-t5-docs-run, plus c-derive check-views on the package
root for the members' artifacts (shared machinery in the v-t5-docs-design adapter)."

(import tests.adapters.t5-docs-design [verify-chunk])

(setv CHUNK "c-t5-docs-run")

(defn verify [root]
  (verify-chunk root CHUNK))
