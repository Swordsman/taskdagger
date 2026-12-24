# taskdagger v3: what is recorded as canon, and who said it

Snapshot 2026-12-22, from branch td/fix-review of Swordsman/prototypes-scratchpad, folder taskdagger/. Tags: [Joe-stated] means it traces to type 0's own words (the four task messages of 2026-12-22, or type 0's saved memory). [inferred] means an earlier Claude session or a builder chose it. File ids are paths under taskdagger/.

## 0. Summary
- What: a rebuild of taskdagger (contract-based task DAG skill) as "v3": the design spec, contracts and build plan are one s-expression tree, with Hy tooling, lint, freeze gate, planner, executor state and docs.
- Where: folder taskdagger/ on branch claude/taskdagger-complete (per-tier branches td/*), not main.
- State: 77 build units built; 4 independent reviews (build/review/r1.md, r2.md, r3.md plus r3-e2e.md, r4.md) found 46 findings; the design was renegotiated (dc-reneg-review, dc-reneg-r4); fix rounds A and B are merged on td/fix-review; area C (CLI, docs, end-to-end lifecycle test) is in progress.
- Corrections: say which line is wrong and what it should be. Anything tagged [inferred] is fair game; a correction flows back as a design edit plus re-frozen contracts.
- Section 7 lists the open questions that need a short answer from type 0.

## 1. Sources treated as taskdagger
Inventories: design/inventory/*.md. Source id prefixes in FEATURES.md (305 rows): AG agenda, CD code, DS design docs, SK skill docs, HX history and siblings, CA claude.ai project, MEM memory.
- Swordsman/cbtdag (taskdagger v2 dev repo): main feature source. agenda/ (AG, inventory/agenda.md), design/03-13 and top-level specs (DS, inventory/design.md), PRs 1-32 (HX), multiedit and its 219 tests, 21 recorded bugs as regression targets (spec.tdg pa-cbtdag). [inferred: that cbtdag is the canonical v2]
- taskdagger skill in the swords-sync plugin repo (skills/taskdagger): SKILL.md and references (SK, inventory/skill.md) and the live CLI code taskdagger-cli.py, washing_machine.py, multiedit.py, design_suite_check.py (CD, inventory/code.md). [Joe-stated that taskdagger lives there]
- claude.ai project "taskdagger" (claude_proj_011CgF3QELwtwbMQzwRhsPbB), chats "Spec linter for citation verification" and "Taskdagger improvement plans in repo", artifact "Taskdagger Revisions" (CA, inventory/claudeai.md). Source of the s-expr redesign, why/what/how layers, not-forms, Hy choice, tree-is-normative. [CA rows marked "(Joe)" trace to type 0; others marked "assistant design Joe built on"]
- Type 0's memory (MEM-001..006): intent brief document type, wash stops when dry, portability, agent-first formats. MEM-005 adds "OO design (encapsulation, declared interfaces, shared base behavior)" as a Joe rule. [inferred link; FLAG: the OO part is not in the list of rules this file was given]
- The db (proposals table): MEM-003 wash experiments on cheap endpoints (marked out). [inferred]
- Scratchpad taskdagger-sexpr/report.md and sift/: proposed CLI s-expr front end, dag-to-sexpr commands, DAG envelope decision (HX-002..004). Folder left untouched. [inferred]
- Swordsman/tritdagger: non-evaluating parser, canonical serializer, full SHA-256 identity, typed loader collecting all errors, byte-checked generated Markdown, evidence-only verification (HX-058..061, pa-tritdagger). [Joe-stated 2026-12-22 17:40: "tritdagger is an evolution of the same project, so in a way it is the same project".]
- Swordsman/tdag: source of the tdag v1.3 to taskdagger migration (c-migrate, F-bridge-06) and plain-DAG loading. FLAG: treated as taskdagger's predecessor; unconfirmed.
- Dragonglass: its 29 contracts are a freeze-gate regression target (F-contracts-10) and its numbers a worked AAR example (F-docs-42); the analytical layer is out (F-out-29). FLAG: loosely related project used as test data.
- ASD-STE100 Simplified Technical English: rules for generated prose (pa-ste). [inferred]
- Not used as features: motion-graphics chats (explainer video, F-out-34), a server chat, grokdagger (F-out-32).

## 2. Decisions in design/spec.tdg
Early notes D1-D7 map to dc-one-value, dc-grammar, dc-vocab-data, dc-hy, dc-multiedit-python, dc-state-json, dc-contains-ids.
- dc-one-value: every keyword field takes one value, lists wrapped; over spliced variadic fields (design/13). [inferred] Overrides FEATURES.md decision 19.
- dc-grammar: one grammar (lists, dot-free symbols, strings, integers, keywords; booleans true/false; dotted ids as strings); over full Hy grammar and in-house-only. [inferred; Hy itself Joe-stated] Overrides FEATURES.md decision 20 (t/nil).
- dc-reneg-confidence: provenance :confidence removed everywhere (the extractor hard-coded 50 and nothing read it); legacy dag.json confidence passes through the bridge as opaque legacy data; wash closure-confidence renamed closure-count (a count, not a probability). [Joe-stated 2026-12-23: "the made up (and totally useless) confidence nonsense should get axed"]
- dc-vocab-data: vocabulary as data files vocab/*.tdg; over vocab in code. [inferred]
- dc-hy: Hy 1.3.1 on Python 3.9+; over Python only. [Joe-stated, 2026-10-17 "Hy is ideal"; version pin inferred]
- dc-multiedit-python: multiedit stays a single Python file; over port to Hy. [inferred]
- dc-state-json: execution state is JSON with a revision counter under .taskdagger/; over .tdg state. [inferred]
- dc-contains-ids: (contains ...) takes ids or nested forms, contracts in own files; over nested-only. [inferred]
- dc-granularity: decompose by default, quality metric warns, never gates; over cost-gated splits. [inferred from the Revisions artifact]
- dc-tree-normative: mission.tdg and spec.tdg normative, scenarios and walkthrough non-normative, docs generated; over prose as source. [Joe-stated per CA-017, 2026-10-21]
- dc-features-decisions: adopt the 57 "Decisions on conflicts" in FEATURES.md unless a dc form overrides; over re-deciding each. [inferred; all 57 are Claude defaults]
- dc-seams: advisory label-propagation chunk suggestions, user confirms; over no seam help. [inferred]
- dc-plan-shape: Plan, Task, Chunk, Edge, GateRecord defined once in c-plan. [inferred]
- dc-state-shape: c-state's dict and status names are canonical. [inferred]
- dc-settings: settings only via c-manifest dotted keys, defaults validated mode, threshold 50. [inferred]
- dc-loader-forms: loader takes injected forms so t1 never calls the t4 bridge. [inferred]
- dc-hash-encoding: JSON contracts hash through the bridge's form. [inferred]
- dc-diag-multiset: diagnostic lists compare as multisets. [inferred]
- dc-one-json-encoding: the only JSON is legacy dag.json shape. [inferred]
- dc-aimpack: suite packs as munpack-readable MIME (type 0's aimpack format). [format is type 0's; using it here inferred]
- dc-tiers: each module in the project's :contains is a tier and chunk. [inferred]
- dc-tier-direction: lower tiers never import higher ones; dependencies injected. [inferred]
- dc-suite-root: suite root is taskdagger/design; inventory moved inside it. [inferred]
- dc-cite-freshness: citations refetched every run. [inferred]
- dc-adapters: one test adapter file per module. [inferred]
- dc-short-hash: short hash is 16 hex everywhere. [inferred]
- dc-prose-view: design/prose/ is a derived reading view. [inferred]
- dc-freeze-v3: every contract frozen at once by tools/check_tdg.py at commit 7af0e67; over freezing boundaries only. [inferred]
- dc-reneg-t1-fixtures: fixture entry tests.adapters.fixtures:add2. [inferred]
- dc-reneg-lint-dogfood: task belongs to a build unit, modules may nest, groups split (c-freeze-fields, c-freeze-context, c-t5-*). [inferred]
- dc-reneg-t3-plan: verification tasks for doc chunks; integration waits on nested chunks. [inferred]
- dc-reneg-t4: plists compare as maps, data keys verbatim, (json "...") accepted, reviews only from the review step. [inferred]
- dc-reneg-t4b: work-order section order follows the invariant. [inferred]
- dc-reneg-t5: shared c-commands-common module; honest gates; render on a temp copy. [inferred]
- dc-reneg-review: the .tdg tree is the one maturity source; freeze hashes in .taskdagger/freezes.json; sync and record-evidence commands; evidence-checked report-done. [inferred]
- dc-reneg-r4: one fixture-kinds definition shared by lint L405 and freeze C204/C205. [inferred]
Negative forms:
- why-not wn-workflow-engine (never), wn-ratings (never), wn-log-caps (never, littlewing's job). [inferred]
- why-not wn-context-cache: YAGNI. [Joe-stated 2026-10-21, cl-joe-context-cache]
- what-not xn-exec-dags (until a sandbox design and Joe asks), xn-blueprint-ui (until Joe asks), xn-universal-library (EBC seed project), xn-dotted-ids (settled by dc-grammar). [inferred]
- how-not hn-verify-unrun, hn-silent-graph, hn-truthy-hash, hn-eval, hn-unlocked, hn-two-schemas, hn-edit-generated, hn-shim, hn-mid-build-wash, hn-inject-findings, hn-home-paths: v2 bugs or rules. [inferred; hn-home-paths Joe-stated as portability]

## 3. Out of scope (FEATURES.md, status out)
All 35 reasons were written by Claude. Only F-out-08/09 (context cache) and F-out-19 (s-expr chosen) rest on type 0 rulings.
- F-out-01 Agenda directory-as-state in dev repo: dev-repo habit.
- F-out-02 Stale claim by last commit: rejected.
- F-out-03 Multi-pass wash machine, prewash, redactions: superseded by one-shot wash.
- F-out-04 Drone hang diagnosis rewrite: never reproduced.
- F-out-05 Locate Kimi frontend work: type 0's own to-do.
- F-out-06 Recover lost practices: unrecoverable.
- F-out-07 session_history SQLite tool: dev-repo tooling.
- F-out-08 Context cache / session bootstrap: rejected by Joe (YAGNI).
- F-out-09 Context cache ruling: the decision itself.
- F-out-10 Caps on semantic logs: littlewing's concern.
- F-out-11 Dogfood the rebuild on itself: process, not a skill feature.
- F-out-12 CLAUDE.md compression, flight recorder: dev-repo habit.
- F-out-13 Context daemon, token economics: levity, winnow, littlewing.
- F-out-14 Hook safety tests: other project.
- F-out-15 Intent-driven orchestration: architecture scale, undecided.
- F-out-16 Stale cbtdag fixes, EBC seed keep or retire: type 0's decision.
- F-out-17 Repo-state convention skill: another skill.
- F-out-18 Spectral clustering seams: practicality doubted (a light advisory pass is in, dc-seams).
- F-out-19 JSON vs s-expr experiment: superseded by Joe's s-expr choice.
- F-out-20 Executable DAGs, macros, runnable predicates: never-eval rule.
- F-out-21 Terser shorthand: open question (oq-shorthand).
- F-out-22 Wash phase 0 via v2 companion machinery: companion folds into tree.
- F-out-23 Universal library / EBC seed: belongs to that project.
- F-out-24 Interactive blueprint, MCP tools, websocket: post-MVP surface.
- F-out-25 Task selection strategies: readiness order suffices.
- F-out-26 Per-file scheduler and shell scripts: old host-specific tooling.
- F-out-27 littlewing archival hook, handoff indexing: littlewing/winnow.
- F-out-28 Cross-language replay via universal IR: USG project.
- F-out-29 Dragonglass analytical layer: never packaged.
- F-out-30 nestsplit markdown tool: separate tool.
- F-out-31 Claude Code invocation patterns doc: covered by work orders.
- F-out-32 grokdagger, visual briefs: separate ideas.
- F-out-33 Wash experiments on cheap endpoints: experiment.
- F-out-34 Explainer video: separate deliverable.
- F-out-35 Hy as implementation language: a build decision, not a feature.

## 4. Where type 0's words were interpreted
- "keep up rose concise..." read as "keep the prose concise, complete, well structured, and modular". [inferred, dictation fix]
- "...modular as we, just like the code" garbled; read as "as well". [inferred]
- "new folder inside prototypes scratchpad" read as taskdagger/ on a new branch, not main, not inside the existing taskdagger-sexpr/ folder. [inferred]
- "task dagger" read as the redesign (v3, s-expr tree in Hy) from type 0's memory, not a polish of the live v2 skill. [inferred; the biggest single reading]
- "all proposed features": every row in the six inventories whose status is designed, proposed, todo, idea or idea-from-sibling, plus everything v2 already does, merged into 305 features; 35 marked out by Claude. Sibling ideas (tritdagger) counted as proposals. [inferred]
- "no bugs, works perfectly": operationalized as fixtures on every leaf contract, pytest (1025+ tests), regression tests for every v2 bug in inventory/code.md, the suite linting itself clean, the freeze gate, tier integrations on taskdagger's own design/, and independent reviews (mission success-criteria). [inferred]
- "does everything it's supposed to do": after reviews, read as the documented lifecycle closing end to end through the CLI (r3-e2e case on i-t5-surface). [inferred]
- "apply all the principles taskdagger uses to its own development": design before build (phases p0-p5), frozen contracts per unit, parallel per-tier worktrees, proof by fixtures, renegotiation frozen-broken-frozen with errata, gate washes, AAR, the v3 suite written in its own format and linted by its own tools. [inferred] Note: F-out-11 marks dogfooding out as a feature while doing it as process.
- "maximally modular": one module per contract, 77 units, adapters per module, tier direction one way. [inferred]
- "everything planned before building": all contracts frozen at once (dc-freeze-v3), then six renegotiations during build. [inferred]
- mission.tdg ib-1 thesis, problem, solution shape, success criteria and non-goals: written by Claude. [inferred]
- mission.tdg whys: w-why-survives [Joe-stated]; w-one-source [Joe-stated in spirit, spec is the plan]; w-agent-first and w-portable [Joe-stated, memory]; w-surface [Joe-stated, wash runs dry]; w-parallel, w-design-first, w-proof, w-durable, w-isolation, w-checkable, w-learn [inferred from v2 skill text, not type 0's words].
- wn-ratings ("1 to 10 grades track nothing"): [inferred; may echo type 0, not traced]
- CA-022: the companion was renamed and folded into the tree; the "CHL" term is gone. [Joe-stated objection; replacement inferred]

## 5. Language and runtime
- Hy 1.3.1 on Python 3.9+; specs read as data, never evaluated. [Joe-stated Hy; pin inferred] (dc-hy)
- Runtime dependency closure hy==1.3.1 only; package taskdagger, src layout, console script taskdagger. [inferred] (plan-summary.md)
- Suite files are .tdg s-expressions; mission, spec, scenarios, walkthrough, contracts/*.tdg, plan.tdg. [Joe-stated s-expr; .tdg name inferred]
- D2 grammar: no dots in symbols, no floats, no brackets; booleans true/false. [inferred] (dc-grammar)
- An in-house reader plus Hy's reader; a test fails if they disagree. [inferred]
- multiedit and the bootstrap tools/ (check_tdg.py, workorder.py, record_hashes.py, tdg_units.py) are Python. [inferred]
- Tests: pytest; per-module adapters in tests/adapters/. [inferred]
- Execution state JSON under .taskdagger/ (state, freezes.json ledger, aar/). [inferred]
- A local venv was used as a workaround to install Hy in the build sandbox. [inferred; build detail, not shipped]

## 6. Delivery assumptions
- Work lives on claude/taskdagger-complete; tiers built on td/* branches and merged by the executor. [inferred]
- No pull request opened; nothing merged to main. [inferred]
- Scratchpad index not yet updated for taskdagger/. [inferred; planned last step]
- The new skill (skill/SKILL.md and references) is not installed into the swords-sync plugin repo; whether it replaces the live taskdagger skill is undecided. [open]
- The old scratchpad taskdagger-sexpr/ folder is left as is. [inferred]
- design/suite.aimpack must be repacked at the end. [inferred, errata]
- C280 (no review recorded) still fires on design contracts until the review step records :review forms. [inferred, errata]

## 7. Open questions for type 0
1. Was the target the s-expr/Hy redesign (v3), rather than finishing the current v2 skill as it is? Yes or no.
2. Should v3 replace the live taskdagger skill in the swords-sync plugin when done, or sit beside it under another name?
3. Merge to main of prototypes-scratchpad via a PR when done, or keep it on the branch?
4. oq-shorthand: add a terser function-level contract shorthand later, after a real project uses the closed vocab? Yes, no, or decide later.
5. Is tdag (the v1.3 tool the migrate command reads) a fair source too, like tritdagger, or a separate project to leave out?
6. Dragonglass: keep its 29 contracts as a freeze-gate regression target and its numbers as the AAR worked example?
7. Is "OO design" (encapsulation, shared base behavior) a rule you set, as MEM-005 records? The code is mostly functional modules.
8. Hy 1.3.1 pinned exactly, Python 3.9 floor: fine?
9. Of the 35 out items, should any come back in? Likely candidates: F-out-03 multi-pass wash, F-out-15 intent-driven orchestration, F-out-24 interactive blueprint, F-out-25 task selection strategies.
10. Is the dictation fix right: "keep the prose concise, complete, well structured, and modular as well"?
11. Was "apply all the principles" meant as a process rule only, or also as a shipped feature (dogfooding support), which F-out-11 excludes?
12. FEATURES.md decisions 1-57 are Claude's defaults. Want to skim them, or accept as is?
