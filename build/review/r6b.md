# Independent review r6b: tiers t3, t4, t5 (code vs contracts)

Scope: c-t3-plan, c-t3-exec, c-t4-docs, c-t4-legacy, c-t4-work, c-t5-surface and their units, source in design/modules/, judged against the user's rulings of 2026-12-23 (briefs/redo-design.md). Repros: tests/review/r6b/test_review_r6b.py (each xfail strict, each fails on its own assertion, checked with --runxfail).

## Findings

| id | severity | module / contract | problem | repro | suggested fix |
|---|---|---|---|---|---|
| REVIEW-r6b-1 | blocker | c-plan + c-state (roll-up) | Every build-module (a task whose :hierarchy holds function contracts) is also an empty sub-chunk. Roll-up never moves an empty chunk out of pending, and a parent needs every child chunk verified. So with every task of the project's own design completed, no tier gets past building and verify-chunk is impossible; under chunk-gate verified nothing crosses a tier. | test_tier_can_reach_verifying_after_every_task_completes | In c-plan, a module contract that is itself a task is not a chunk (or c-state treats a chunk with no members and no children as done). Add a fixture in which a tier holds a build-module. |
| REVIEW-r6b-2 | blocker | c-workorder (design and code) | Contradicts the 09:48 ruling ("every ... work-order section ... comes from macro-expanding the one tree") and the "readable prose only from gloss and template nodes" rule. v2's work-order template text (composability, testing, write safety, the wash groups A/B/C, completion protocol) is hard-coded in workorder.hy; no tree node holds it. It has already drifted from the tree's own wash rules (skill/references/wash.md words A/B/C differently). | test_work_order_section_prose_lives_in_the_tree | Move each fixed section into a template node (t-work-order) with rule nodes traced to v2's template, render it through c-derive's template renderer, and make the contract name the nodes, not paraphrase them. |
| REVIEW-r6b-3 | major | c-workorder build-context | The code checks artifact existence against model.root (design/), but artifact paths are relative to the project folder (cv-build-paths, and the order's own Acceptance Criteria). So all 90 generated orders in build/workorders say "No artifact or dependency files exist yet" and leave out Write Safety, although every artifact exists. Fix and rebuild orders lose v2's write-safety rules and the Files table. | test_work_order_files_and_write_safety_see_existing_artifacts | Resolve artifact paths against the project folder (the suite root's parent, as the Acceptance line states), and pin "root" in the contract. |
| REVIEW-r6b-4 | major | c-cli work-orders-generator (c-t5-surface) | The expansion's work orders, the ones workers get, are built with defaults() and not the project's manifest. Mode, Wash, Drone and the chunk-gate context ignore the project's settings: for the same task, expand writes "validated" while `work-order` says "enforced". | test_generated_work_orders_follow_the_project_manifest | Pass load-manifest(model.root) to work-orders in the generator, and state in c-cli and f-work-orders which manifest is used. |
| REVIEW-r6b-5 | major | c-wash record-dir | The contract defaults DIR to RECORDS/wash (cv-records). The code reads the manifest default ".taskdagger/wash" literally, so a root with (records :dir "records") gets its wash records outside its records dir. The same literal sits in the stubs output-path and in AAR-DIR. | test_wash_records_go_under_the_roots_records_dir | Resolve every records-relative default through c-tree records-dir. In c-manifest, write the defaults as RECORDS-relative names, not ".taskdagger/...". |
| REVIEW-r6b-6 | major | c-workorder write-work-order | The contract says RECORDS/work-orders/TASK-ID.md; the code hard-codes ".taskdagger/work-orders". | test_write_work_order_goes_under_the_roots_records_dir | Use records-dir(root). |
| REVIEW-r6b-7 | major | c-wash-presets prompt-path | The default slot (preset v2-wash) reads skill/wash/v2-wash.md four folders above the module. pyproject ships only *.hy and vocab/*.tdg, so in a pip-installed wheel load-preset, check-preset and wash-prompt all fail with FileNotFoundError (checked with a real wheel: the path resolves to /tmp/skill/wash/v2-wash.md). | test_v2_wash_prompt_ships_inside_the_package | Have expand also emit the view into the package (for example src/taskdagger/wash_presets/v2-wash.md as a second view path) and add it to package-data, or read it through importlib.resources. |
| REVIEW-r6b-8 | major | c-cli purposes.hy (c-t5-surface) | The one-line command purposes are a hand-written second copy in src, beside the tree's tools rows, and they have drifted: --help still says schema-export "Exports the vocabulary as JSON Schema", while the tree and tools.md say s-expression schema forms. That is human-facing prose from outside the tree (09:52 ruling). | test_help_purposes_agree_with_the_tree | Generate purposes.hy from the tree's tools rows as an :outputs expansion (lint L601 then catches hand edits), or have --help read the rows. |
| REVIEW-r6b-9 | major | c-workorder sec-citations | node-lines prints only a :text field. Cited decisions (dc-*), conventions and templates show up as bare ids, so their :why (or :rule) never reaches the worker, though the contract says each cited node's text is carried and the user's rule is that the why is never lost. | test_spec_citations_carry_a_cited_decisions_why | Print each head's prose field (decision :chose and :why, convention :rule, template :doc, rule :text) and add a fixture with a cited decision. |
| REVIEW-r6b-10 | minor | c-cli text mode | format-text shows FILE:LINE or "-" but never the subject, so `plan` prints "-: info P211: effort absent" once per task with no task named. | test_text_mode_diagnostic_names_its_subject | When a diagnostic has no position, show its subject in text mode. |

## Checked against the special points

- Wash as a plugin slot: matches the 09:38 ruling. There are five slot kinds (prompt, program, skill, preset, none). The core holds no stop, budget or pass-cap rule. The v2-wash preset keeps its two-empty-passes rule in code. skill/wash/v2-wash.md is byte-identical to type 0's v2 prompt (compared with /home/claude/cbtdag/skill/references/wash.md). The none preset and slot none both disable washing. Defects: r6b-5, r6b-7.
- JSON: `import json` appears only in src/taskdagger/bridge.hy. Other modules reach legacy JSON only through bridge functions. State, ledger, archive, wash, checkpoints and the manifest are s-expressions. No defect apart from the stale help string (r6b-8).
- Work orders: they carry v2's template sections and the self-contained-check passes, but see r6b-2, r6b-3, r6b-4 and r6b-9.
- CLI output: --sexp gives one (result :data :diagnostics :exit) form. Text-mode data is canonical s-expression, with diagnostics on stderr. Minor: r6b-10.
- Generated docs: expand --check and render-views --check both report up to date for design/. Every file under skill/ and README.md is a declared view. Exceptions: r6b-8 (--help) and r6b-2 (work-order prose).

## Contracts reviewed and found correct

c-plan-check, f-check-plan, c-seams, f-suggest-chunks, c-readiness, f-ready-tasks, c-store, f-init-layout, f-save-state, f-load-state, f-append-checkpoint, f-resolve-slot, f-wash-start, f-wash-allowed, f-run-pass, f-load-record, f-worker-counts, f-v2-stop, f-v2-parse-items, f-v2-notices, f-v2-stalled-run, f-v2-escalate-notice, f-v2-emphasize, f-check-preset, f-split-adversarial, f-self-contained-check, c-schema-export

Not reviewed in depth (only JSON confinement and output checks): c-gloss, c-render, c-views, c-cite, c-derive, c-aliases, c-bridge, c-migrate, c-archive, c-manifest, and the c-t5 docs units.

## Verdict

Not ready to freeze t3 to t5.

- r6b-1 stops the lifecycle from closing on the project's own design: no tier can be verified.
- r6b-2 puts the work-order prose outside the tree, against the 09:48 ruling.
- The majors mostly sit at one seam: paths and settings are resolved from the wrong root or from defaults (r6b-3 to r6b-7), so the fixtures, which use .taskdagger, no manifest and no existing artifacts, cannot catch them.

Wash, the JSON ban and the s-expression output match the rulings.
