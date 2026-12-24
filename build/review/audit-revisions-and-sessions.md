# Audit: Taskdagger Revisions artifact and the user's own rulings in past sessions and chats

Snapshot 2026-12-23. Read-only audit; nothing in design/ or code was changed. Part 0 is the user's main session and the primary input. Later parts were done in passes; where a full read disagrees with an earlier partial pass, the full read wins (parts 2a and 2b were newest-pages-only passes).

Not fully read: the older half of 'CBTdag skill setup' (July 12, mostly prime-spine work), 'Littlewing uploads' (other projects), two June design-by-contract sessions and two dragonglass sessions ('Chat session', older 'Repo file status'). Points 17 and 18 of turn 44 of the main session are cut off by the read tool and need pasting.

<!-- audit-main-session.md -->
## Part 0: main session, Spec linter for citation verification

Summary. claude.ai Project chat 94999792 (project claude_proj_011CgF3QELwtwbMQzwRhsPbB), 69 messages, 2026-10-17 to 11-04, every index read with read_original_project_chat; type 0 typed turns: t0, 2, 4, 6, 8, 10, 12, 14, 16, 18, 20, 22, 24, 26, 28, 30, 32, 34, 36, 38, 40, 44 (points 1 to 16), 46, 48, 52, 54, 56, 58, 60, 62, 64, 66. No saved artifacts (list_artifacts empty). Turn 44 points 17 and 18 NOT recovered: the tool cuts after point 16, and the share link returns only the claude.ai app shell to WebFetch (page is rendered client-side). Type 0 must paste them. Main findings: (1) dc-grammar is CONDITIONAL-UNMET: type 0's yes was "I'd like to see what you have in mind ... but it sounds good", the write-up was offered (t53 "Want it written up properly?") and never delivered, and v3's dc-grammar adds "confidence 0-100", which was never in the proposal type 0 saw; (2) the why plus URLs to builders (t44.2) is contradicted by F-workorder-11 "citation only by default"; (3) maybe/maybe-not stance (t30), walkthroughs passed to workers (t44.3), Hy-vs-in-house as user choice with token comparison (t44.1), plugin-copy policy (t44.9-10), log-destination pluggability (t44.8) and dogfooding (t28 #4, excluded as F-out-11) are missing or contradicted; (4) ASD-STE100 and the citation-regex linter are type 0's ideas but tagged inferred/proposed.

Status key: PRESENT-STATED, PRESENT-INFERRED (present, tagged inferred or assistant), CONDITIONAL-UNMET, CONTRADICTED, MISSING, N/A (not about taskdagger, or logistics).

| turn | quote (trimmed) | decides / asks / approves / rejects / open | v3 status | v3 location |
|---|---|---|---|---|
| t0 | "take a look" | asks review of a pasted ML-runtime spec (not taskdagger) | N/A | |
| t2 | "don't know how you could do A or D without B and not be equally as guilty" | rejects errata or patch without citation check first; asks what C (spec linter) is | PRESENT-INFERRED (principle: verify citations before claims) | F-cite-01 |
| t4 | "check urls to verify that all citations were legitimate ... package a quote ... regular expression ... download from the url and run the regex match" | proposes citation verifier: quote as regex, fetch URL, match | PRESENT-INFERRED; regex form changed to exact match | features.tdg:154 F-cite-01 "exact-matches quote", sourced CA-013, not tagged type 0 |
| t6 | "well-defined spec format, maybe utilizing ASD-STE100 ... constrained vocabulary, grammar, schema ... linter ... citations could be functions/macros ... glosser ... human readable" | proposes the spec format, STE, citations as self-checking forms, glosser | PRESENT-INFERRED (mis-tagged) | CANON.md:23 pa-ste "[inferred]"; spec.tdg:269 |
| t8 | "fold this concept into taskdagger ... replace the json dags with sexpr dags ... the spec is the build plan" | decides: spec-is-build-plan, s-expr DAG | PRESENT-STATED | F-vocab-13 (CA-001), mission w-one-source |
| t10 | "do you have the shared index/wiki doc in your awareness ... foveated memory ... SOP" | asks about wiki access; not taskdagger | N/A | |
| t12 | "that dag format agent has been running for 20 minutes" | logistics | N/A | |
| t14 | "make the arcagents the conversation agents and run haiku on the frontend" | arcagent frontend idea; other project (Foveated Memory) | N/A | |
| t16 | "pass messages between the user and the arcagent" | clarifies t14 | N/A | |
| t18 | "haiku is very stable ... it shouldn't have any difficult passing messages" | judgment on t14 | N/A | |
| t20 | "write this up to the wiki as proposed" | approves wiki write-up of arcagent frontend | N/A | |
| t22 | "let's proceed with taskdagger and all the rest of that stuff" | approves proceeding with the s-expr taskdagger direction | PRESENT-STATED | CANON 1 |
| t24 | "design spec says what to build and why ... the how is derived from the what, and the what is derived from the why ... with the why, everything else can be rederived" | decides: why is first-class and outranks what and how | PRESENT-STATED | mission.tdg w-why-survives; F-vocab-13 (CA-002) |
| t26 | "should what-not and how-not be recordable as well?" | asks; answered yes | PRESENT-STATED | F-vocab-14 (CA-005) |
| t28a | "should when/when-not and where/where-not be things too? ... or is that ... yagni?" | open question | MISSING (open item not recorded as open) | no when/where in vocab or CANON 7 |
| t28b | "terse glosses with dynamic templates ... constrain the vocabulary ... STE to the prose ... gloss using symbols or macros ... rather than ... strings" | decides gloss shape | PRESENT-INFERRED | F-gloss-01, spec.tdg:30 (CA-010 "proposed") |
| t28c | "Hy is ideal, that js kernel stuff is a different project ... don't conflate" | decides Hy; separates js kernel project | PRESENT-STATED (later softened, see t44.1) | CANON.md:31 dc-hy |
| t28d | "#4: ... I'm leaning towards dogfooding" | leans toward dogfooding taskdagger on itself | CONTRADICTED | FEATURES.md:389 F-out-11 "out"; CANON Q11 open |
| t30a | "when you say CHL ... Curry Howard Lambek ... if that stands for two things that's gonna be a problem" | flags name conflation | PRESENT-STATED | F-package-02, F-lint-15 |
| t30b | "I can't make a decision on ambiguously vaguely defined name drops" | rule: define terms in questions to type 0 | MISSING in skill prose | design-phase reference has no rule |
| t30c | "maybe we should have maybe/maybe-not ... for things we're considering ... but haven't decided on yet" | proposes undecided stance | MISSING | grep "maybe" empty in FEATURES.md, design/, skill/ |
| t32 | "I don't think you can attach the repo to this session" | logistics | N/A | |
| t34-38 | "what ... does CHL companion even stand for" / "horrendous conflation" | rejects the name CHL companion | PRESENT-STATED | F-package-02 reserved term |
| t40 | "sure you can rename it" | approves rename to structural companion | PRESENT-STATED | CA-022 |
| t44.1 | "hy is a pure python dependency ... token consumption ... compare them ... translate from the in-house to hy ... make it an end-user choice ... idk" | leaves open: Hy vs in-house; wants token comparison; leans end-user choice | CONTRADICTED (dc-hy settled firmer than type 0) | spec.tdg:211 dc-hy; CANON.md:31 |
| t44.2a | "creation of the build spec dag and the design doc are one and the same ... a stage before the prose or the dag ... no room for divergence" | decides single IR source; prose and DAG derive from it | PRESENT-STATED | dc-tree-normative CANON.md:36 |
| t44.2b | "including the 'why' and urls and such is actually quite likely to be a good idea, since otherwise the subagents could be lacking critical information" | decides why and URLs reach builders | CONTRADICTED | FEATURES.md:233 F-workorder-11 "citation only by default" |
| t44.2c | "only one opportunity for essential details to be lost ... writing down the details into the IR" | rationale | PRESENT-INFERRED | dc-tree-normative |
| t44.2d | "definitions of the various companion docs ... structure that for TTS" | asks for definitions, TTS-friendly | N/A (communication) | |
| t44.3a | "I'd need to see examples of what that would look like" | conditional on seeing walkthrough examples; later met at t52 ("Yes, that's it") | PRESENT-STATED | q-walkthrough-example card |
| t44.3b | "walkthroughs ... their own branch ... passed to the subagents when the tasks are assigned ... plain prose ... or generated ... or even just allow both" | decides walkthroughs go to workers; both prose forms allowed | MISSING | work-order section list has no walkthrough or scenario excerpt |
| t44.3c | "fundamental core purpose is for agents and humans alike ... uncaught ambiguity ... verifies to the user" | purpose of scenarios/walkthrough | PRESENT-INFERRED | F-vocab-17, F-lint-19 |
| t44.4 | "define context cache? ... how exactly we're representing the context" | asks; later ruled YAGNI at t52 | PRESENT-STATED | mission.tdg:60 wn-context-cache |
| t44.5 | "explain what bridge is again?" | asks | N/A | |
| t44.6 | "withdrawn item ... no idea which representation experiment ... but sure ok" | approves withdrawal without knowing it | N/A (unverified approval; note) | |
| t44.7 | "name change yeah that's fine" | approves rename | PRESENT-STATED | |
| t44.8 | "keep the door open to alternative storage locations and methods ... for where/how to record logs ... not to hardcode ourselves into a corner" | decides log destination must be pluggable | CONTRADICTED (flight recorder dropped as dev habit) | FEATURES.md:390 F-out-12; CANON.md:82 |
| t44.9 | "two copies of the skill ... important that we establish a policy ... github automation that automatically pushes reflections ... into the plugin repo" | open; requires a policy | MISSING | CANON.md:138 says undecided; no policy item |
| t44.10 | "aimpack ... pulled/pushed in via some sort of github automation ... skill buildstep packaging could be a github automation" | open; packaging automation | MISSING | no CI/packaging automation feature |
| t44.11 | "there shall be no names which directly include names or acronyms which belong to ... distinct ... unless ... no other suitable name"; "using jev" | proposes naming rule with exception; passive detection | PRESENT-INFERRED (partial) | F-lint-15 lacks exception wording; no Jev detection |
| t44.12 | "head and tail are not meant to be used with multiedit ... loud and fast failure ... instructions for what the idea behind multiedit even is" | decides loud failure plus docs explaining purpose | PRESENT-INFERRED (failure); MISSING (why-doc) | FEATURES.md:294 F-multiedit-07 |
| t44.13a | "I'd like to know why we have a binary file ... why it was crashing ... not knowing how you fixed it" | asks for root cause and fix explanation | N/A (question) | |
| t44.13b | "policy of NOT writing any of the code ... figuring out how to get you to succeed ... is how we know what tools to build" | process context | N/A (belongs in CANON 1 background) | |
| t44.14 | "2nd PR thing might be specifically for the claude.ai/code environment" | open note on gh proxy note | N/A | |
| t44.15 | "stop hooks ... maybe it got installed as part of the component repo? it shouldn't have been" | flags hooks shipping in component repo | MISSING (no check that hooks are not bundled) | |
| t44.16 | "what do you mean 'the old name' ... 3 to 4 extra words ... high snr" | communication rule | N/A (in memory, not skill) | |
| t44.17-18 | unreadable | unknown | UNKNOWN | ask type 0 |
| t46 | "assistant<->user feedback dashboard ... definitions ... push all ... to the assistant" | new project idea (dashboard) | N/A (separate project) | |
| t48 | "if it doesn't work via artifacts ... androidhell.dev ... let's give it a try" | approves dashboard trial | N/A | |
| t52a | "the idea of arbitrarily capping a semantic log is FUCKING STUPID ... winnow ... littlewing" | rejects log caps; out of scope | PRESENT-STATED | FEATURES.md:388 F-out-10; wn-log-caps (CANON.md:64 says [inferred], should be stated) |
| t52b | "I'd like to see what you have in mind for the one grammar, but it sounds good" | conditional approval of one grammar pending write-up | CONDITIONAL-UNMET | spec.tdg:200 dc-grammar; CANON.md:29 adds "confidence 0-100", never in the proposal |
| t52c | "Yes, that's it ... extractive generators that generate human facing dcs from the IR" | approves walkthrough example; human docs generated from IR | PRESENT-STATED | F-gloss-03 |
| t52d | "taskdagger shouldn't need a context cache ... write the concept up in the wiki" | rejects context cache (YAGNI) | PRESENT-STATED | mission.tdg:60 |
| t52e | "kokoro or something" (TTS) ; "I'll merge them when I'm ready" | not taskdagger / logistics | N/A | |
| t54 | "run it headless on ahdev ... our own frontend ... full composability" | other project | N/A | |
| t56-66 | headless CLI, Playwright plus Jev fallback, no CastleHeck, new chat for ahdev | other projects | N/A | |

Counts (taskdagger rows only; N/A and unknown excluded): PRESENT-STATED 15, PRESENT-INFERRED 7, CONDITIONAL-UNMET 1, CONTRADICTED 4, MISSING 7 (one of them partial with a PRESENT-INFERRED half). N/A 22 rows, UNKNOWN 1 (t44.17-18).

## CONTRADICTED, with proposal
1. t44.2b why and URLs to builders vs F-workorder-11 (FEATURES.md:233). Render each cited node's why chain and cite URLs into the work order.
2. t44.1 Hy vs in-house left open vs dc-hy settled (spec.tdg:211). Reopen as a maybe; run the token comparison; ask type 0 whether the reader is a user choice.
3. t28d leaning toward dogfooding vs F-out-11 out (FEATURES.md:389). Put to type 0 with CANON Q11; at minimum retag as type 0's lean, not out.
4. t44.8 pluggable log destination vs F-out-12 flight recorder out (FEATURES.md:390). Ask whether taskdagger owns logging; if yes, add a pluggable log-sink feature.

## CONDITIONAL-UNMET, with proposal
1. t52b one grammar: write up dc-grammar for type 0 as asked (what it is, why each rule), drop "confidence 0-100" (never proposed; type 0 bans made-up confidence), and freeze only on his yes.

## MISSING, with proposal
1. t30c maybe/maybe-not stance with decide-when; nothing freezes on a maybe. Add to vocab and lint.
2. t44.3b walkthrough and scenario excerpts in work orders, prose or generated. Add a work-order section.
3. t28a when/where (and which) forms: record as an open question in CANON 7.
4. t30b define every term in questions to type 0: one line in the design-phase reference.
5. t44.9-10 plugin-copy and packaging policy (mirror automation): record in CANON 7 with type 0's words; decide before install.
6. t44.12 multiedit why-doc: add the purpose and "read whole" reasoning to the tools reference.
7. t44.15 hooks must not ship in the component repo: add a package check refusing hook configs.
Also retag as type 0's: ASD-STE100 (CANON.md:23), citation-regex verifier (F-cite-01; note regex became exact match, ask), gloss shape (F-gloss-01), wn-log-caps (CANON.md:64).

<!-- audit-part1-revisions.md -->
## Part 1: Taskdagger Revisions artifact

Source: claude.ai artifact "Taskdagger Revisions" (slug 04a9900e, 5 sections, owned by type 0). v3 = /home/claude/prototypes-scratchpad/taskdagger. Inventory rows RV-001..005 (design/inventory/claudeai.md:32-36) are all tagged "proposed", with no "(Joe)" marker, unlike CA rows. CANON.md tags dc-granularity "[inferred from the Revisions artifact]" (CANON section 2) and says CA rows without "(Joe)" are "assistant design Joe built on" (CANON section 1).

| # | Artifact rule (brief quote) | v3 location | Status | Tag in CANON / FEATURES |
|---|---|---|---|---|
| 1.1 | "design spec > fulfilled contracts > dag.json > implementations" | skill/SKILL.md:23; FEATURES F-docs-01 (RV-001) | CARRIED (dag.json renamed plan) | F-docs-01 "keep"; RV-001 "proposed", no Joe tag. MIS-TAGGED |
| 1.2 | "Implementations are proofs that contracts are satisfiable"; "waste product" | SKILL.md:28; design/mission.tdg:34 | CARRIED (condensed) | mission whys w-durable "[inferred from v2 skill text]" (CANON 4). MIS-TAGGED |
| 2.1 | "Granularity defaults to single-responsibility; merge only when the contract would be purely mechanical" | references/decomposition.md:59; spec.tdg dc-granularity (l.232-233); F-dag-12 | CARRIED | dc-granularity "[inferred]"; FEATURES decision 53 framed as Claude choosing RV "(newer)". MIS-TAGGED |
| 2.2 | Optimize "lifecycle cost across all projects", not build-time tokens | spec.tdg:232 (:over reason only) | CHANGED: survives as a rejected-option reason; no rule text in SKILL or references | inferred. MIS-TAGGED |
| 2.3 | "inability to write the contract is the design feedback" | design-phase.md:82-91 (hypergranular litmus, v2 origin) | CHANGED: split test exists, the diagnostic framing is absent | not traced to RV |
| 2.4 | Isolated subagent "cannot couple"; every contract a parallelism opportunity and cache entry | SKILL.md:65; mission.tdg:37 | CARRIED | mission w-isolation "[inferred]". MIS-TAGGED |
| 2.5 | Quality metric "health indicator", "no longer gates splits" | decomposition.md:59; src/taskdagger/plan_check.hy:136-137 (P210 warning) | CARRIED and enforced | inferred |
| 3.1 | "The default posture is to split" unless units are trivially obvious (only exception) | decomposition.md:59 ("nontrivial logic") | CHANGED: "trivially obvious" criteria (pass-through, no branching, constant) not spelled out | F-dag-12; RV-003 no Joe tag. MIS-TAGGED |
| 3.2 | Dense cut: "re-examine where you're cutting, not whether"; "find a narrower waist" | decomposition.md:59; v2-prose-trace V2-parallelism-10 | CARRIED | inferred |
| 3.3 | Leaf with quality_metric 0.0 "is not a problem" | none | MISSING: P210 still warns on single-function leaves | none |
| 3.4 | Six lifecycle-cost reasons (authoring, reuse, debuggability, replaceability, onboarding, structural quality) | none | MISSING (why-prose dropped) | none |
| 3.5 | Cache maturity: fine granularity justified "from the start" | none | MISSING | none |
| 3.6 | Target file chunks.md | v3 has no chunks.md; folded into decomposition.md | CHANGED (location) | n/a |
| 4.1 | Composability Requirements section after Testing Requirements | src/taskdagger/workorder.hy:17,259,338; spec.tdg:93; F-workorder-10 | CHANGED: placed before Testing Requirements (workorder.hy:17) | F-workorder-10 "new", RV-004 no Joe tag. MIS-TAGGED |
| 4.2 | "Composability is a structural requirement, not a style preference" (why paragraph) | none in work order | MISSING (bullets only) | n/a |
| 4.3 | Single responsibility, "requires 'and'" test | workorder.hy:24 | CARRIED (shortened, "and" test dropped) | as 4.1 |
| 4.4 | Independently testable, no DB or framework setup | workorder.hy:25 | CARRIED (shortened) | as 4.1 |
| 4.5 | Dependencies injected; enables stub-based parallel build | workorder.hy:26; dc-tier-direction | CARRIED | as 4.1 |
| 4.6 | State and computation separated; "one calls the other" | workorder.hy:27 | CARRIED (shortened) | as 4.1 |
| 4.7 | Extractable helpers, no parent scope or globals | workorder.hy:28 | CARRIED | as 4.1 |
| 4.8 | "The contract is the complexity budget" | workorder.hy:29 | CARRIED as text; nothing checks it | as 4.1 |
| 5.1 | Critical rule "Composability is structural, not cosmetic"; lists four properties; points to work order section | SKILL.md:65; F-docs-44 | CHANGED: rule rewritten around isolation; four properties, "not cosmetic" and pointer to the work order dropped | F-docs-44 "keep", RV-005 no Joe tag. MIS-TAGGED |

Count: 9 rows tagged inferred or untagged-proposed (1.1, 1.2, 2.1, 2.2, 2.4, 3.1, 4.1, 5.1, plus RV-002 behind 2.1 via decision 53). Every RV row should read Joe-stated.

## Gaps and proposals
- Tagging: mark RV-001..005 "(Joe)" in inventory/claudeai.md, retag dc-granularity, F-docs-01/44, F-dag-12, F-workorder-10 and decision 53 as Joe-stated in CANON and FEATURES.
- Lifecycle-cost rationale (2.2, 3.4, 3.5): add the six reasons as a why form in spec.tdg and one short paragraph in decomposition.md.
- Trivial-unit criteria (3.1): list pass-through, no-branch expression, constant in decomposition.md.
- Leaf warning (3.3): suppress P210 for single-task leaf chunks in plan_check.hy, with a fixture.
- Contract-as-diagnostic (2.3): add one line to decomposition.md: a contract that will not come out clean means split.
- Work order (4.1, 4.2): move Composability Requirements after Testing Requirements (renegotiate the section-order invariant) and add the one-line why.
- Critical rule (5.1): restore "not cosmetic", the four properties and the pointer in SKILL.md:65.
- Complexity budget (4.8): consider a review checklist item, since no code can check it.
- Side note: src/taskdagger/migrate.hy:96 computes quality_metric as a float ratio while v3 uses 0-100 integers; check against dc-grammar.

<!-- audit-full-5.md -->
## Part 3: claude.ai chats, October to December

Method: mcp__hearthbot__read_chat with find and cursors; only type 0's typed turns kept (many human turns are empty tool-approval turns). Rows already in parts 1, 2a, 2b and full-1 to full-4 are not repeated.

## Coverage
- "TypeSafe AI feature and contract granularity" (e04ddf5f, 2026-10-19): 35 turns, every page t0 to t34 read. Complete: yes. Typed type 0 turns: t0, t2, t7, t15, t17, t20, t26, t31, t33. Note: the "Taskdagger Revisions" artifact did NOT come from this chat; it was drafted in "Python LSP integration with Claude across platforms" (aad05add), t42 to t50. This chat holds the separate concurrent-session granularity proposal.
- "Tightening TaskDagger markdown files" (f3ee8090, 2026-11-01): 16 turns, every page read. Complete: yes. Typed turns: t0, t2, t4, t6, t10, t12, t14.
- "Python LSP integration with Claude across platforms" (aad05add, 2026-10-26 to 11-03, updated 12-23): 601 turns. Read t30 to t50 (the taskdagger discussion that produced the Revisions artifact), t75 to t85 and t596 to t600 (find hits for taskdagger). Complete: no; the rest is live-skills, docs and LSP work, and find shows no other taskdagger turns.
- "Improving AI concept and visualizer" (60b59fbb, 2026-10-15 to 10-17): 141 turns, Foveated Memory design that used taskdagger as its process. Read t40 to t51, t77 to t83, t114 to t140 via find hits. Complete: no (t0 to t39, t53 to t76, t84 to t113 unread; find for taskdagger, Hy, CHL, conflation shows nothing further). The Hy and "CHL conflation" rulings of 2026-10-17 are NOT in this chat; they live in the claude.ai taskdagger Project chats (CA rows), which read_chat cannot open.
- "Brave accessibility tree scanning" (1d5ff0be, 2026-11-28): t22 to t41 read (find hits). Complete for taskdagger content: yes.
- "Lhost and vibe coding" (baab047e, 2026-10-25): t14 to t15 read; only a search for prior chats. No ruling.
- "Belnap-logic neural computation notebook" (40a5da1c, 2026-12-17): t1 to t2; taskdagger named only in passing. No ruling.

Found but not read (outside Oct to Dec or not reachable): "Updating rosescythe with merged concepts" (37d037d1, 2026-08-29; CHL companion intent, cited in f3ee8090 t11); "Taskdagger improvement plans in repo" (561d4f6f, 2026-10-27) and "Spec linter for citation verification" are inside the claude.ai taskdagger Project, already covered as CA sources; "Verifying files for agent skill" (47f098b5, 2026-07-13); "Joe's neat idea" (efeee6eb, 2026-01-12).

## New rulings
| chat | date | quote (type 0, trimmed) | ruling | v3 status | v3 location |
|---|---|---|---|---|---|
| Python LSP | 2026-10-26 t40 | "if every function was single responsibility, couldn't all intra-module functions ... be contracts in themselves? ... give the task of writing each function to a separate, isolated subagent?" | Function-level contracts, each built by an isolated worker | PRESENT-INFERRED | spec.tdg:232 dc-granularity tagged "[inferred from the Revisions artifact]"; decomposition.md:59 |
| Python LSP | 2026-10-26 t42 | "rock solid clean code which is endlessly reusable and easily debuggable would more than offset the contract size, even if it were larger than the code output itself" | Contract larger than its implementation is still worth it; drop the cost gate | PRESENT-INFERRED | spec.tdg:232 :over cost-gated-splits (cites the artifact, not type 0) |
| Python LSP | 2026-10-26 t44 | "get the reasoning / intent in there too, not just the 'what' and 'how' but also the 'why' and 'what for', because those details are load bearing" | Every rule ships with its why and what-for; rationale is load-bearing | PRESENT-INFERRED (partly CONTRADICTED) | F-vocab-13 (sourced AG-165, CA-002); but Part 1 rows 2.2, 3.4, 4.2 show the Revisions why-prose was dropped from decomposition.md and workorder.hy |
| Python LSP | 2026-10-26 t30, t32 | "clean compartmentalization, planning, and abstraction" / "one shot doesn't compose well ... it's everything code shouldn't be" | taskdagger's purpose includes forcing composable, reusable code over one-shot code | PRESENT-INFERRED | mission.tdg ib-1 (written by Claude) |
| TypeSafe | 2026-10-19 t7 | "if two development sessions were working on a github repo at the same time ... C, D, and E would all land on disk intact ... a later session ... could reconnect the broken linkage" | Contract granularity policy for concurrent sessions: one purpose per contract, helpers as separate contracts, so a stomped merge leaves helpers intact and relinkable | MISSING | no concurrency, stomp or relink rule in FEATURES.md, spec.tdg, skill/; spec.tdg:228 only says contracts live in their own files |
| TypeSafe | 2026-10-19 t31 | "everything and anything which can possibly be modeled as procedural code being modeled as procedural code, with jev being used for inference style decisions at precisely defined junctions ... full inference only when it's absolutely necessary" | Execution prefers procedure, then Jev at defined junctions, then full inference | MISSING | no Jev or procedure-first tier in skill/references/workers.md or executor.md (may belong to delegation, not taskdagger; ask) |
| TypeSafe | 2026-10-19 t33 | "Proper delegation when done correctly greatly helps token burn, when done badly it makes it worse" | Delegate only where output dwarfs the answer; tight orders, budgets, cheapest capable model | PRESENT-INFERRED | workers.md:33 (pilot choice) covers model choice only |
| Tightening | 2026-11-01 t0 | "tighten up the markdown files so they're more focused and streamlined, without losing any important details ... don't neglect anything; be thorough" | Prose tightening must be lossless, with a trace | CONTRADICTED | v3 dropped 42 v2 prose rules and changed 62 (build/review/v2-prose-trace.md, per channel memory) |
| Tightening | 2026-11-01 t4 | "taskdagger is currently in the swords-sync-plugin repo" | Live source is the plugin repo; cbtdag is the dev repo | PRESENT-STATED | CANON 1 (Joe-stated that taskdagger lives there) |
| Tightening | 2026-11-01 t12 | "pissed off ... that thing got named 'chl companion' when it has little or nothing to do with chl and I have no idea what the fuck it actually is" | Drop the CHL name; the thing is a term index plus linter | PRESENT-STATED | CANON 4, CA-022 (replacement name inferred) |
| Tightening | 2026-11-01 t14 | "proposed unifying the dag, the design docs, and ... everything, really, into a single sexpr file" | One s-expression tree for spec, DAG and docs | PRESENT-STATED | dc-tree-normative, mission.tdg solution-shape |
| Improving AI | 2026-10-17 t134, t136 | "forbid floating point math ... 4 byte 8 byte ints instead of floats" / "the float math is simply because NNs were based on designs made by neuroscientists" | The no-floats rule was stated for neural-net and Foveated Memory engine math, not for taskdagger | PRESENT (correctly scoped, but check) | spec.tdg:201 bans floats in the grammar for a different reason (canonical identity); FEATURES.md:495 still types :confidence FLOAT[0,1] and FEATURES.md:542 quality_metric (float) |
| Improving AI | 2026-10-17 t49 | "save the subagent research for any situations where we run into challenges ... It'd be preemptive to run research without a target" | Research only when a challenge or decision point gives a target | MISSING (Foveated decision; also a taskdagger design-phase habit) | no research-policy rule in design-phase.md |
| Improving AI | 2026-10-17 t130 | "how many degrees of foveation ... If it's continuous I think that's a major flaw, it should be discrete steps" | Foveated Memory rule, not taskdagger | N/A | none |
| Brave | 2026-11-28 t22 to t28 | "plan it out via taskdagger" then "I just wanted to make this a simple fucking tasker based prototype ... I just want to see that the concept CAN work" | taskdagger planning scales to the stated goal; a proof of concept gets a proof-of-concept plan, not a production design | CONTRADICTED (tension) | skill/references/design-phase.md:9 "The suite is always full. There is no lightweight path." |

Counts (new rows): PRESENT-STATED 3, PRESENT-INFERRED 5, PRESENT (scoped) 1, CONTRADICTED 2 (one a tension), MISSING 3, N/A 1.

## Corrections to earlier parts
- CANON 1 says the Revisions artifact (and so dc-granularity) is "assistant design Joe built on". The chat shows the content is type 0's: t40 (function-level contracts, isolated workers), t42 (contract larger than code is fine), t44 (include the why). Claude wrote the text, type 0 set every rule. This confirms Part 1's MIS-TAGGED verdict with sources.
- The coordinator's assumption that the Revisions artifact came from the TypeSafe chat is wrong; it came from aad05add. The TypeSafe chat holds a different proposal (concurrent-session granularity), which v3 lacks.
- The no-floats convention traces to type 0's 2026-10-17 neural-net argument, confirming type 0's point that it was imported into taskdagger without its reason. v3's float ban rests on a separate, inferred reason (dc-grammar).

## CONTRADICTED, with proposals
1. Lossless prose: type 0 asked twice (2026-11-01, 2026-12-22) that prose tightening lose nothing. Proposal: make the v2 prose trace a checked artifact and restore the 42 missing rules before more code fixes.
2. "No lightweight path" vs proof-of-concept scoping: Proposal: add to design-phase.md that the suite's depth follows the stated goal (proof of concept, prototype, production), asked once up front; ask type 0 whether the full suite stays mandatory for a proof of concept.

## MISSING, with proposals
1. Concurrent-session granularity (2026-10-19): add a why form and a decomposition.md paragraph tagged type 0; add an advisory lint finding for contracts nothing calls (relink candidates), which also covers the leaf case.
2. Procedure, then Jev, then inference (2026-10-19): ask type 0 whether this belongs in taskdagger's worker tiers or only in the delegation rules.
3. Research only with a target (2026-10-17): one line in design-phase.md, tagged type 0.
4. Tag upgrades: dc-granularity, F-vocab-13 and the Revisions rows to Joe-stated, citing aad05add t40, t42, t44.

<!-- audit-full-6.md -->
## Part 4: Claude Code sessions October to December, and the claude.ai taskdagger Project

Method: list_sessions (mine, 100 rows, 2026-06-08 to 12-15; older pages are before October), get_session for repos, search_sessions for taskdagger/tritdagger/cbtdag/wash/Hy (it indexes only the Dec channel sessions, which are excluded as this build's own). claude.ai Project chats read with read_original_project_chat. Only type 0's typed turns kept. Rows already in parts 1, 2a, 2b, full-1 to full-5, or in design/inventory/claudeai.md (CA-001..025) with a correct tag, are not repeated.

## Coverage
Claude Code sessions, October to December (non-channel):
- "Repository review and issues" (session_01Mva76YNK9idR433cPUUwmq, Swordsman/cbtdag, 2026-12-15): 1 page, whole session, complete yes. 3 typed messages, all about codebase visualizers (codeviz). No taskdagger ruling.
- "Look" (session_012e5axJQxMfabYdTvuLDeKK, sync_swords_plugin, 2026-10-15): one turn, a repo and PR status check (PR #5 littlewing). Read its result event; 6 pages of non-user events skipped. No ruling. Complete for content: yes.
- "Littlewing uploads and storage" (session_013ezpsWi4jSfkyQzeS687YL, plugin/winnow/provider-api-library/anti_friction, 2026-10-13 to 11-01): 2 of many pages (2026-11-01 18:47 to 20:42). Complete: NO. Content read is winnow, DeepSeek, littlewing, naming (underscores over hyphens, drone-uav). No taskdagger ruling seen. Not paged further: about 880k tokens of transcript, almost all tool results, on other projects.
- Not read (titles and repos show no taskdagger link): "AI consciousness continuity preservation" (winnow + plugin, Oct 12), "Repository scout" (agent-web etc., Dec 1 to 10), "Cartographer specification review" (scratchpad, Nov 30), "Hmm" (Nov 7), the Nov bridge CLI sessions (desktop-vg07ci5-*, kimi-home x6, Castlecheck x2, Aperture, Basic setup check, unclear-task-request).
- Conclusion: no October to December Claude Code session other than this build's own was a taskdagger session. The October design work happened in the claude.ai Project chat below (its own session id session_012f3uUu2TNLrbe9nXTBZVaQ, a claude.ai chat, not claude.ai/code).

claude.ai Project "taskdagger" (claude_proj_011CgF3QELwtwbMQzwRhsPbB), 5 chats:
- "Spec linter for citation verification" (94999792, 2026-10-17 to 11-04): all 69 indices paged; every human turn read (t0, 2, 4, 6, 8, 10, 12, 14, 16, 18, 20, 22, 24, 26, 28, 30, 32, 34, 36, 38, 40, 44, 46, 48, 52, 54, 56, 58, 60, 62, 64, 66). Complete: yes, except t44 is cut by the tool after point 16 (points 17 and 18 unreadable here).
- "Taskdagger improvement plans in repo" (561d4f6f, 2026-11-01): 2 messages, complete.
- "Taskdagger motion graphics prompt" (121a8472, 2026-10-21): indices 1 to 5 read; index 0 not returned. Mostly complete.
- "Taskdagger motion graphics video" (da032625, 2026-10-21): indices 19 to 23 read (voice choice only); 0 to 18 not read: explainer video, F-out-34, no tool rulings expected.
- "Reconnecting Claude to androidhell.dev" (b7089a49, 2026-10-21): not read; server setup, not taskdagger.

## New rulings
| source | date | quote (type 0, trimmed) | ruling | v3 status | v3 location |
|---|---|---|---|---|---|
| Spec linter t44.1 | 2026-10-21 | "hy is a pure python dependency ... silly to reject it ... A better reason would be potentially token consumption ... we'd probably want to compare them ... I almost wanna say just make it an end-user choice" | Hy is fine as a dependency; compare token cost of Hy vs in-house form; translation between them welcome; leaning toward letting the end user choose | MISSING (choice and comparison); Hy itself PRESENT-STATED | spec.tdg:202-211 dc-hy picks Hy, in-house reader only as dual check; no token comparison, no user choice |
| Spec linter t52 | 2026-10-21 | answer to "Hy or the in-house reader?": "I'd like to see what you have in mind for the one grammar, but it sounds good" | The one-grammar proposal (no decimals, section numbers as strings) got a tentative yes, pending seeing it written up | MIS-TAGGED | CANON 2 dc-grammar "[inferred]"; inventory CA-019 records the "sounds good". Correction below |
| Spec linter t44.2 | 2026-10-21 | "including the 'why' and urls and such is actually quite likely to be a good idea, since otherwise the subagents could be lacking critical information that would end up being a make-or-break detail" | The IR carries why and source URLs, and that reaches the builders | CONTRADICTED (partial) | FEATURES.md:233 F-workorder-11 "citation only by default"; src/taskdagger/workorder.hy has no why section |
| Spec linter t44.2 | 2026-10-21 | "there's only one opportunity for essential details to be lost, and that's when the assistant is writing down the details into the IR" | The single loss point is authoring the IR; every later step is procedural | PRESENT-INFERRED | dc-tree-normative (CA-017/018); not quoted as type 0's reason |
| Spec linter t44.3 | 2026-10-21 | "they could be their own branch, which would allow for the walkthrough examples to be passed to the subagents when the tasks are assigned during build phase ... plain prose ... or generate ... or even just allow both" | Walkthroughs and scenarios go to workers with their tasks; prose or generated, both allowed | MISSING | workorder.hy carries no walkthrough or scenario excerpt; F-workorder-01 section list has none |
| Spec linter t44.3 | 2026-10-21 | "the fundamental core purpose is for agents and humans alike to get a sense of the relevant perspectives ... uncaught ambiguity ... verifies to the user that everything is in order" | Purpose of scenarios and walkthrough is shared perspective and catching ambiguity, for agents and humans | PRESENT-INFERRED | F-vocab-17, F-lint-19; purpose text not traced to type 0 |
| Spec linter t30-31 | 2026-10-17 | "maybe we should have maybe/maybe-not or something as well, for things we're considering or considering against but haven't decided on yet" | Undecided items are recordable as maybe / maybe-not, with what will decide them; nothing freezes on a maybe | MISSING | no stance, maybe or decide-when in FEATURES.md, spec.tdg or vocab (grep) |
| Spec linter t28 | 2026-10-17 | "should when/when-not and where/where-not be things too? or not? ... or is that going too far and/or yagni?" | Open question, not a ruling | PRESENT (as proposed) | CA-009 correctly tagged "Joe unsure" |
| Spec linter t28 | 2026-10-17 | "terse glosses with dynamic templates ... constrain the vocabulary ... Applying STE to the prose which gets generated from the gloss ... express the gloss using symbols or macros ... rather than just stuffing characters in strings" | Glosses are terse symbolic call forms with constrained vocabulary; STE applies to generated prose | PRESENT-INFERRED | spec.tdg:30 term gloss; CA-010 tagged "proposed", should read type 0's |
| Spec linter t6 | 2026-10-17 | "a well-defined spec format, maybe utilizing ASD-STE100 ... constrained vocabulary, constrained grammar, constrained schema ... linter to auto-validate ... citations could be functions ... glosser ... human readable format" | The spec format concept itself, STE included, is type 0's | MIS-TAGGED | CANON 1 and pa-ste say ASD-STE100 is "[inferred]"; it is type 0's (t6) |
| Spec linter t4 | 2026-10-17 | "check urls to verify that all citations were legitimate ... package a quote from every source cited ... download from the url and run the ... match" | Citation verification by fetch plus quote match is type 0's idea | PRESENT-INFERRED | F-cite-01 / CA-013 tagged "proposed", no type 0 marker |
| Spec linter t44.9-10 | 2026-10-21 | "two copies of the skill ... the plugin copy is the important one because it auto-syncs ... it's important that we establish a policy ... github automation that automatically pushes reflections of the project repos into the plugin repo ... skill buildstep packaging could be a github automation" | Needs a policy so one source feeds the plugin copy (mirror automation, with per-plugin build step); no manual dual copies | MISSING (open) | CANON 6 marks plugin install "undecided"; no sync policy |
| Spec linter t44.11 | 2026-10-21 | "there shall be no names which directly include names or acronyms which belong to components/concepts which are distinct from any subject-to-be-named, unless ... no other suitable name" ; enforcement maybe via Jev | Naming rule with stated exception; passive detection | PRESENT-INFERRED (partial) | spec.tdg:125 packager refuses reserved terms; CA-023 lint "proposed"; type 0's wording and exception not carried |
| Spec linter t44.12 | 2026-10-21 | "head and tail are not meant to be used with multiedit ... we need loud and fast failure ... if it's being used incorrectly it becomes worse than not using it at all" | multiedit output is read whole; misuse fails loudly, and the docs explain why | PRESENT-INFERRED | F-multiedit-07 (exit 141); tagged AG/CA, not type 0; the explanatory why is not in skill/references/tools.md |
| Spec linter t44.13 | 2026-10-21 | "I have a policy of NOT writing any of the code in any of these projects myself ... figuring out how to get you to succeed at building these tools is how we know what tools to build" | Context for every bug: all code is AI-written; failures are signals for what skills to build | N/A (process context; belongs in CANON 1 as background) | none |
| Spec linter t30, t44.16 | 2026-10-17, 10-21 | "I can't make a decision on ambiguously vaguely defined name drops" | Questions to type 0 define each term and pin down each thing they name | MISSING in skill prose | design-phase.md has no rule on how questions to type 0 are phrased (memory has the rule) |
| Spec linter t52 | 2026-10-21 | "full awareness in a single tool call assumes your context window is always going to be big enough ... compartmentalizing knowledge into ... expagents" then "taskdagger shouldn't need a context cache" | Already CA-020 / F-out-08 | dup | not re-added |
| Motion prompt t4 | 2026-10-21 | "this is going to be opus, so you don't need to tell yourself stuff you already know. also, this should be short and simple. you can leave all the obvious stuff implicit" | Briefs to a capable model state only what it cannot guess | MISSING (tension) | v3 work orders are full self-contained documents (F-workorder-01); no rule on omitting the obvious. Tension with 2026-08-30 "bake all relevant knowledge in" (full-4); reconcile as: everything task-specific, nothing generic |
| Improvement plans t0 | 2026-11-01 | "make sure those plans are in the repo for taskdagger" | The Revisions artifact belongs in the taskdagger repo | PRESENT (as source) | Part 1 covers its carry-over |
| Spec linter t8 | 2026-10-17 | "fold this concept into taskdagger; I've been meaning to replace the json dags with sexpr dags ... the spec is the build plan" | Already CA-001 (Joe) | dup | |
| Spec linter t24, t26, t40 | 2026-10-17 | why over what over how; "should what-not and how-not be recordable"; rename CHL "sure" | Already CA-002, CA-005, CA-022 | dup | |

Counts (new rows, dups excluded): PRESENT-STATED 0, PRESENT-INFERRED 6, MIS-TAGGED 2, PRESENT (as proposed or source) 2, CONTRADICTED 1 (partial), MISSING 6, N/A 1.

## Corrections to earlier parts and CANON
- dc-grammar (no floats): CANON 2 and 5 say "[inferred]" and the build later said its reason was canonical identity. The record shows the grammar was proposed by Claude on 2026-10-21 (chat 94999792 t53) for reader agreement: "Section numbers are always strings, like "1.10", so neither reader can turn 1.10 into 1.1", with "no decimals at all". Type 0 answered "I'd like to see what you have in mind ... but it sounds good". So: the no-decimals rule is a Claude proposal with a tentative yes, scoped to the Hy/in-house reader agreement, never written up for type 0 as asked. It is not type 0's neural-net no-float convention (full-5 Improving AI row), and it gives no ground for a confidence field.
- ASD-STE100 (pa-ste): type 0 named it (t6, 2026-10-17); CANON 1 tags it inferred.
- Hy: CANON is right that "Hy is ideal" is type 0's (t28, 2026-10-17), but on 2026-10-21 (t44.1) type 0 was "split", wanted a token comparison, and leaned toward an end-user choice. dc-hy is firmer than type 0 was.
- No October to December Claude Code session holds taskdagger rulings; the coordinator's expectation of October sessions is met by the claude.ai chat, not by claude.ai/code sessions.

## CONTRADICTED, with proposal
1. Work orders cite node ids only (F-workorder-11) while type 0 wants the why and source URLs to reach builders (t44.2). Proposal: render each cited node's why chain and cite URLs into the work order from the tree, keeping the node ids; matches the full-4 tension note.

## MISSING, with proposals
1. Maybe / maybe-not stance with decide-when; no freeze on a maybe: add to vocab and lint, tagged type 0 2026-10-17.
2. Walkthrough and scenario excerpts in work orders: add a section rendering the linked walkthrough and scenario nodes for the task, tagged type 0 2026-10-21.
3. Hy versus in-house: ask type 0 whether the reader stays a user choice; run the token comparison before settling dc-hy.
4. Plugin copy policy: put type 0's mirror-automation idea in CANON 7 as an open question with his words.
5. Term definition rule for questions to type 0: one line in design-phase.md.
6. Brief length: one line in the work-order guidance: carry everything task-specific, omit what a capable worker already knows; ask type 0 if this conflicts with self-contained work orders.

## Found but not read, and why
- "Littlewing uploads and storage": most pages unread (size, other projects).
- "AI consciousness continuity preservation", "Repository scout", "Cartographer specification review", "Hmm", Nov bridge sessions: titles and repos unrelated to taskdagger.
- claude.ai "Reconnecting Claude to androidhell.dev" and the first 19 messages of "Taskdagger motion graphics video": not taskdagger rulings.
- Spec linter t44 points 17 and 18: cut off by the tool; open the chat on claude.ai to read them.

<!-- audit-full-1.md -->
# Full-coverage session audit, part 1

## Coverage
- "TDAG/CBTDAG unified skill" (session_012EajqQsdgLS3cu6oedN3iL): 4 pages back to the start (has_more ended), plus a forward check from the newest page (empty). Date range read: 2026-07-06 01:16 to 01:17. Complete: yes, by the tool's paging. Only one typed type 0 message exists in that range. Note: the earlier part-2a rows dated 2026-08-02 ("skill in home/user is ephemeral", "stop after the dag is properly fixed up") did not appear when paging this session id from its newest page; those pages (first_id 778349a9...) may belong to another session. Their attribution to this session is unconfirmed; the rows themselves stand.
- "CBTdag skill setup" (session_014R7yh9joZqTRfuokcdor1m): 9 pages, 2026-07-12 04:11 to 23:25. Complete: no. Each page covers only 1 to 10 minutes because subagent tool results dominate; the session start was not reached. A compaction summary at 04:40 lists type 0's messages for the portion before it (back to a quota top-up), recovered below. Content is the prime-spine/USG build run with cbtdag; type 0 said prime-spine is outdated.

## New rulings
| session | date | quote (type 0) | ruling | v3 status | v3 location |
|---|---|---|---|---|---|
| unified | 2026-07-06 | "implement tdag and cbtdag as a single skill, in the agentskills style" | tdag and cbtdag merge into one skill in Agent Skills format (SKILL.md plus references) | PRESENT-INFERRED | skill/SKILL.md + skill/references/; tdag migration spec.tdg:109; CANON 1 flags tdag as "unconfirmed" predecessor, this message confirms tdag is part of the lineage (answers CANON open question 5) |
| setup | 2026-07-12 (pre-04:40, via compaction summary) | "don't fix stuff yourself, you'll nuke your quota. let the agents handle it ... let the black box be black." | Executor never fixes worker output itself; workers are black boxes | PRESENT-INFERRED | skill/references/workers.md:37 "Workers are black boxes. The executor does not micromanage, fix just this bit"; not tagged as type 0's |
| setup | 2026-07-12 (pre-04:40) | "subdivide its work into like 5 approximate steps of 20% ... and have it use atomic writes so that the work doesn't get lost if it gets interrupted mid-write" | Large worker tasks run in a few checkpointed steps (commit per step, tests green) with atomic file writes, so an interrupted worker loses little | MISSING | verification.md:44 only says resume from the transcript where work survived; no rule for step-wise worker checkpoints or atomic writes by workers (atomic appears only for multiedit, F-multiedit-01/06) |
| setup | 2026-07-12 | "how far along was it when it died ... complete loss, or partial?" | After a worker dies, assess partial progress before redoing | PRESENT-INFERRED | verification.md:41-46 (harness failure is not task failure; resume where work survived) |
| setup | 2026-07-12 04:48 | "don't get distracted by prime spine it's outdated" | Already in part 2a | n/a | duplicate, not re-added |

Counts (new rows): PRESENT-STATED 0, PRESENT-INFERRED 3, CONTRADICTED 0, MISSING 1.

Corrections to earlier rows: none proven wrong; the 2026-08-02 rows' session attribution is doubtful (see coverage).

## CONTRADICTED
None found.

## MISSING, with proposals
1. Worker checkpointing: add a rule to skill/references/workers.md and the work-order template: a worker splits a large task into about five steps, commits with tests green after each, and writes files atomically (write temp, then rename); tag Joe-stated 2026-07-12.
2. Tag upgrades: tag workers.md:37 black-box rule as Joe-stated (2026-07-12 "let the black box be black"); record in CANON 1 that tdag is part of the taskdagger lineage per type 0's 2026-07-06 request to merge tdag and cbtdag into one skill.
3. Coverage gap: the rest of "CBTdag skill setup" before 04:11 on 2026-07-12 is unread; a rerun should page with a script-side extractor or locate the earlier main-session compaction summary, which lists all type 0 messages.

<!-- audit-full-2.md -->
# Audit full 2: sessions "cbtdag skill packaging setup" and "cbtdag/dragonglass file organization"

## Coverage
- cbtdag skill packaging setup (session_01HSJcUDtsdd1pSsPbbj3D7u): 15 pages of user events (limit 100), 2026-08-02 02:07 to 15:09 UTC, paged to the start (last page has_more absent). Complete: yes.
- cbtdag/dragonglass file organization (session_01NcirfMeJKGbHdkegPdY4Us): 5 pages, 2026-08-02 01:23 to 01:55 UTC, to the start. Complete: yes. Only 6 typed messages; the two rulings in it (installed skill is ephemeral, repo counts; stop after the DAG so the build runs fresh) were already in part 2a under "unified" and are really from this session. Correction: part 2a's "unified" rows dated 2026-08-02 with those quotes belong to session_01NcirfMeJKGbHdkegPdY4Us. New: "the repo is the most up to date version, the skill you have is a bit outdated" (01:29), same ruling as repo-wins.

Rows already in part 2a (rename, base64, hazard off-source, finish line, audience split, wash copy, obfuscation, CONDEMNED) are not repeated.

## New rulings (packaging session unless noted)

| session | date (2026-08-02 UTC) | quote | ruling | v3 status | v3 location |
|---|---|---|---|---|---|
| packaging | 02:07 | "packaging should be as a zip with the extension renamed to .skill ... a .aimpack ... and a hardlink copy ... .aimpack.txt" | Skill ships as a .skill zip plus .aimpack plus hardlinked .aimpack.txt; design and dragonglass material excluded from the bundle | MISSING (skill bundle); suite only | F-package-01..05 name no format; F-gloss-06 covers the design suite aimpack only |
| packaging | 12:37, 12:43 | "why would you git ignore dist" / "release tag the .skill file sure but the aimpack no" | Commit the built .skill; aimpack outputs untracked; .skill may be a release asset | MISSING | no dist policy in CANON 6 or FEATURES |
| packaging | 03:02 | "this is a question for you to ask yourself, not the user ... Don't put the user through this iterative grind ... Grilling humans in this way is just obnoxious and rude" | The open "anything else?" sweep is a self-wash, never put to the user; bring the user only specific decisions | CONTRADICTED | skill/references/design-phase.md:112 tells the agent to ask type 0 that exact question and "Continue until type 0 says nothing remains" |
| packaging | 03:02 | "always take the form of: 'is there anything important/useful/noteworthy/etc we're forgetting/overlooking/etc?' ... NEVER 'where is the...' or 'find the...' ... MUST NOT IMPLY THE EXISTENCE OF RESULTS" | Wash question grammar: a question starting "is there anything", never a statement or a which/find form; slash groups of 2+ words ending in etc, no spaces around slashes, hyphens inside groups; ends "or anything like that"; forgetting/overlooking/etc mandatory | CONTRADICTED | src/taskdagger/wash.hy:94-101 IMPORTANCE pool: "What matters most", "Which point ... would cost the most", "Name the item", all imply results exist; no slash groups; F-wash-02 tagged AG/DS, not type 0 |
| packaging | 03:02 | "If the iterations don't dwindle ... within 2 or 3 turns, interject 'important/useful/etc'" | Importance qualifier is added only when yields stall, not on every pass | CONTRADICTED | F-wash-02 "importance ... on every pass"; wash.hy phrasing puts an IMPORTANCE line in every pass |
| packaging | 04:08 | "add ' (which hasn't already been surfaced)' ... don't include it during the first pass" | Not-yet-surfaced clarifier from pass 2 on, never pass 1 | MISSING | wash.hy FOCUS always includes "that you have not yet raised" |
| packaging | 03:23, 04:21 | "wash always be performed as the very final act of the phase ... must run clean before the next phase" / "configurable option which defaults to off for the workers, and on for the design phase" | Wash is each phase's final act and gates the next; per-phase config, worker default off | PRESENT-INFERRED | F-wash-13 (sourced SK-*, not tagged type 0) |
| packaging | 04:08 | "write a script which handles the termination decision for the agent ... slot A ... slot B ... slot C" | Termination is decided outside the washed agent; three slots | PRESENT-INFERRED; note later shelving | F-wash-14, wash.hy accept-output; part 2b row: machine shelved 2026-08-30 ("wash is a prompt now") |
| packaging | 04:35 | "12→9→7→7→5→5→3→1→1→3→2→12→8→2→0, the legit true empty is the only valid signal" | A wash ends only on a truly empty pass, never on a trend or window | CONTRADICTED | src/taskdagger/wash.hy:200-206 decide-state ends "dry" when fewer than 2 novel items in the last 12 (a trend), and one-shot mode ends after one pass |
| packaging | 09:48 | "we might want to bump it up to 2 consecutive empties" | Two consecutive empty passes close a cycle (implemented and kept in v2) | MISSING | no required-empty count in wash.hy or manifest settings |
| packaging | 09:48 | "expand, expand, expand the question set ... catch alls to catch anything not caught by the first layer ... up to 5 more layers" | Question widens as a cycle runs with layered catch-alls | PRESENT-INFERRED (partial) | wash.hy TAIL pool rotates one catch-all; no widening by pass |
| packaging | 04:31 | "anything over 20 passes should almost certainly be evaluated with skepticism ... no way to know how much stuff there is ... until you actually go and look" | No pass cap; past ~20 passes raise the slot A bar | MISSING | no skepticism threshold; F-wash-05 adds a token budget that ends a cycle (budget-exhausted), which this ruling argues against |
| packaging | 04:43 | "real stalls are when the agent ... puts [invalid stuff] in slot A ... or rephrasing of things already surfaced ... BOLD ITALICS PLUS CAPSLOCK ... past 10 turns or so" | Stall = unbalanced load or restatement; load-bearing instructions get emphasis after about 10 passes | PRESENT-INFERRED (restatement only) | F-wash-06 restatement; no unbalanced-load check, no emphasis |
| packaging | 05:11 | split into plain and "***LOUD***" segments, join with "***", pad so streams do not touch | Emphasis rendering rule (alternating segments) | MISSING | only relevant if emphasis returns |
| packaging | 04:18 | "Super formal and rigid phrasing sounds like it's coming from another AI, which AIs tend to disregard ... keep our conveyed intent preserved, while wrapping it in aesthetic and functional packaging" | Agent-facing prompts use human-sounding phrasing, not rigid formal text | CONTRADICTED (partial) | spec.tdg pa-ste (ASD-STE100 controlled English, inferred) applied to generated prose; wash.hy prompts are formal |
| packaging | 05:25 | "unsure should go in C not B, since C basically means ... should be resolved manually ... fresh agent ... smarter model ... human" | Unsure goes to slot C; C is the manual-review queue | PRESENT-INFERRED | wash.hy SLOT-RULES "C: something you could not settle"; aar.md:59 drain slot C |
| packaging | 05:25 | "wire ... api calls to inference to act as a 'ghost in the machine' ... or a post review analysis" | Idea: inference reviewer for odd cycles or post-wash review of C | MISSING (idea) | none |
| packaging | 06:14 | "it just needs to be separated into two files ... one for agents, one for humans ... explaining 'what you're actually doing and why it works' might improve performance ... omit 'and this is how you know when you're done' (todo: test)" | Agent wash doc explains mechanism, omits finish line; human doc separate; both claims marked to test | MISSING | v3 skill has no wash reference; aar.md:64,70 state the finish line |
| packaging | 06:20 | "grep isn't as powerful as a wash for searching text which is already in your context window" | Use a self-wash, not grep, to recover what is already in context | MISSING | none |
| packaging | 09:17 | "extract(both(predicate_important, stored.as_predicate.subvert())) ... 'forgotten/overlooked/etc' is our phrasing for 'not stored'" | Each pass targets important and not yet surfaced; termination is when that set empties | MISSING | no mechanism statement in v3 |
| dragonglass | 01:29 | "the repo is the most up to date version, the skill you have is a bit outdated" | Dev repo over installed skill | PRESENT-INFERRED | CANON 1 cbtdag "[inferred]" |

Counts (new rows): PRESENT-STATED 0, PRESENT-INFERRED 6, CONTRADICTED 5, MISSING 10.

## CONTRADICTED, with proposals
1. design-phase.md:112 grills type 0 with the open sweep question. Proposal: replace with "run a self-wash; bring type 0 only the specific decisions it surfaced", cite 2026-08-02 03:02.
2. wash.hy IMPORTANCE/ATTENTION/TAIL pools break the question grammar. Proposal: one base question "Is there anything we're forgetting/overlooking/etc, or anything like that?" with slash-group pools obeying type 0's grammar; add a lint test for it.
3. Importance qualifier on every pass (F-wash-02). Proposal: add it only after yields fail to shrink over 2 to 3 passes.
4. Trend/window termination and one-shot default (wash.hy:200-206). Proposal: terminate only on consecutive truly empty passes; first ask type 0 how this squares with the 2026-08-30 "wash is a prompt" shelving.
5. Formal STE phrasing for agent-facing prompts. Proposal: keep STE for human docs only; mark agent prompts as human-sounding per 04:18.

## MISSING, with proposals
1. Skill bundle format (.skill zip, .aimpack, .aimpack.txt hardlink, design excluded): add F-package row, tagged type 0.
2. dist policy (.skill committed, aimpack untracked, .skill as release asset): add to CANON 6.
3. Pass-1-free clarifier: drop "not yet raised" on pass 1.
4. Two consecutive empties: add wash.required_empty_passes default 2.
5. No cap, skepticism past ~20 passes; reconsider budget-exhausted as a terminal state.
6. Unbalanced-load detection and emphasis after ~10 passes (with the segment rendering rule).
7. Ghost-in-the-machine reviewer: record as an idea in FEATURES (status idea).
8. Agent wash doc (mechanism, no finish line) plus separate human doc.
9. Wash over grep for in-context recall: one line in SKILL.md.
10. Wash mechanism (important and not stored) in the agent doc.

<!-- audit-full-3.md -->
# Full-coverage session audit, part 3

Sessions on Swordsman/cbtdag. Only type 0's typed messages kept. Rows already in audit-part2-sessions-a.md / -b.md are not repeated.

## Coverage
- Review remaining work (session_01BmHYWdVeyUvZc2MvwQo3ey): 12 pages, 2026-08-30 09:33 to 16:55, from first message to last. Complete: yes.
- Hook hardlock investigation (session_01YHPE9nVtpP621ipG2FQeAW): 2 event pages plus the session's own full transcript file __SESSION_TRANSCRIPT.md (2263 lines, 86 USER turns) fetched from branch claude/hook-hardlock-investigation-qi501v of Swordsman/cbtdag, plus the 2026-09-06 tail (dead-branch file, repo wash run). Range 2026-09-01 to 09-06. Complete: yes (transcript is the session's own record; tail pages cover after it).
- Branch 24 review (session_01AevopqQ4Ppk5RTBQeeCZe9): 6 pages to the compaction summary that lists every earlier user message, 2026-09-06 06:40 to 09:04. Complete: yes (start covered via the compaction summary's verbatim message list).
- Session handoff setup (session_01ABsxXx6UxWDzABzBhXZynG): 5 pages to the compaction summary listing all 28 earlier user messages, 2026-09-08 (session start via summary) to 09:48. Complete: yes, same caveat.
Note: most of Branch 24 review and Session handoff setup is context-window / flight-recorder / winnow design, not taskdagger; rows below keep only what bears on taskdagger or its dev process.

## New rulings
| Session | Date | Quote (type 0, trimmed) | Ruling | v3 status | v3 location |
|---|---|---|---|---|---|
| Review remaining work | 2026-08-30 12:32 | "'never the agent that produced the decomposition' unless there only *is* one agent and no other is available ... safety theater is unsafe/harmful" | Independence rules (decomposer not judge, test author not implementer) allow the single-agent case; no absolutes that block work | MISSING | skill/references/verification.md:9-16 states no-peeking split with no single-agent fallback; v2 axiom test text not carried |
| Review remaining work | 2026-08-30 10:04 | "be concise, I don't need quotable noise" | Reports plain and dense, no quotable phrasing | PRESENT-INFERRED | spec.tdg pa-ste |
| Review remaining work | 2026-08-30 12:23 | "I can only see your output ... I can't see it unless you tell me" | Tool output is invisible to type 0; reports must state results in text | MISSING | no rule in skill/ |
| Hook hardlock | 2026-09-0x | "all code that isn't single use and/or ephemeral must be unit tested before any actual usage: run the unit test on purpose, don't be the unit test by accident" | Unit-test all non-ephemeral code before first use | PRESENT-INFERRED | verification.md:5 (tests ship with the task); not tagged type 0 |
| Hook hardlock | 2026-09-0x | "ALL failures and errors must be FULLY understood ... everything else gets paused ... with proof ... fix your brain ... PERSIST A GUARDRAIL TO THE DISK" | On any failure: stop, prove cause, fix, test fix, find the cognitive error, persist a guardrail | PRESENT-INFERRED (partial) | aar.md:23 (root cause is a hypothesis unless proven); no pause-on-failure or persist-guardrail rule |
| Hook hardlock | 2026-09-0x | "you tested the patient, not the population" (vaccine) | A vaccine guards the whole class (generic test), not the one instance | MISSING | regression tests per v2 bug exist (pa-cbtdag) but no class-level rule |
| Hook hardlock | 2026-09-0x | "when you're given stuff to add to your instructions, DO NOT EMBELLISH IT"; "just put it into the file, use my words" | Type 0's wording goes in verbatim; no extension | MISSING | CANON section 4 shows dictation fixes; no rule |
| Hook hardlock | 2026-09-0x | "don't write sexpr for decoration, it needs to be able to run and be fed through transformative code"; "we're gonna fucking ban json 200%" | S-expr is functional, machine-transformable; JSON to be eliminated, not merely dispreferred | CONTRADICTED (partial) | spec.tdg:221-224 dc-state-json chooses JSON state; skill/references/tools.md:141-149 multiedit edit takes JSON on stdin; legacy JSON bridge is fine (migration) |
| Hook hardlock | 2026-09-0x | "principles which apply to user facing output apply to *all* prose" | Prose rules govern every prose artifact, shipped docs included | PRESENT-INFERRED | pa-ste for generated prose; not tagged type 0 |
| Hook hardlock | 2026-09-0x | "grep and glob are exceptions to multiedit? they absolutely are NOT" | multiedit covers its operations for every file op, single file too | CONTRADICTED | skill/references/tools.md:141 "use it for changes to more than two files" |
| Hook hardlock | 2026-09-0x | "Clean up all emdashes, and add a rule: no emdashes. Also the phrasing is hella fucking verbose" | No em dashes; tight phrasing | PRESENT (unenforced, no tag) | grep finds no U+2014 in skill/, design/*.tdg, FEATURES.md; no lint rule bans them |
| Hook hardlock | 2026-09-0x | "NEVER START ANY RESPONSE WITH 'Fair.'"; "no frivolous/arbitrary nudges" | Agent voice rules | N/A to shipped skill (dev CLAUDE.md) | none |
| Hook hardlock | 2026-09-0x | "IT DOES NOT NEED TO BE A DAMN PARAGRAPH FOR EVERY BULLET ... ONLY THE SMALLEST AMOUNT OF CLARIFICATION ... APPLIES TO EVERYTHING, ALWAYS" | Minimal statement per rule, no restating | PRESENT-INFERRED | CANON section 4 dictation fix "concise, complete"; pa-ste |
| Hook hardlock | 2026-09-0x | "you are here to be intelligent ... NOT A FLOWCHART CALCULATOR ... NOT BLIND COMPLIANCE" (asked to be kept in his words) | Rules carry intent; agents apply intent, not letter | MISSING (prose) | no counterpart in skill/SKILL.md |
| Hook hardlock | 2026-09-0x | intent-driven orchestration: orchestrator makes no tool calls, states intent; subagent proposes plan; greenlight / reject / escalate; every action's reasoning recorded; "guaranteed net positive" | Type 0 wants it; rejected the "depends on failure rate" hedge | CONTRADICTED (status) | FEATURES.md:393 F-out-15 out "architecture-scale, undecided" |
| Hook hardlock | 2026-09-0x | "we have absolutely no CI here, at all" (not "abandon PR") | No CI apparatus; PRs still created | N/A to v3 | dev-repo |
| Hook hardlock | 2026-09-0x | "be damn sure you know how hooks work ... before you actually plug it in" | Hooks built and tested before wiring; never wired in the session that builds them | N/A (F-out-14 hook tests other project) | FEATURES F-out-14 |
| Branch 24 review | 2026-09-06 | "let's not do implementation this session ... file as considerations so they're recorded in case we hit compactions" | Record decisions to disk before acting, compaction-proof | PRESENT-INFERRED | handoff/AAR records |
| Branch 24 review | 2026-09-06 | "dynamic indexing of the agenda ... measure whatever signal the staleness carries intentionally, rather than via sloppy side effects" | Derived indexes over hand-maintained state; measure staleness on purpose | PRESENT-INFERRED | dc-prose-view, generated docs; F-out-01 agenda out |
| Session handoff setup | 2026-09-08 | "SOMEBODY needs to read a file to know whether it's okay to truncate ... it DOESN'T have to be the main thread" | Main thread never trims its own input; delegate reading and trimming | MISSING | no rule on head/tail or delegated reading in skill/ |
| Session handoff setup | 2026-09-08 | "writing multiple versions of the data is stupid, it should be one conceptual object which can be traversed" | One source, views derived on demand | PRESENT-STATED in spirit | dc-tree-normative, dc-prose-view (tagged inferred) |
| Session handoff setup | 2026-09-08 | "coordination should be in one place, not many" | Cross-session knowledge centralized (flight-recorder) | N/A (littlewing) | F-out-27 |

Counts (new rows): PRESENT-STATED 1, PRESENT-INFERRED 8, PRESENT untagged 1, CONTRADICTED 3, MISSING 6, N/A 4.

Correction to part 2b: its row "the skill fucking contradicts the repo" and the wash rows stand. Its multiedit-mandate MISSING row is now a CONTRADICTED row (tools.md:141 limits multiedit to more than two files).

## CONTRADICTED
1. multiedit scope: tools.md:141 says use it for more than two files. Type 0: it replaces Bash/Read/Edit for its operations, grep and glob included. Proposal: reword tools.md and SKILL.md to "use multiedit for every file read, write, move and search it implements", tagged type 0, 2026-08-30 and 2026-09-0x.
2. JSON: dc-state-json and multiedit's JSON stdin conflict with "ban json 200%". Proposal: ask type 0 whether state and multiedit input move to s-expr (the tree already has a reader and writer); keep JSON only in the legacy bridge.
3. Intent-driven orchestration marked out as "undecided" though type 0 argued for it as always net positive. Proposal: re-tag F-out-15 reason as "type 0 wants it; deferred for scope" or bring it in; ask type 0.

## MISSING
1. Single-agent fallback for independence rules. Proposal: add one line to verification.md and the decomposition reference: when no second agent is available, the same agent does both and says so.
2. Reports must state results in text (type 0 sees no tool output). Proposal: line in SKILL.md reporting section.
3. Vaccine is class-level, plus pause-on-failure and persist-guardrail. Proposal: add to aar.md and the renegotiation/errata flow, tagged type 0.
4. Do not embellish type 0's instructions; keep his words. Proposal: rule in SKILL.md intent section and a CANON note that dictation fixes need confirmation.
5. Intent-over-letter rule ("not a flowchart calculator"). Proposal: carry type 0's text into SKILL.md principles verbatim.
6. Main thread never trims its own input. Proposal: add to work-order / executor guidance: delegate reads of unknown-size material, never head/tail.

<!-- audit-full-4.md -->
# Audit part 4: sessions Project overview, Initial investigation, Current status review, Repository exploration

## Other candidate sessions
Paged list_sessions (mine=true) to the end: 2 pages, 2026-05-03 to 2026-12-15. Titles do not show repos, so repos were checked with get_session for titles that might hide taskdagger work.

| id | title | date | why relevant | read? |
|---|---|---|---|---|
| session_01VeCqR4ZYEV52wX7iQKiwpT | Repo file status | 2026-08-01 | Repo Swordsman/dragonglass. Ran the first cbtdag Phase 1 DAG assembly (dag.json, 31 work orders); the source of the Dragonglass AAR data | partly: 2 of the newest pages. Typed messages found were only "/cbtdag okay go for it" and "/cbtdag don't you have this?" (19:34 to 20:21). Older pages not read |
| session_01CrLueTTWTLEDNwcVHfDmVs | Chat session | 2026-08-02 to 08-07 | Repo Swordsman/dragonglass. Dragonglass build and transcript collection (35 subagent files); probably where the AAR corpus came from | not read |
| session_01DdYYsNLEvcFV1G1AfJZDt7 | Implement Constraint-Based Design for code sessions | 2026-06-07 | bridge (CLI) session. The title suggests an early contract-based design precursor; no repo recorded | not read |
| session_018Lz4fr1wJs2YBraYaqATBj | Debug DbC refactoring attempt on Lisp code | 2026-06-08 | bridge session; design by contract; weak link | not read |
Checked and not relevant: Skill name in repo and Skill name inquiry (a-skill-bbdbc-tool-batch, context-efficient-ops). No session title names tritdagger, tdag or taskdagger apart from the twelve already covered.

## Coverage
- Current status review (session_01XFHzn29cpNezPhUpuxLRBy, 2026-08-31 18:20 to 18:49): 4 pages back to the first message ("get a look at where we're currently at"). Complete: yes (one leftover page before the first message is preamble).
- Initial investigation (session_01PWiAx4HQ1L9HNc4VJMG7oR, 2026-09-01 12:15 to 14:01): 3 pages. The compaction summary lists every user message. Complete: yes.
- Repository exploration and assessment (session_01F57F9SNcp2v5fmURKzfRHU, 2026-08-30 20:47 to 08-31 18:18): 7 pages back to the 17:17 compaction, whose summary lists every user message from the start. Complete: yes, through the summary.
- Project overview (session_019ryiJX1XMzjZzqtgf9NoCy, 2026-09-06 13:31 to 22:10): 6 pages plus a tool result inside it that lists every user message's first 60 characters. Complete: yes. Every message is about littlewing or flight-recorder; none is about taskdagger.

## New rulings (none of these rows appear in parts 2a or 2b)
| session | date | quote (type 0) | ruling | v3 status | v3 location |
|---|---|---|---|---|---|
| Repo exploration | 2026-08-30 | "It exists for the purpose of minimizing tool calls to prevent token burn ... every tool call ... sends back THE ENTIRE CONTEXT WINDOW" | multiedit's main purpose is fewer tool calls, because burn is quadratic; Edit/Read coupling is secondary | PRESENT-INFERRED | skill/SKILL.md:63 "Batch tool calls. Every call resends the whole context"; executor.md:54; F-docs-47 (DS-141, not tagged type 0) |
| Repo exploration | 2026-08-31 | "write the full explanation as an optional explanatory document ... a more brief 'SHOULD do / SHOULD NOT do / WHY / proof (pointer)' ... inline the brief one into Claude.md" | Tool-call economics: a full reference doc with proof, plus a brief do/don't/why/receipts doc inlined where it can't be missed | MISSING | v3 has only the one-line SKILL.md:63 rule; no economics reference doc and no proof |
| Repo exploration | 2026-08-30 | "bake all relevant knowledge into it ... intents ..., targets (files and line numbers), justifications ... direct quotes ... paths/filenames/line-numbers ... so that the only file which needs to be read is the plan file itself" | A plan or handoff document must be fully self-contained, with intents, targets and verifiable quoted citations | PRESENT-INFERRED, with a tension | workers.md:21 says a worker gets the work order and nothing else; F-workorder-11 and decision 58 cite spec nodes "by node id only by default", which leaves the worker without the quoted text |
| Repo exploration | 2026-08-30 | "the most ideal setup would be ... agents ... declare sexpr in their message output and have a monitor daemon ... but that's its own project" | Tool calls declared as s-expressions with a monitor daemon belong to a separate project, not taskdagger | PRESENT (out) | not in v3; consistent with F-out-13 and F-out-20 |
| Repo exploration | 2026-08-31 | "look at multiedit itself ensure that it works properly and is usable; ... unit test it and provide examples ... in Claude.md" | multiedit needs usage examples where agents will see them | PRESENT-INFERRED | skill/references/tools.md:139-147 (examples) |
| Current status review | 2026-08-31 | "wouldn't it make the most sense to segment the contracts by functions/classes/modules/project/etc? all of those are effectively just abstractions, which is what contracts exist to represent" | Contracts are one object, applied at every abstraction level (function, class, module, project) | PRESENT-INFERRED | FEATURES.md:30 F-vocab-02, :34 F-vocab-06 (sourced DS-003/DS-007, not tagged type 0's idea) |
| Current status review | 2026-08-31 | "primarily bundle graph and dsm, possibly fhge as well, but bg > dsm > fhge if/where they conflict" | When drawing on RSOS theory, precedence is bundle-graph, then DSM, then FHGE | MISSING (provenance) | the bundle/row-variable signature (FEATURES.md:37, :502) traces to it, but no source note records the precedence |
| Current status review | 2026-08-31 | "skip 3 ..., 4 another time, skip 5 ..., 6 can wait" | Logistics: deferred to-consider items 3 to 6 for that session only | N/A | none |
| Initial investigation | 2026-09-01 | "a CLI ... database backend ... ingest the conversation logs ... search the git logs *and* the tool calls *and* the conversations" | session_history tool, which is dev-repo tooling and later became flight-recorder and littlewing | PRESENT (out) | F-out-07 |
| Project overview | 2026-09-06 | (all messages are about littlewing output formats and visualizers) | none for taskdagger | N/A | none |

Corrections to earlier parts: part 2b's "Repository exploration" row is right but incomplete. That session also holds the token-economics rulings above. Part 2b's "Initial investigation: only nudges" is confirmed; the substantive messages there were about the session_history tool.

Related inferred item (an assistant proposal, not a type 0 ruling): the 2026-08-31 handoff (agenda/to-consider/rsos-contract-hierarchy-handoff.md in cbtdag) proposed that fixtures alone and ratification alone are each insufficient to promote an observed contract. v3 F-contracts-24 says "either path suffices". Neither comes from type 0; list it as a question only.

Counts (new rows): PRESENT-STATED 0, PRESENT-INFERRED 4, PRESENT (out) 2, CONTRADICTED 0, MISSING 2, N/A 2.

## MISSING, with proposals
1. Tool-call economics reference: add skill/references/economics.md (the cost model and its proof, ported from cbtdag references/tool_call_economics.md) and a brief do/don't/why/receipts block in SKILL.md, tagged type 0 2026-08-31.
2. RSOS source precedence: record "bundle-graph > DSM > FHGE" as the ruling behind the signature/bundle vocabulary in CANON section 1, tagged type 0 2026-08-31.

## Tensions to check (not contradictions)
- Self-contained work orders against node-id-only citations (F-workorder-11). Proposal: the work order carries the quoted text of each cited node, rendered from the tree, plus the node id; cite the 2026-08-30 ruling.
- Tag type 0 as the source of F-vocab-02/06 (contracts at every level, 2026-08-31) and of SKILL.md:63 (the batching rule, 2026-08-30).

<!-- audit-full-7.md -->
## Part 2c: remaining July to September sessions

## Coverage
- "CBTdag skill setup" (session_014R7yh9joZqTRfuokcdor1m): 5 pages read from the newest (2026-07-12 23:25 back to 04:32). Complete: no. Did not get past 04:11. Each page of 100 events covers only 1 to 7 minutes, because subagent tool results and progress events fill it, and inline pages cost about 30k tokens each. Reaching the session start that way would take dozens of pages. Typed type 0 messages found from 04:32 to 04:56 are all prime-spine/USG demo, PR and "what is deferred" chat; the only one touching the tool is "don't get distracted by prime spine it's outdated" (already in full-1). No new rulings.
- "Implement Constraint-Based Design for code sessions" (session_01DdYYsNLEvcFV1G1AfJZDt7, 2026-06-07): newest page only (14:43 to 14:51). Typed messages are about a project named pisces ("keep working on pisces then", "for just mode 4"). Not about taskdagger on that page; older pages not read.
- "Debug DbC refactoring attempt on Lisp code" (2026-06-08), the two dragonglass sessions ("Repo file status" older pages, "Chat session" 2026-08-02 to 08-07): not read, for the same cost reason.

## New rulings
None found.

## Method proposal (so a rerun can finish)
Every oversized list_events result is saved to a file under /tmp/claude-tool-results/; /home/claude/tmp/ext/x.py extracts only typed messages from such a file. Inline (under-limit) pages cannot be redirected, so the cost lands in context. A rerun should either (a) use a worker per session with a budget of 40+ pages, or (b) read the repo side instead: prime-spine branch claude/cbtdag-skill-setup-vzacby (.cbtdag/ and design/) and dragonglass (dag.json, AAR), whose files record the decisions made in those sessions.

<!-- audit-part2-sessions-a.md -->
## Part 2a: cloud sessions (named taskdagger sessions)

Coverage: only type 0's typed messages (string content, not tool results) were kept. Sessions are very long; pages read newest-first:
- "cbtdag skill packaging setup" (session_01HSJcUDtsdd1pSsPbbj3D7u, 2026-08-02): 3 pages, the taskdagger-relevant core (rename, wash hazard, docs hosting).
- "TDAG/CBTDAG unified skill" (session_012EajqQsdgLS3cu6oedN3iL): 2 pages; only 2 typed messages found (about repo location); older pages unread.
- "CBTdag skill setup" (session_014R7yh9joZqTRfuokcdor1m, 2026-07-12): 2 pages; content is the prime-spine/USG build that used cbtdag, not taskdagger rulings.
- "cbtdag/dragonglass file organization" (session_01NcirfMeJKGbHdkegPdY4Us): first page only; no typed type 0 message in it.
Unread older pages may hold more rulings; treat this part as partial.

| session | date | quote (type 0) | ruling | v3 status | v3 location |
|---|---|---|---|---|---|
| packaging | 2026-08-02 | "taskdagger has been the name I've been intending to go with for a while now" / "let's rename it now" | Name is taskdagger; cbtdag names, env vars, runtime dir all renamed | PRESENT-INFERRED | v3 is named taskdagger, .taskdagger/, TASKDAGGER_WASH_DIR (F-wash-15); CANON does not record the rename as a ruling |
| packaging | 2026-08-02 | "agents can see right through base64 ... the base64 choice is as backwards as it gets" | Base64 does not hide anything from agents; never use it as obfuscation | MISSING | only F-package-03 (base64 check for non-text files); no rule against encoding as hiding |
| packaging | 2026-08-02 | "just don't pack the data hazard in with the skill, just have it only on the github like on a github pages page ... and don't keep it with the source" | Wash operator notes (stop criterion) live off-source, never shipped or in the repo working tree | CONTRADICTED | skill/references/aar.md:70 ships "A wash stops when a pass runs dry, never on a trend"; aar.md:64 same; spec.tdg:105 and mission.tdg:43 state "stop when the sweep runs dry" in shipped-adjacent tree |
| packaging | 2026-08-02 | (via agent finding) "knowing about the finish line inspired it to say 'aiming for empty'" | Washed agent must never learn the termination criterion | PRESENT-INFERRED but violated | F-wash-09 "Termination criterion never shown to washed agent" (sourced AG-028, not tagged Joe); contradicted by aar.md text above |
| packaging | 2026-08-02 | "human oriented stuff in a simple readme.md, agent oriented stuff in an llms.txt ... human eyes only in a concise pdf" | Split docs by audience; agent docs separate from human/operator docs | MISSING | no audience split in skill/; F-wash-17 "Agents do not fetch operator docs unless a human asks" covers part |
| packaging | 2026-08-02 | "the washing skill actually came out better than the main one ... make a copy ... decoupled from cbtdag and taskdagger so it can be used generically. I don't wanna change anything about the wash in this repo (it's great as it is)" | v2 wash is the quality bar; keep it unchanged in taskdagger; generic copy is a separate skill | CONTRADICTED (partly) | v3 skill/references has no wash reference at all (no wash.md, no washing_machine); channel memory notes wash prose to restore; generic copy exists separately (context-window-washing skill) and is correctly not in v3 |
| packaging | 2026-08-02 | "if it's in github pages we could also hide it behind javascript ... obfuscator" (and long reply on AI web access) | Off-repo hosted, obfuscated operator page is acceptable; AI scraping is weak in practice | MISSING (out of scope for v3 code) | no hosting decision in CANON section 6 |
| packaging | 2026-08-02 | "full text version ... with ___CONDEMNED___ just before the extension" | Naming convention for files kept briefly then removed | MISSING (logistics-adjacent) | n/a |
| unified | 2026-08-02 | "the skill in home/user is ephemeral, the repo is the one we build the skill from, so that's the one that counts" | Source of truth is the cbtdag repo, not an installed copy | PRESENT-INFERRED | CANON 1: cbtdag "main feature source [inferred: canonical v2]"; CANON also treats swords-sync skill as live code |
| unified | 2026-08-02 | "stop after the dag is properly fixed up and prepared so I can run the build in a fresh session without dragging old context in" | Plan and build run in separate fresh sessions; plan must be self-contained | PRESENT-INFERRED | work orders and handoff (skill/references/handoff.md); not tagged as type 0's |
| setup | 2026-07-12 | "don't get distracted by prime spine it's outdated" | prime-spine is not a source | PRESENT (not used) | not in CANON 1 sources |

### CONTRADICTED and MISSING, with proposals
1. CONTRADICTED: wash stop criterion is written in shipped prose (skill/references/aar.md:64, :70) and in the tree (spec.tdg:105, mission.tdg:43). Proposal: strip the criterion from every agent-readable file, reword f-early-stop to "do not stop on a trend" with no stated finish line, add a lint check banning criterion phrases in skill/ and design/, tag F-wash-09 as type 0's ruling (2026-08-02).
2. CONTRADICTED: v2 wash, which type 0 called better than the main skill and said not to change, is absent from v3's skill references. Proposal: port v2 wash.md and washing_machine.py behaviour into v3 verbatim in substance, minus the hazard, and trace it rule by rule.
3. MISSING: operator notes hosting. Proposal: record in CANON 6 that operator notes live only on an off-source page (gh-pages of the dev repo), never in the bundle or working tree.
4. MISSING: "base64 does not hide from agents". Proposal: add a how-not form (hn-encode-to-hide) tagged type 0.
5. MISSING: audience split (README for humans, llms.md for agents, operator-only doc off-source). Proposal: add as a docs decision or ask type 0 if it should apply to v3.
6. MISSING ruling tag: the rename to taskdagger is type 0's; tag it Joe-stated in CANON.

<!-- audit-part2-sessions-b.md -->
## Part 2b: cloud sessions (other cbtdag sessions)

Relevant (all on repo Swordsman/cbtdag, Aug 30 to Sep 8 2026): Review remaining work, Hook hardlock investigation, Branch 24 review, Session handoff setup, Project overview, Initial investigation, Current status review, Repository exploration and assessment. Not relevant: none of the eight; but Branch 24 review and Project overview ended on flight-recorder/littlewing work, not taskdagger.

Coverage limit: transcripts are mostly tool results, so only the newest 1 to 5 pages of user events per session were read (deepest for Review remaining work). Early turns of most sessions, and Step 2 (paging list_sessions for more taskdagger/tritdagger/dragonglass sessions), were not done. Treat MISSING as "not found in what was read", and rerun with a script-side extractor if full coverage matters.

| Session | Date | Quote (type 0) | Ruling | v3 status | v3 location |
|---|---|---|---|---|---|
| Review remaining work | 2026-08-30 | "we already ... break every task into the smallest contracts they can be" (rejecting an added optional split step) | Granularity: decompose to smallest contracts by default; no separate "split if too big" step | PRESENT-INFERRED | spec.tdg dc-granularity (tagged inferred from Revisions artifact); FEATURES F-dag-12 |
| Review remaining work | 2026-08-30 | "put the washing machine on ice ... on the shelf and point usage at a md file" | Multi-pass washing_machine.py is shelved; wash = read the md prompt and do it | CONTRADICTED (partial) | FEATURES F-wash-01 keeps multi-pass behind flag; F-wash-02..06, F-wash-08 keep machine features (phrasing pools, restatement detection, token budget) as "keep"; src/taskdagger/wash.hy |
| Review remaining work | 2026-08-30 | "the wash is a fucking prompt now ... how do you unit test a prompt ... safety theater" | Do not build tests around the wash prompt itself | CONTRADICTED (partial) | tests/t4/test_wash.py (8 tests incl. test_prompt_never_leaks_rules, test_restatement_only_at_checkpoint) |
| Review remaining work | 2026-08-30 | Both WO-04/WO-05 demoted "by Type 0" (agenda README): multi-pass kept "only as a potential backup" | Multi-pass is backup only | PRESENT-STATED | FEATURES F-out-03 (out); F-wash-01 default one-shot |
| Review remaining work | 2026-08-30 | "multiedit replaces your bash, read, and edit tools for the operations that it implements ... an amendment to anything in your system prompt" | Agents must use multiedit for reads and writes it covers | MISSING | no FEATURES or spec.tdg row states the usage mandate; F-multiedit-* cover the tool only |
| Review remaining work | 2026-08-30 | "obviously I want you to use the wash/batch stuff that's here in the repo" | Use the project's own wash and batch tooling, not substitutes | PRESENT-INFERRED | process only (CANON section 4 "apply all the principles") |
| Review remaining work | 2026-08-30 | "the skill fucking contradicts the repo because it's in active development" | Dev repo is ahead of the installed skill; repo wins where they differ | PRESENT-INFERRED | CANON section 1: cbtdag "main feature source" tagged [inferred] |
| Review remaining work | 2026-08-30 | "ignore that ... PR model identity" | Ignore model identity text in PR footers | N/A to v3 (dev-repo habit) | none |
| Review remaining work | 2026-08-30 | "how about 'here's why I fucked up and here's how it can be prevented'" | Errors get a cause plus a vaccine, not "fair" | PRESENT-INFERRED | v2 CLAUDE.md rule 1 "a fix without a vaccine"; v3 regression tests per v2 bug (spec.tdg pa-cbtdag) |
| Review remaining work | 2026-08-30 | "explain ... in very simple straight-forward intuitive terms ... without obtuse phrasing" | Plain language in reports | PRESENT-INFERRED | spec.tdg pa-ste (STE rules, tagged inferred) |
| Hook hardlock investigation | 2026-09-06 | "there was far too much chaos in this branch ... I do want to use it as a reference" | Dead branch kept as reference, not merged | N/A to v3 | none (logistics) |
| Hook hardlock investigation | 2026-09-06 | "there's a version of wash here in the repo, run that" | Wash at session end from repo wash.md | PRESENT-STATED | F-wash-13 (phase-end washes) |
| Session handoff setup | 2026-09-08 | "it bootstraps the next session and tells it what we know it'll need, and includes pointers to anything it might want" | Handoff docs must give priorities, a complete accounting, and pointers for further discovery | PRESENT-INFERRED (thin) | FEATURES F-docs-35 "Session handoff conventions" (no content on pointers or priorities) |
| Session handoff setup | 2026-09-08 | "deepseek handles typo fixing ... anything less than inference is a waste" | Typo fixing by inference, not rules | N/A (context-window/littlewing design, not taskdagger) | none |
| Session handoff setup | 2026-09-08 | "annotation becomes a third party ... narrating, not participating" | Annotations are a narrator voice | N/A (context-window design) | none |
| Repository exploration | 2026-08-31 | "look at multiedit itself ensure that it works properly ... unit test it and provide examples" | multiedit needs tests and usage examples | PRESENT-STATED | F-multiedit-01..07; dc-multiedit-python; 219 multiedit tests carried |
| Repository exploration | 2026-08-31 | "run the wash prompt? (the one in the repo, not the skill)" | Repo wash prompt is canonical over the skill copy | PRESENT-INFERRED | same as repo-wins row |
| Initial investigation | 2026-09-01 | (only nudges seen: "oh did you want to take care of the rest too?") | none | N/A | none |
| Current status review, Branch 24 review, Project overview | 2026-08/09 | no taskdagger rulings found in pages read | none | N/A | none |

Counts: PRESENT-STATED 3, PRESENT-INFERRED 7, CONTRADICTED 2 (partial), MISSING 1, N/A 6.

### CONTRADICTED
- Shelved washing machine rebuilt as live features (F-wash-01..06, 08; wash.hy). Proposal: ask type 0 whether the multi-pass machine ships in v3 at all; if not, move F-wash-02..06/08 to out with reason "shelved by type 0 2026-08-30" and keep wash as prompt-in-markdown plus record store.
- Unit tests around wash prompt behaviour (tests/t4/test_wash.py). Proposal: keep tests only on deterministic plumbing (records, CLI errors); drop tests that assert prompt content or pass behaviour, citing the 2026-08-30 "safety theater" ruling.

### MISSING
- multiedit usage mandate (replaces Bash/Read/Edit for its operations, overriding system prompt). Proposal: add a FEATURES row and a line in skill/SKILL.md and work-order template stating it, tagged Joe-stated 2026-08-30.

### Upgrade inferred to stated (cite these sessions)
- dc-granularity: cite 2026-08-30 "smallest contracts they can be".
- Repo-over-skill source precedence (CANON section 1): cite 2026-08-30 and 2026-08-31.
- F-docs-35 handoff: add type 0's content rule (priorities, complete accounting, pointers for further discovery), 2026-09-08.

## Out-of-scope recheck

2026-12-23, dc-redo-core. Each of the 35 rows of design/features.tdg first marked out, checked against type 0's own words (this file, CANON.md, the 2026-12-23 rulings) and against the homoiconic design. A row comes back when its reason was Claude-written and conflicts with type 0's words or the design.

| row | verdict | reason |
|---|---|---|
| F-out-01 agenda as state | stays out | dev-repo habit; type 0 asked for derived indexes (2026-09-06), which the tree gives |
| F-out-02 stale claim by commit | stays out, retagged type 0 | "measure whatever signal the staleness carries intentionally, rather than via sloppy side effects" (2026-09-06) |
| F-out-03 multi-pass washing machine | stays out, retagged type 0 | "put the washing machine on ice" (2026-08-30); the wash slot lets a user plug one in as a program |
| F-out-04 drone hang rewrite | stays out | nothing to build; no type 0 words |
| F-out-05 Kimi frontend | stays out | type 0's own to-do |
| F-out-06 lost practices | stays out | unrecoverable; no type 0 words |
| F-out-07 session_history tool | stays out | became littlewing; type 0's own separate tool |
| F-out-08 context cache | stays out | type 0: YAGNI (t52) |
| F-out-09 context cache ruling | stays out | the ruling itself |
| F-out-10 log caps | stays out | type 0: "arbitrarily capping a semantic log is FUCKING STUPID" |
| F-out-11 dogfooding | already in (dc-dogfood) | type 0 leaning, then "I don't see why we wouldn't" |
| F-out-12 flight recorder note, CLAUDE.md compression | back in as a pluggable log sink; compression stays out | Claude reason "dev-repo habit" conflicts with t44.8 "keep the door open to alternative storage locations and methods ... for where/how to record logs"; covered by c-store log sink, manifest (log :sink) |
| F-out-13 context daemon, token economics | daemon stays out; economics reference back in as F-docs-48 | type 0 asked for the tool-call economics doc in taskdagger (2026-08-31); the daemon is levity, winnow, littlewing |
| F-out-14 hook safety tests | stays out | other project; type 0 also said hooks must not ship in the component repo |
| F-out-15 intent-driven orchestration | back in | Claude reason "undecided" conflicts with type 0 calling it "guaranteed net positive" and rejecting the hedge (2026-09); covered by d-executor |
| F-out-16 stale cbtdag fixes, EBC seed | stays out | type 0's decision, not a feature |
| F-out-17 repo-state convention skill | stays out | another skill |
| F-out-18 spectral clustering | stays out | no type 0 words; dc-seams gives the light advisory pass |
| F-out-19 JSON vs s-expr experiment | stays out, retagged type 0 | superseded: "we're gonna fucking ban json 200%" |
| F-out-20 executable DAGs, macros, runnable predicates | back in | cut by the Claude never-eval rule, which type 0 reversed: "IT FUCKING CUT MACROS?!" (09:43), "executable data + macros was the foundation" (09:48); covered by c-base, c-expand |
| F-out-21 terser shorthand | back in as project macros | Claude reason "closed vocab first" conflicts with the homoiconic design; project macros are the shorthand; which shorthands ship in the base language stays open (oq-shorthand) |
| F-out-22 wash phase 0 via companion | stays out | companion folded into the tree; a user may slot such a wash |
| F-out-23 universal library / EBC seed | stays out | belongs to the seed project |
| F-out-24 interactive blueprint, MCP, websocket | stays out | no type 0 words for it; xn-blueprint-ui waits for type 0; nothing in the rulings conflicts |
| F-out-25 task selection strategies | stays out | no type 0 words; readiness order covers it; nothing conflicts |
| F-out-26 per-file scheduler scripts | stays out | host-specific v1.1 tooling |
| F-out-27 littlewing hook, handoff indexing | stays out | littlewing and winnow; type 0: "coordination should be in one place" |
| F-out-28 cross-language replay via universal IR | stays out | USG project |
| F-out-29 Dragonglass analytical layer | stays out | never packaged |
| F-out-30 nestsplit | stays out | separate tool |
| F-out-31 Claude Code invocation patterns doc | stays out | covered by work orders |
| F-out-32 grokdagger, visual briefs | stays out | separate ideas |
| F-out-33 wash experiments on cheap endpoints | stays out | experiment; the wash slot makes it possible without a feature |
| F-out-34 explainer video | stays out | separate deliverable |
| F-out-35 Hy as implementation language | back in | Claude reason "build decision, not a feature" no longer holds: Hy reads, macro-expands and evaluates the tree, a capability (c-base, c-expand) |

Also changed out by the wash slot (not out rows before): F-wash-05 token budget and F-wash-06 restatement detection go out as shelved washing-machine features (type 0, 2026-08-30 and 2026-08-02 04:31); a program slot can supply either.

### Never-eval sweep (dc-redo-core)

Rewritten or removed: spec.tdg hn-eval (now hn-inert-specs), xn-exec-dags (removed), dc-hy :why, dc-vocab-data, dc-grammar :why, dc-one-json-encoding, pa-tritdagger :use, term vocabulary, wt-read, wt-vocab, wt-cite; mission.tdg non-goal "Executable specs" and solution shape; features.tdg F-vocab-16, F-out-20, F-out-21, F-out-35; vocab/core.tdg header ("Closed ... a suite cannot add or change forms"); contracts c-reader ("read-text never evaluates anything"), c-hyreader ("read-hy never compiles or evaluates"), c-vocab :covers (F-vocab-16 moved to c-base); README vocab row.
Left as history (source records, not normative): design/inventory/claudeai.md CA-011, design/inventory/history.md tritdagger non-evaluating parser.
Left for builders (skill docs are d-* unit artifacts, tools.md is generated): skill/references/tools.md (schema-export "JSON Schema", --json row, multiedit JSON example), skill/references/executor.md (Evidence JSON, status --json), skill/references/handoff.md (state.json). No skill doc states never-eval.
