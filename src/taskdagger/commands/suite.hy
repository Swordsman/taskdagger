"Handlers over whole suites: documents, views, packs, schemas, conversion, citations, scaffolding, wash and AAR tooling. No JSON (dc-json-ban): legacy JSON is read and written only by the bridge."

(import taskdagger.commands.common :as common
        taskdagger.commands.common [ok fail result]
        os
        tempfile
        taskdagger.nodes [SList Kw Str]
        taskdagger.reader [read-text :as read-canonical]
        taskdagger.expand [load-expanded content-digest without-field value-of]
        taskdagger.aar :as aar
        taskdagger.aliases [schema-check]
        taskdagger.bridge :as bridge
        taskdagger.cite [verify-claims default-cache-path]
        taskdagger.derive [write-views check-views]
        taskdagger.lint-expansion [expected-outputs check-expansion mixed-sources strays unsafe-targets]
        taskdagger.pack [pack-tree unpack-tree pack-check PackError]
        taskdagger.tree [records-dir read-root]
        taskdagger.doclint [doc-lint]
        taskdagger.fsutil [atomic-write resolve-in-root]
        taskdagger.loader [load-texts listed-contains]
        taskdagger.manifest [load-manifest validate-manifest]
        taskdagger.migrate [migrate-tdag]
        taskdagger.package [build-bundle]
        taskdagger.writer [write-canonical]
        taskdagger.render [write-docs check-docs]
        taskdagger.scaffold [scaffold-suite]
        taskdagger.schema-export [export-schema]
        taskdagger.seams [suggest-chunks]
        taskdagger.store :as store
        taskdagger.vocab [load-vocab]
        taskdagger.wash :as wash)


;; ---------------------------------------------------------------- paths

(defn in-root [ctx rel]
  "#(absolute-path None) inside the suite root, or #(None Result) with CS002."
  (try #((resolve-in-root ctx.root rel) None)
       (except [ValueError] #(None (fail "CS002" f"output path escapes the suite root: {rel}" rel)))))

(defn input-file [ctx rel]
  "#(path None) for an existing input path argument (resolved against the working directory), or #(None Result) with CS001."
  (setv p (common.arg-path rel))
  (if (os.path.isfile p) #(p None) #(None (fail "CS001" f"input file missing: {rel}" rel))))

(defn escapes-cwd [out]
  (fail "CS002" f"output path escapes the working directory: {out}" out))

(defn write-out [ctx out text]
  "Write TEXT to the path argument OUT (c-commands-common write-arg) and return #(OUT None), or #(None Result) for CS002; no OUT returns the text."
  (when (not out) (return #(text None)))
  (try (common.write-arg ctx out text)
       (except [ValueError] (return #(None (escapes-cwd out)))))
  #(out None))

(defn out-dir [ctx out default]
  "#(absolute-dir None) for an output directory: the path argument OUT inside the working directory, else DEFAULT under the suite root (a tree-internal default); #(None Result) with CS002 when either escapes."
  (if out
      (do (setv p (common.arg-path out) base (os.path.abspath (os.getcwd)))
          (if (= (os.path.commonpath [base p]) base) #(p None) #(None (escapes-cwd out))))
      (in-root ctx default)))

(defn write-anywhere [ctx out text]
  "Write TEXT to the path argument OUT (absolute, or relative to the working directory, and allowed outside it) by atomic-write; OUT."
  (setv path (common.arg-path out))
  (os.makedirs (os.path.dirname path) :exist-ok True)
  (atomic-write path text)
  out)

(defn convert-out [ctx args text]
  "A conversion's data: the raw TEXT without --out, else the path written."
  (if args.out (write-anywhere ctx args.out text) text))

(defn legacy-dag [path [name None]]
  "The legacy dag.json at PATH as a dict, read by the bridge (the one JSON reader, dc-json-ban); unusable input is CS007 naming NAME."
  (common.read-legacy bridge.read-json path name))

(defn read-text [path]
  (with [f (open path :encoding "utf-8")] (.read f)))

(defn forms-text [forms]
  (+ (.join "\n" (gfor f forms (write-canonical f))) "\n"))

;; ---------------------------------------------------------------- documents and bundles

(defn docs-view-dir [root]
  "The root's declared docs view path (the first view rendered as docs), else \"docs\"."
  (setv [info _] (try (read-root root) (except [FileNotFoundError] #(None []))))
  (or (next (gfor [p r] (if info info.views []) :if (= r "docs") p) None) "docs"))

(defn s-render-docs [args ctx]
  (setv out (or args.out (docs-view-dir ctx.root)) [path err] (out-dir ctx args.out (docs-view-dir ctx.root)))
  (cond err err
        args.check (do (setv diags (check-docs ctx.root path))
                       (if diags
                           (result 1 None (+ [(common.diag "CS003" "generated docs out of date" out)] diags))
                           (ok [])))
        True (ok (write-docs ctx.root path))))

(defn skill-docs [skill]
  (sorted (gfor [d _ fs] (os.walk skill) f fs :if (.endswith f ".md") (os.path.join d f))))

(defn s-package [args ctx]
  (setv skill (os.path.join ctx.root "skill") out (if args.out (common.arg-path args.out) None)
        [diags bundle] (build-bundle skill out :check args.check))
  (when args.check
    (setv diags (+ (list diags) (lfor p (skill-docs skill) d (doc-lint p [] None :skill-root skill) d))))
  (ok (if bundle bundle.path None) diags))

;; ---------------------------------------------------------------- the expansion (every :outputs row of the root)

(defn package-path [ctx rel]
  "Absolute path of root-relative REL, allowed to climb at most to the suite root's parent, as views may (c-tree M009); PathError (a ValueError) beyond that."
  (setv root (os.path.abspath ctx.root))
  (resolve-in-root (os.path.dirname root) (os.path.join (os.path.basename root) rel)))

(defn write-expansion [ctx outputs dirs]
  "#(written removed): every output written by atomic-write, then every file under DIRS that the expansion does not produce removed (the L603 set)."
  (setv paths (dfor rel (sorted outputs) rel (package-path ctx rel))
        gone (lfor d (strays ctx.root dirs outputs) d.subject))
  (for [[rel full] (.items paths)]
    (os.makedirs (os.path.dirname full) :exist-ok True)
    (atomic-write full (get outputs rel)))
  (for [rel gone] (os.remove (package-path ctx rel)))
  #((sorted paths) gone))

(defn s-expand [args ctx]
  "Write every :outputs row of the root, the core expansion included (c-lint-expansion expected-outputs with the injected generators); --check writes nothing and gives check-expansion's L601-L604 unchanged. A reached source file under the expansion dir (L604), a bad expansion or records dir (M012) or an output that is a source file (L605) refuses the write."
  (setv gens (tuple (getattr args "generators" #())))
  (when args.check
    (setv diags (check-expansion ctx.root gens))
    (return (if diags (result 1 None diags) (ok []))))
  (setv [model exp outputs dirs] (expected-outputs ctx.root gens)
        refused (+ (unsafe-targets ctx.root model outputs) (mixed-sources model exp)))
  (when refused (return (result 1 None refused)))
  (try (setv [written removed] (write-expansion ctx outputs dirs))
       (except [e ValueError] (return (fail "CS002" f"output path escapes the package root: {e}" ctx.root))))
  (ok {"written" written "removed" removed}))

;; ---------------------------------------------------------------- views and packs

(defn s-render-views [args ctx]
  "c-derive write-views; --check writes nothing and gives CS005 then the check-views diagnostics unchanged."
  (if args.check
      (do (setv diags (check-views ctx.root))
          (if diags
              (result 1 None (+ [(common.diag "CS005" "derived views out of date" ctx.root)] diags))
              (ok [])))
      (ok (write-views ctx.root))))

(defn pack-refused [e]
  (fail "CS006" f"pack or unpack refused: {e}" (or e.subject e.code)))

(defn s-pack [args ctx]
  "c-pack pack-tree: raw pack text without --out, else the path written (any path); --check writes nothing and gives pack-check's P010 warnings."
  (try (cond args.check (ok [] (pack-check ctx.root))
             True (ok (convert-out ctx args (pack-tree ctx.root))))
       (except [e PackError] (pack-refused e))))

(defn s-unpack [args ctx]
  "c-pack unpack-tree of PACK into --out DIR (any path, empty or absent); CS001 when PACK is missing."
  (setv [path err] (input-file ctx args.pack))
  (when err (return err))
  (try (ok (unpack-tree (read-text path) (common.arg-path args.out)))
       (except [e PackError] (pack-refused e))))

;; ---------------------------------------------------------------- schemas and conversion

(defn s-schema-export [args ctx]
  (setv [data err] (write-out ctx args.out (+ (write-canonical (export-schema (load-vocab))) "\n")))
  (or err (ok data)))

(defn mapped-list [mapped]
  "MAPPED ('ENTITY/FIELD' -> count) as a flat (KEY COUNT ...) list sorted by key: such keys are no keywords."
  (lfor k (sorted mapped) x [k (get mapped k)] x))

(defn s-schema-check [args ctx]
  (if (not ctx.dag)
      (fail "CS001" "schema-check needs a legacy DAG (--dag or TASKDAGGER_FILE)" "dag")
      (do (setv rep (schema-check (legacy-dag ctx.dag)))
          (ok {"tasks" rep.tasks "with-contract-ids" (list rep.with-contract-ids)
               "contract-ready" (list rep.contract-ready) "mapped" (mapped-list rep.mapped) "conflicts" rep.conflicts}
              rep.diagnostics))))

(defn member-name [out]
  "The member file to-sexpr writes beside the root file OUT: STEM-forms.tdg."
  (+ (get (os.path.splitext (os.path.basename out)) 0) "-forms.tdg"))

(defn with-contains [suite member]
  "The suite form SUITE with :contains (MEMBER) appended."
  (SList (+ (list suite) [(Kw "contains") (SList [(Str member)])])))

(defn moved-maturity [forms]
  "#(clean-forms moved): gate maturity removed from converted contract source; moved maps its contract id to frozen or broken."
  (setv clean [] moved {})
  (for [form forms]
    (if (and (isinstance form SList) (> (len form) 2) (= (str (get form 0)) "contract"))
        (do (setv maturity (value-of form "maturity") value (if (is maturity None) None (str maturity)))
            (when (in value #("frozen" "broken"))
              (setv (get moved (str (get form 1))) value)
              (setv form (without-field form "maturity")))
            (.append clean form))
        (.append clean form)))
  #(clean moved))

(defn record-converted-maturity [ctx out moved]
  "Freeze records for maturity the legacy conversion moved out of source; diagnostics of loading the converted suite."
  (when (not moved) (return []))
  (setv path (common.arg-path out) root (os.path.dirname path) [model diags] (tree-model path))
  (when (common.errors-only diags) (return diags))
  (for [[cid maturity] (.items moved)]
    (setv form (get model.index cid) now (common.now-of ctx.env))
    (store.record-freeze root cid (common.current-hash model form) :by "to-sexpr" :now now :content (content-digest form.node))
    (when (= maturity "broken")
      (store.record-break root cid "migrated from legacy source" :by "to-sexpr" :now now)))
  diags)

(defn s-to-sexpr [args ctx]
  "c-bridge load-json-forms; without --out the forms go raw to stdout; with --out a loadable suite: OUT holds the suite form alone with :contains (STEM-forms.tdg) and that member, beside it, every other form (dc-fix6-D, r6d-3); legacy frozen/broken maturity moves into the freeze record (dc-fix6-A); data the two paths."
  (setv [path err] (input-file ctx args.json-file))
  (when err (return err))
  (setv [forms diags] (common.read-legacy bridge.load-json-forms path args.json-file))
  (when (common.errors-only diags) (return (result 1 None diags)))
  (when (not args.out) (return (ok (forms-text forms) diags)))
  (setv [clean moved] (moved-maturity forms)
        member (os.path.join (os.path.dirname args.out) (member-name args.out)))
  (write-anywhere ctx member (forms-text (cut clean 1 None)))
  (write-anywhere ctx args.out (forms-text [(with-contains (get clean 0) (member-name args.out))]))
  (setv mdiags (record-converted-maturity ctx args.out moved))
  (if (common.errors-only mdiags)
      (result 1 None (+ diags mdiags))
      (ok [args.out member] (+ diags mdiags))))

(defn pack-text? [text]
  (.startswith (.lstrip text) "(taskdagger-pack"))

(defn contains-of [text name]
  "The root :contains list of the suite text TEXT, or None when it has none or does not read."
  (try (listed-contains (read-canonical text name))
       (except [Exception] None)))

(defn copy-members [src-dir members tmp]
  (for [m members :if (os.path.isfile (os.path.join src-dir m))]
    (os.makedirs (os.path.dirname (os.path.join tmp m)) :exist-ok True)
    (atomic-write (os.path.join tmp m) (read-text (os.path.join src-dir m)))))

(defn tree-model [path]
  "#(model diags) of the s-expression input PATH: a pack (unpacked into a temporary root) or a multi-file suite (a root
  file with :contains whose members sit beside it, suite.tdg in its own directory read in place), each loaded expanded
  like every other command (c-expand load-expanded), else one self-contained file (c-loader load-texts) (dc-fix6-D, r6d-11)."
  (setv text (read-text path) name (os.path.basename path) members (contains-of text name))
  (cond (and (= name "suite.tdg") (is-not members None)) (load-expanded (os.path.dirname (os.path.abspath path)))
        (or (pack-text? text) (is-not members None))
        (with [tmp (tempfile.TemporaryDirectory)]
          (if (pack-text? text)
              (unpack-tree text (os.path.join tmp "s"))
              (do (os.makedirs (os.path.join tmp "s"))
                  (atomic-write (os.path.join tmp "s" "suite.tdg") text)
                  (copy-members (os.path.dirname (os.path.abspath path)) members (os.path.join tmp "s"))))
          (load-expanded (os.path.join tmp "s")))
        True (load-texts {path text})))

(defn s-from-sexpr [args ctx]
  "c-bridge tree-to-json of the input tree (tree-model); writes nothing when any error diagnostic arises."
  (setv [path err] (input-file ctx args.tdg))
  (when err (return err))
  (setv [model diags] (try (tree-model path) (except [e PackError] (return (pack-refused e)))))
  (if (common.errors-only diags)
      (result 1 None diags)
      (ok (convert-out ctx args (+ (bridge.canonical-json (bridge.tree-to-json model)) "\n")) diags)))

(defn s-migrate [args ctx]
  (setv [path err] (input-file ctx args.tdag))
  (when err (return err))
  (setv [forms report diags] (migrate-tdag (legacy-dag path args.tdag)))
  (cond (common.errors-only diags) (result 1 None diags)
        args.out (ok {"out" (write-anywhere ctx args.out (forms-text forms)) "report" report} diags)
        True (ok (forms-text forms) diags)))

;; ---------------------------------------------------------------- citations, scaffolds, seams, manifest

(defn offline-fetch [url [timeout 20]]
  (raise (OSError f"offline: {url}")))

(defn s-cite-verify [args ctx]
  (setv [model _] (common.load-model ctx)
        cache (os.path.join ctx.root (records-dir ctx.root) "cite-cache.tdg")
        kw (if args.offline {"fetch" offline-fetch} {})
        [results diags] (verify-claims model :cache cache :now (common.now-of ctx.env) #** kw))
  (ok (lfor r results {"claim" r.claim "source" r.source "verdict" r.verdict "detail" r.detail}) diags))

(defn s-scaffold [args ctx]
  (setv [brief err] (input-file ctx args.brief))
  (when err (return err))
  (setv target (common.arg-path args.dir))
  (cond (and (os.path.exists target) (or (not (os.path.isdir target)) (os.listdir target)))
        (fail "CS004" f"scaffold target not empty: {args.dir}" args.dir)
        True (do (setv files (scaffold-suite (with [f (open brief :encoding "utf-8")] (.read f)) target))
                 (ok (+ files (lfor v (write-views (os.path.join target "design")) f"design/{v}"))))))

(defn s-suggest-chunks [args ctx]
  (setv w (common.load-world ctx))
  (if (get w "diags")
      (result 1 None (get w "diags"))
      (ok (lfor p (suggest-chunks (get w "plan")) {"chunk" p.chunk "metric" p.metric "groups" (lfor g p.groups (list g))}))))

(defn s-manifest-check [args ctx]
  (setv [m diags] (load-manifest ctx.root))
  (ok None (+ (list diags) (if diags [] (validate-manifest m)))))

;; ---------------------------------------------------------------- wash

(defn record-row [r]
  {"id" r.id "phase" r.phase "about" r.about "slot" r.slot.kind "closed" r.closed "escalate" r.escalate
   "passes" (len r.passes) "tokens" r.tokens "items" (len r.items)})

(defn wash-manifest [ctx]
  (get (load-manifest ctx.root) 0))

(defn existing-records [ctx m]
  "Ids of the wash records saved under the record dir."
  (setv d (os.path.join ctx.root (wash.record-dir ctx.root m ctx.env)))
  (if (os.path.isdir d) (lfor n (sorted (os.listdir d)) :if (.endswith n ".tdg") (cut n 0 -4)) []))

(defn s-wash-start [args ctx]
  "resolve-slot, start, save-record."
  (setv m (wash-manifest ctx)
        r (wash.start args.phase args.about (.get ctx.env "TASKDAGGER_WASH_ID" "cli") (wash.resolve-slot m ctx.root)
                      :existing (existing-records ctx m) :env ctx.env))
  (wash.save-record ctx.root r m ctx.env)
  (ok (record-row r)))

(defclass PromptCaught [Exception]
  "Stops a pass at its model call so wash-prompt can print what the slot would send."
  (defn __init__ [self text] (.__init__ (super) "prompt caught") (setv self.text text)))

(defn catch-prompt [text]
  (raise (PromptCaught text)))

(defn pass-options [ctx]
  {"root" ctx.root})

(defn s-wash-prompt [args ctx]
  "The text the slot sends for the next pass (run-pass stopped at its model call); nothing is saved. The harness sends it to the washed agent and records the reply with wash-collect."
  (setv m (wash-manifest ctx) r (wash.load-record ctx.root args.id m ctx.env))
  (try (wash.run-pass r catch-prompt (pass-options ctx))
       (except [e PromptCaught] (return (ok e.text))))
  (ok f"wash {r.id}: the slot sent no prompt"))

(defn reply-caller [text tokens]
  "A model caller that answers with the collected reply."
  (fn [prompt] #(text tokens)))

(defn s-wash-collect [args ctx]
  "load-record, run-pass with the harness's reply (OUTPUT-FILE) as the model's answer, save-record."
  (setv [path err] (input-file ctx args.output))
  (when err (return err))
  (setv m (wash-manifest ctx)
        r (wash.run-pass (wash.load-record ctx.root args.id m ctx.env) (reply-caller (read-text path) args.tokens)
                         (pass-options ctx)))
  (wash.save-record ctx.root r m ctx.env)
  (ok (record-row r)))

(defn aar-texts [ctx]
  "{path: text} of every .tdg file under ROOT/AAR-DIR."
  (setv d (os.path.join ctx.root (aar.aar-dir ctx.root)))
  (dfor [dp _ fs] (os.walk d) f (sorted fs) :if (.endswith f ".tdg")
        :setv p (os.path.join dp f)
        p (with [h (open p :encoding "utf-8")] (.read h))))

(defn s-wash-prewash [args ctx]
  (setv diags (aar.run-checks (aar.compile-findings (aar-texts ctx)) ctx.root))
  (ok {"findings" (len diags)} diags))

(defn s-wash-load [args ctx]
  (ok (record-row (wash.load-record ctx.root args.id (wash-manifest ctx) ctx.env))))

(defn s-wash-status [args ctx]
  (ok (lfor [w p t c] (wash.worker-counts ctx.root (wash-manifest ctx) ctx.env) {"washer" w "passes" p "tokens" t "closed" c})))

;; ---------------------------------------------------------------- AAR

(defn saved-state [ctx]
  (try (store.load-state ctx.root) (except [FileNotFoundError] None)))

(defn aar-draft-path [ctx harness id]
  "Root-relative path AAR-DIR/HARNESS/STAMP-ID.tdg for a draft report, as file-aar names a filed one."
  (.join "/" [(aar.aar-dir ctx.root) harness f"{(aar.stamp-of (common.now-of ctx.env))}-{id}.tdg"]))

(defn s-aar-scaffold [args ctx]
  "Print an AAR scaffold (counts from state when it exists); --file writes the draft under AAR-DIR and prints its path
  from the working directory, the path argument aar-validate takes (dc-fix6-D S3)."
  (setv harness (or args.harness "cli")
        text (aar.scaffold-aar args.type args.id harness :now (common.now-of ctx.env) :state (saved-state ctx)))
  (if (not args.file)
      (ok text)
      (do (setv rel (aar-draft-path ctx harness args.id))
          (common.write-in-root ctx rel (+ text "\n"))
          (ok (os.path.relpath (os.path.join ctx.root rel))))))

(defn s-aar-validate [args ctx]
  (setv [path err] (input-file ctx args.file))
  (if err err (ok None (aar.validate-aar {path (with [f (open path :encoding "utf-8")] (.read f))}))))

(defn s-aar-compile [args ctx]
  "Each compiled check as a keyword list (:finding :pattern :severity :files), s-expressions like every other result."
  (ok (lfor c (aar.compile-findings (aar-texts ctx)) {"finding" c.finding "pattern" c.pattern "severity" c.severity
                                                       "files" (list c.files)})))

;; ---------------------------------------------------------------- tables

(setv OUT [["--out"] {}]
      HANDLERS {"render-docs" s-render-docs "package" s-package "render-views" s-render-views "expand" s-expand
                "pack" s-pack "unpack" s-unpack "schema-export" s-schema-export
                "schema-check" s-schema-check "to-sexpr" s-to-sexpr "from-sexpr" s-from-sexpr "migrate" s-migrate
                "cite-verify" s-cite-verify "scaffold" s-scaffold "suggest-chunks" s-suggest-chunks
                "manifest-check" s-manifest-check "wash-start" s-wash-start "wash-prompt" s-wash-prompt
                "wash-prewash" s-wash-prewash "wash-load" s-wash-load "wash-collect" s-wash-collect
                "wash-status" s-wash-status "aar-scaffold" s-aar-scaffold "aar-validate" s-aar-validate
                "aar-compile" s-aar-compile}
      ARGS {"render-docs" [[["--check"] {"action" "store_true"}] OUT]
            "package" [[["--check"] {"action" "store_true"}] OUT]
            "render-views" [[["--check"] {"action" "store_true"}]]
            "expand" [[["--check"] {"action" "store_true"}]]
            "pack" [[["--check"] {"action" "store_true"}] OUT]
            "unpack" [[["pack"] {"metavar" "PACK"}] [["--out"] {"required" True "metavar" "DIR"}]]
            "schema-export" [OUT] "to-sexpr" [[["json_file"] {"metavar" "JSON"}] OUT] "from-sexpr" [[["tdg"] {}] OUT]
            "migrate" [[["tdag"] {}] OUT] "cite-verify" [[["--offline"] {"action" "store_true"}]]
            "scaffold" [[["brief"] {}] [["dir"] {}]]
            "wash-start" [[["--phase"] {"required" True}] [["--about"] {"required" True}]]
            "wash-prompt" [[["id"] {}]]
            "wash-load" [[["id"] {}]]
            "wash-collect" [[["id"] {}] [["output"] {"metavar" "OUTPUT-FILE"}] [["--tokens"] {"type" int "default" 0}]]
            "aar-scaffold" [[["type"] {}] [["id"] {}] [["--harness"] {}] [["--file"] {"action" "store_true"}]] "aar-validate" [[["file"] {}]]}
      VIEWS {"wash-status" (common.empty-line "no worker-phase washes") "render-docs" (common.clean-line "docs up to date")
             "render-views" (common.clean-line "views up to date") "expand" (common.clean-line "expansion up to date") "pack" (common.empty-line "pack layout clean")})
