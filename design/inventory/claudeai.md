# Inventory: claude.ai project "taskdagger" (claude_proj_011CgF3QELwtwbMQzwRhsPbB) + artifact
Chats: "Spec linter for citation verification" (94999792-384a-4c65-ae15-fae6ad00ab3f, 2026-10-17..11-04), "Taskdagger improvement plans in repo" (561d4f6f-9551-44f4-8462-578bf1c951ff), 2 motion-graphics chats (video explainer, not tool features), 1 server chat (not taskdagger). Project files: none.
Artifact "Taskdagger Revisions" 04a9900e-3784-467e-a355-3e9cdf902676 (5 proposed doc changes).

| id | feature | status | source | notes |
|---|---|---|---|---|
| CA-001 | Replace JSON DAGs with s-expression DAGs; fold the spec format in so the spec IS the build plan | proposed (Joe) | chat 9499 msg 8 | Joe: "this is way more interesting than just having a plain task dag" |
| CA-002 | Spec carries why, what, how; what derives from why, how from what; why authored, never generated, preserved first | proposed (Joe) | msg 24-25 | links: what :for why, how :for what |
| CA-003 | Lint the derivation chain: what without :for -> unjustified; how without :for -> untraceable; why nothing serves -> unmet unless tagged aspirational | proposed | msg 25 | assistant design Joe built on |
| CA-004 | Record rejected alternatives with reasons on why nodes (why-not) | proposed | msg 25 | |
| CA-005 | Negative forms why-not (non-goals), what-not (exclusions), how-not (rejected approaches / known failure modes) | proposed (Joe asked) | msg 26-27 | |
| CA-006 | Every not carries :reason and :revisit-when (explicit "never" allowed; missing = lint error) | proposed | msg 27 | |
| CA-007 | Lint: reintroducing a not's term fails unless the not is explicitly reopened | proposed | msg 27 | |
| CA-008 | Work orders inject relevant how-nots (like conventions) | proposed | msg 27 | |
| CA-009 | when/where/which as qualifiers on nodes, not layers; small closed 'when' vocabulary (always, never, before, after, until, while); 'which' = decision form grouping chosen option + nots; also 'who' (roles/owners) | proposed, Joe unsure (maybe YAGNI) | msg 28-29 | default: qualifiers only, no new layers |
| CA-010 | Glosses as code: terse gloss = call form (verb object :qualifier sym); each verb owns a prose generator; generated prose follows STE rules (one word one meaning); checker verifies rendered sentences | proposed (Joe: "terse glosses with dynamic templates", constrained vocabulary, STE) | msg 28-29 | |
| CA-011 | Closed vocabulary: reader + dispatch table, no eval, no spec-defined macros | proposed | msg 7, 29 | |
| CA-012 | One tree, many interpreters: lint, verify, gloss, schema (JSON Schema export of field/enum forms) | proposed | msg 7 | |
| CA-013 | claim forms must carry (cite :url :quote); verify interpreter fetches via urllib, exact-matches the verbatim quote, cached by (url, quote); BLOCKED verdict for sites that block scripts; missing cite fails lint | proposed | msg 7 | |
| CA-014 | Terms declared once with a type; misuse of a term across categories = type error | proposed | msg 7 | |
| CA-015 | Implementation language Hy ("Hy is ideal"); JS kernel is a different project, never conflate | decided (Joe) | msg 28 | reverses sexpr-dag.md "prefer in-house reader to Hy" |
| CA-016 | Dogfood: write the redesign's own design suite in the new format; bootstrap like a compiler (minimal reader+lint first) | decided (Joe leaning) | msg 28-29 | |
| CA-017 | Mission and spec become the tree; scenarios and walkthrough stay independently written but linked to tree nodes for coverage | proposed; Joe "Yes, that's it" on walkthrough example | msg 29, 52 | keeps the independent cross-check |
| CA-018 | IR is the source; extractive generators produce human-facing docs from the IR | decided (Joe) | msg 52 | authority flips from prose to tree |
| CA-019 | One grammar for Hy reader and in-house reader: symbols, strings, integers, keywords only; no decimals; section numbers always strings; a test runs both readers over the same files and fails on any difference | proposed; Joe "sounds good" | msg 52-53 | |
| CA-020 | Context cache: YAGNI for taskdagger (IR is the plan) | rejected (Joe) | msg 52 | supersedes dogfood-v2 "highest priority context cache" |
| CA-021 | No arbitrary caps on semantic logs (handoff bridge threshold); littlewing's concern, not taskdagger's | rejected for taskdagger | msg 52 | |
| CA-022 | Rename "CHL companion" for what it does; naming rule (name says what it does, not origin; no reuse of existing terms); reserved terms enforced by packager | done in cbtdag (structural companion) | msg 34-40 | v3: companion folds into the tree; keep reserved-term check |
| CA-023 | Lint: a new term may not contain an existing term from a different category | proposed | msg 39 | |
| CA-024 | Phase-independence checkable from DAG (no item depends on a later phase) | proposed | msg 9 | |
| CA-025 | multiedit grep BrokenPipe when piped to head | bug (fixed in cbtdag?) | msg 37 | check |
| RV-001 | Preservation hierarchy: design spec > fulfilled contracts (durable unit) > dag > implementations (disposable) | proposed | artifact sec 1 | |
| RV-002 | Granularity default = single responsibility; decompose unless trivially obvious; quality_metric < 0.5 is a warning, not a split gate | proposed | artifact sec 2 | conflicts with current SKILL.md rule; adopt proposed |
| RV-003 | Split justification: default split; exceptions only trivial units; dense cut -> find narrower waist | proposed | artifact sec 3 | |
| RV-004 | Work order Composability Requirements: single responsibility, independently testable, injected deps, state/compute separated, extractable helpers, contract is the complexity budget | proposed | artifact sec 4 | |
| RV-005 | Critical rule "Composability is structural, not cosmetic" | proposed | artifact sec 5 | |

## From Joe's memory (account memory, his stated words)
| id | feature | status | source | notes |
|---|---|---|---|---|
| MEM-001 | "Intent brief" as a lightweight pre-build document type: thesis, problem, solution shape, success criteria, non-goals, open questions; seeds the design suite when a project is ready | proposed (Joe) | /account/topics/code-style.md | |
| MEM-002 | Context wash stops when it runs dry (a few dozen load-bearing items), not early, not long past useful; suppressed punctuation keeps generation going; unpredictable checkpoints (restate instructions at twin-prime item numbers) | proposed (Joe) | /account/areas/taskdagger.md; scratchpad sessions/2026-11-21/RECORD.md sec 11 (branch db-v1) | RECORD sec 11 adds: one designated terminator only when stop condition holds; item = recall you could point to; item counts only if forgetting costs something; code-side stream cutoff on template/overlap signals; separator A/B; reframe wording so classifiers don't trip; restore lost 2026-08-29 wording |
| MEM-003 | Wash experiments on free/cheap endpoints (GLM, OpenRouter, DSPy, RunPod) | proposed, later | db proposals 20261122T053804767-f432a9 | experiment, not a tool feature; out of build scope |
| MEM-004 | Motion graphics explainer video for taskdagger | proposed (Joe) | /account/areas/taskdagger.md | separate deliverable, not tooling |
| MEM-005 | Portability always: no hardcoded home paths, self-contained units; OO design (encapsulation, declared interfaces, shared base behavior) | standing rule (Joe) | /account/topics/code-style.md | |
| MEM-006 | Formats agents read/write optimized for token efficiency and AI ergonomics, not humans | standing rule | code-style.md | |
