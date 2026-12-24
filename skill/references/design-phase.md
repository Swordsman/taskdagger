# Design phase

Load this when no design suite exists, when a suite is incomplete, or when type 0 arrives with a spec already written. Type 1 runs this phase in conversation with type 0. For breaking large contracts down, also load `references/decomposition.md`. For existing code, load `references/brownfield.md` instead of the Elicitation section.

The suite is mandatory. Never start contracts or a plan on an absent, incomplete or failing suite. An hour of design saves weeks of rework.

## Suite contents

The suite always has every part.

| Part | File | Role |
|---|---|---|
| Mission | `design/mission.tdg` | The why layer. Normative. Outranks everything. |
| Spec | `design/spec.tdg`, `design/macros.tdg` and `design/modules/*.tdg` | The what and how: terms, capabilities, approaches, exclusions, decisions, and contract source as project macros and their calls. Normative. |
| Scenarios | `design/scenarios.tdg` | Concrete situations that exercise the spec. Written independently. Non-normative. |
| Walkthrough | `design/walkthrough.tdg` | One end-to-end pass through the system. Written independently. Non-normative. |
| Expansion | the expansion dir, default `design/expanded/` | Contracts, stubs and work orders compiled from the tree by `taskdagger expand`. Never edited by hand; lint fails on a hand edit (L601). |
| Generated docs | `design/docs/`, the root's docs view | Human-facing prose generated from the tree by `taskdagger expand` or `taskdagger render-views`. Never edited by hand; lint fails on a hand edit (L601). |
| Package | one aimpack file | The suite packed as one MIME text for transfer to another agent or machine. |

Mission and spec together are the tree. Scenarios and the walkthrough check it and add nothing. Lint checks that they cover the spec.

Start a new suite with `taskdagger scaffold BRIEF DIR`. BRIEF is a .tdg file holding one `intent-brief` form:

```lisp
(intent-brief ib1 :thesis "A tiny calculator library." :problem "People need to add numbers."
  :solution-shape "One module that adds." :success-criteria ("add of 1 and 2 is 3")
  :non-goals ("Multiplication"))
```

`:thesis`, `:problem`, `:solution-shape` and `:success-criteria` (a list of strings) are required; `:non-goals` is optional. DIR must be absent or empty. The scaffold writes `design/suite.tdg`, `design/mission.tdg` (the brief, one why per success criterion, one why-not per non-goal or a stub), `design/spec.tdg` (phases, draft term, prior art, convention and decision, an open question) and `design/scenarios.tdg` (one stub scenario per kind). The suite root also declares the docs view, generated under `design/docs/`, which the scaffold renders. The open question `oq-drafts` lists every generated draft node: rewrite or remove each before freezing. Commands run from DIR, the project directory: without `--suite`, the root is `design/suite.tdg` when it exists, else `./suite.tdg`, and path arguments resolve against the working directory. The scaffold writes no convention stub, because it cannot invent a convention whose why traces to type 0 or a real project need. `taskdagger lint` on a fresh scaffold reports zero errors and one warning per success criterion, L206 (no what serves this why), until a what serves each why. It also reports L512 until a traced convention is adopted.

- Suite size is a different axis from the operating modes (spec-only, validated, enforced): the modes govern how strictly assembly is enforced and have nothing to do with how many documents the suite holds. No mode and no manifest key shrinks the suite, and that is deliberate.
- Write the suite in order: each document is constrained by the ones before it, so a later document never introduces what an earlier one lacks.
- The spec carries key terms first, then normative dependencies, prior art, architecture, per-component mechanism, operations, protocols, schemas, config defaults, versions, conventions, IS and IS NOT, phases and open questions.
- Specify every mechanism precisely enough that two independent implementers build compatible systems.
- Define every term before use and use it consistently.
- Write scenarios for common, failure, novel, performance, self-modification and unanticipated cases, each with a step trace.
- Write each scenario as a concrete narrative (you type this, this happens, then this) that traces a real situation step by step through the architecture, and make each one show something the alternatives cannot handle.
- Write the walkthrough as a full-depth, plain-language parallel blueprint, with the reasoning and the provenance of each decision.
- If the walkthrough cannot explain something clearly, the spec may be wrong: flag it rather than smoothing it over.
- The walkthrough defines jargon inline, uses analogies and targets a programmer outside the domain.
- Package the suite as one aimpack named PROJECT_vX.Y.Z.aimpack.txt, the same version in every filename; bump minor for fixes and additions, major for architectural changes.
- Suite versioning is scoped to the project's own design suite and nothing else. It is unrelated to how taskdagger itself is packaged, which uses content identity (an unchanged tree rebuilds byte-identical, with no version number); do not conflate the two or route suite versions through taskdagger's packager.
- One root only: the suite has one root form and everything is reached from it.
- State each dependency edge once, in the ordering.
- Glosses follow the fixed verb grammar; an ungrammatical gloss is a signal about the claim.
- Every suite part is present, but its depth scales to the stated goal: a proof of concept gets a proof-of-concept plan, not a production design.

## Elicitation

Ask type 0 to describe the project. Accept any level of detail: a paragraph, a vague idea, a full spec. Refine vague input; never refuse it.

Jargon calibration. Engage at the level type 0 is comfortable with. Presenting a choice in jargon type 0 does not speak is not an honest choice: it biases the answer toward whatever sounds better. A developer gets "do you want a cache between the API and the database?" Someone else gets the same decision as what the system does, what the problem is, what the change would do and what it costs, with each term defined where it appears. The goal is informed consent, not its appearance.

The sourcing conversation. Once the project is in hand, ask which sources are allowed: package registries, public repositories, type 0's own earlier projects, web search for prior art, or nothing at all. The answer may be mixed, such as "packages for utilities, the core from scratch". Record the answer as a project setting. It governs component choices and where decomposition may stop.

Prior-art search. When type 0 allows it, search for prior art as each component is identified, not in one batch at the end. A package or repository with a clear interface is already a contract. Type 0's approval of a match makes it terminal in decomposition.

- When type 0 is unavailable or indifferent, the manifest's design.sources is the sourcing fallback; interpret it in context.
- Define every term and pin down every thing you name in a question to type 0.
- Research only when a challenge or decision point gives it a target.

## Mission

The mission holds the why layer. It contains:

- An intent brief: thesis, problem, solution shape, success criteria, non-goals, open questions.
- Whys: the reasons the project exists and the principles behind its architecture. State facts, not aspirations.
- Why-nots: options ruled out at the top level, each with a reason and a revisit condition.
- The position of the project against neighbouring tools, competitive or cooperative.
- Invariants, as a flat list.

The mission excludes implementation, mechanism and examples. Those belong in the spec.

Conflict order: mission > spec > contracts > plan. When two parts disagree, the higher one wins and the lower one is a defect to fix. Never resolve a conflict by editing the mission to match the code.

Two rules apply to the whole suite.

- Zero semantic loss. Every decision made in conversation is in the suite, mainly in the spec. Nothing agreed is summarised away.
- Standalone reconstructability. Anyone holding only the mission and the spec, with no conversation and no type 0, can build exactly what type 0 intended. If reconstruction needs the scenarios or the walkthrough, the spec is incomplete.

- The mission states what the project is, the problem, its capabilities, why this architecture, its competitive and cooperative position, and its invariants.
- Scope every capability claim honestly (first version against eventual, guaranteed against aspirational), state capabilities as facts, and label aspirational items as such.
- If mission and spec conflict, question the mission first, since it may be overclaiming; then fix the spec to match the corrected mission.
- Write the mission as direct, confident prose: what the project is, not what it might be.
- Every rule ships with its why and what-for; the rationale is load-bearing. The one place details can be lost is writing them into the tree.

## Decisions

Work through every area of the project. For each choice, present the options, the trade-offs and a recommendation. Type 0 decides. Surface decisions type 0 has overlooked or assumed. Minor decisions left unmade become major debugging sessions.

Exhaust every category. Adapt the list to the project, but leave none unvisited:

- Architecture: components, relations, patterns.
- Data model: entities, relations, storage.
- Interfaces: what talks to what, in which format, with which guarantees.
- External dependencies and prior art.
- Error handling: what fails, how it is detected, how it recovers.
- Security: authentication, authorization, trust boundaries.
- Configuration: what varies by environment.
- Testing strategy.
- Deployment.
- Scope: what is out, recorded as what-not and how-not forms with reasons and revisit conditions.
- Semantic conventions: units, signs, orientations, coordinate systems, index bases, time zones, encodings, empty versus missing, ordering. Two workers can each build something valid and mutually incompatible when a convention is implicit. When in doubt, declare it as a convention form.
- Contract structure: every contract carries an interface, a hierarchy, an ordering and its references (state-transfer bindings).

Record each settled choice as a decision form: what was chosen, the options rejected with their reasons, and why.

The hypergranular rule. Each module does one operation on one kind of data, behind one congruent interface. Test every proposed module with these six litmus questions:

1. Category fit. Does it belong to an existing swappable category, or to a new one that at least two modules implement?
2. Congruity. Does it have the same interface as every other implementation in its category, swappable by one line of config?
3. Universal or domain. Is it generic infrastructure for the universal library, or domain knowledge behind a universal interface?
4. Layer placement. Does it depend only on lower layers? A peer dependency means the boundaries are wrong.
5. Hypergranularity. Can it be described in four words and tested with only mocks? If it does two things, split it.
6. Contract freeze readiness. Could another team build against its interface without seeing the implementation?

A "no" means split it, or say in the spec why not.

Stack choices are assumptions until checked. A library, a version or an API named in design is a guess until checked against the installed library. Checking is cheapest before anything freezes. Record the library and version in the contract.

Multi-model QA is optional. Use it only for important, high-value or critical projects, never by default. When used, a second model reviews the suite and its findings come back to type 0 as decisions.

Work token-efficiently. Propose changes in summary, get confirmation, then apply them in one batch.

- Work token-efficiently: summarise, confirm, then apply in one batch; ask before a large output; regenerate a document when edits cascade.
- A sub-decomposition writes an abbreviated suite; it adds scenarios and a walkthrough only when it is internally complex.
- Each decomposition inventory maps into the plan: sub-contracts become tasks, axioms leaves, prior art integration tasks.
- Record whether decomposition runs inline or delegated; inline is the default.
- When multi-model QA is used, run two reviewers, one for internal consistency and one for physical feasibility, until their findings converge.
- External review is more token-efficient than self-review in a long context: a fresh reader with the suite and nothing else costs less and sees more than the same context re-reading itself. That is the practical argument for it as much as the correctness one.
- Split the spec across several files under design/ when the project is large or modular: updating one file without touching the others, and a smaller blast radius when a file is corrupted or lost, are worth the extra structure. One spec file is fine for a small, git-versioned project. Move superseded versions to design/archive/ before overwriting.
- Record an undecided item as maybe or maybe-not, with what will decide it; nothing freezes on a maybe.
- When drawing on RSOS contract theory, bundle graph wins over DSM, and DSM over FHGE, where they conflict.

## Exit gate

Do not take your own word that the suite is complete, and do not hand the job to type 0. Tick this list:

- [ ] `taskdagger lint` reports no errors and no warnings.
- [ ] `taskdagger render-docs` has run and `taskdagger render-docs --check` is clean.
- [ ] `taskdagger cite-verify` reports every claim's quote found.
- [ ] Every decision category above was visited and every choice has a decision form.
- [ ] Every semantic convention is declared.
- [ ] Every open question is either answered or recorded honestly in the intent brief.
- [ ] A wash ran clean through the manifest's wash slot (`references/wash.md`). Every finding is addressed.
- [ ] Type 0 has answered the specific decisions that need a human.

Bring type 0 only the specific decisions that need a human. The open sweep is a self-wash, never a question to type 0.

Only then go to `references/orchestrator.md`.

- Record open questions honestly; "no open questions" is never acceptable.
- The design phase is complete when every suite part is versioned and packaged, checks are clean, QA (if used) has converged, decomposition is done, prior art is recorded with versions, the wash ran clean and type 0 confirms.
- Close the design phase with: "The design suite is complete. Ready to move to DAG assembly?"
- Never put the open "anything else?" sweep to type 0: run it as a self-wash and bring type 0 only the specific decisions it surfaced.

## Validating a suite

When type 0 arrives with design documents already written:

1. Read them fully, in one call.
2. Find which parts of the suite exist. A spec alone is one part.
3. Write the mission first, even when the spec exists. A spec that does not implement the mission is the most valuable finding this phase can make.
4. Convert prose to `.tdg` forms. Run `taskdagger lint` and treat each diagnostic as a finding.
5. Look for ambiguities, missing decisions, contradictions, implicit assumptions, incomplete interfaces and unhandled errors.
6. Write the missing parts.
7. Run the Decisions section in full, then the exit gate.

A legacy `dag.json` converts with `taskdagger to-sexpr`. Validate the result the same way.

- A claim the tree cannot represent is a source defect: fix the source, never formalise around it.
- After any change, check every other part for staleness; the spec rules mechanism, the mission rules intent.
- Sweep for stale text in more than one pass; every fix round includes a sweep.
- Leave no unsafe reference and no orphaned definition.
- Order matters: mark forward references and allow no cycles.
- Compute the integrity report with taskdagger lint; never estimate it.
- Every walkthrough step names the spec nodes it validates; a spec node no step validates is a countable gap.
