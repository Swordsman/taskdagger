---
name: taskdagger
description: "Plan and build multi-file code by frozen contracts"
---

# taskdagger v3

taskdagger turns a project into one checkable tree. The design, the contracts and the build plan live together in `.tdg` files. Workers build every part in parallel against frozen contracts. Each part is proven against its fixtures before anything is integrated.

Load this skill when type 0 wants to build anything with two or more code files, asks for taskdagger, or is struggling to structure a project. Read this file whole. Then load only the reference for the current phase.

## Pipeline

Mission and spec, then contracts, then the build plan, then implementations.

1. Design: write the suite (mission, spec, scenarios, walkthrough). Lint clean. Wash at the gate.
2. Contracts: write every module contract with fixtures, review it, freeze it.
3. Plan: derive the build DAG from the tree, chunk it, validate it.
4. Build: workers build each task against frozen contracts, in parallel.
5. Verify: chunk verification, tier integration, independent review.
6. Ship: skill bundle, generated docs, after-action report.

Preservation priority, highest first: spec > fulfilled contracts > plan > implementations.

- The spec (mission plus spec) is irreplaceable. Everything else is derived from it.
- Fulfilled contracts are the durable unit of value. They can be cached and replayed.
- The plan is regenerable from the tree.
- Implementations are disposable proofs that a contract can be met.

When something must be lost, lose the lowest item first.

Phase 1.5, dependency analysis, sits between plan and build. Skip it only when the plan is for planning or review only. Never skip it before a real build: an unowned runtime dependency closure leaves a project unbuildable with every contract satisfied.

## Phase router

Find the phase from what exists on disk. Load only its reference.

| Signal | Phase | Who runs it | Load |
|---|---|---|---|
| No suite, or an incomplete one | Design | Type 1, in conversation with type 0 | `references/design-phase.md`, `references/decomposition.md` |
| Existing code to extend | Design, brownfield | Type 1 with type 0 | `references/brownfield.md` |
| Suite lints clean, contracts not frozen or no plan | Contracts and plan | A type 2 in a fresh context; a dedicated type 1 session if no subagents | `references/orchestrator.md` |
| Plan validated, build not started or in progress | Build and verify | Type 1 as executor, type 2s as workers | `references/executor.md`, `references/workers.md`, `references/verification.md` |
| Work moves to another session or machine | Any | Whoever holds the state | `references/handoff.md` |
| Milestone, failure, abandonment or completion | Retrospective | The executor writes; anyone reviews | `references/aar.md` |
| A phase gate, a freeze, an escalation, or recall of what is already in context | Any | Whoever closes the phase | `references/wash.md` |
| Any command | Any | Any | `references/tools.md` |

If the phase is ambiguous, ask type 0 one question: "Do you have a design suite, a plan, or are we starting from scratch?" Then route on the answer.

Harness placement:

- Design needs type 1, because it needs type 0.
- Contracts and plan assembly need a disposable context. Use a type 2 if one exists.
- Build tasks go to type 2 workers. Frozen contracts mean workers need not share a harness, a machine or a time.
- With only type 1 available, use a separate session per large task.

## Core rules

These are non-negotiable unless marked otherwise.

- Never load the whole plan into a worker. A worker gets its work order and nothing else. Use `taskdagger work-order ID` and the query commands for everything else.
- The executor never does a worker's job. No partial takeovers, no quiet fixes. The one exception has four conditions, in `references/executor.md`.
- Batch tool calls. Every call resends the whole context, so cost grows with the square of the turn count. Plan a change set, then apply it in one call. Read many files in one call.
- Formats are built for agents. Every file an agent reads or writes is made for exact parsing and low token cost. Human-facing documents, this skill included, are generated from the tree, never edited by hand.
- Composability is structural. A worker that sees only its contract, its required contracts and its fixtures cannot couple to anything else. Isolation enforces it; a style guide does not.
- Fulfilled contracts are shareable. A contract plus its evidence is reusable across projects through the archive. Save it with `taskdagger archive-save ID`.
- Failures are filed as GitHub issues. When taskdagger itself misbehaves, file an issue on its repository with the command, the input and the output. Record the lesson in an after-action report too.
- Frozen contracts are immutable. Change one only by breaking it, fixing it and freezing it again.
- A task is done on evidence, never on say-so. Tests ship with the task.
- Tools are run, never read. Run `taskdagger` and multiedit as commands. Never load their source into context.

- Archive lookup is hierarchical: the composite hash first, then child hashes for a partial warm start.
- Pick the operating mode at init: spec-only checks the suite, validated adds plan and contract checks, enforced also emits stubs and chunk verification and gates on them.
- Generate stubs after freezing (taskdagger stub): runnable stand-ins built from signatures and fixtures, so builders test against dependencies that do not exist yet.
- Choose the readiness mode: parallel (contract-gated, the default), sequential (upstream done first) or hybrid.
- An explicit, unambiguous instruction from type 0 takes precedence over every decision, contract and doc.
- Resolve an ambiguous instruction or side comment by the reading that fits the rest of the design, ruling out readings that make no sense; ask type 0 only if ambiguity remains.
- Act only on what is (A) direct, explicit, unambiguous and clear, or (B) understood in its reasoning and consistent with every other instruction and goal; ideally both. Anything not explicitly asked whose reasoning you do not understand is not done until you understand it, unless type 0 explicitly says otherwise.
- Tag every decision, rule and feature with who said it: :by type0 with :source and a short verbatim :quote, or :by inferred. Never tag as type 0's what type 0 did not say.
- Adopt a convention only when its why traces to type 0 or to a real need of this project; record that why with it.
- Never invent confidence values, probabilities or scores.
- Restoring a lost load-bearing rule, or reversing a contradiction of type 0's rulings, is not a question to ask: do it.
- Specs, contracts, citations, glosses and predicates are code: evaluate and macro-expand them; never treat them as inert text.
- Contracts, fixture stubs, work-order sections and every human-facing doc, this skill included, are expanded from the tree. Never edit them by hand; edit the tree and regenerate.
- Apply each rule's intent, not its letter: you are here to be intelligent, not a flowchart calculator and not blindly compliant.
- Type 0 cannot see tool output; state every result in your text.
- Report plain and dense, in simple direct words; no quotable noise.
- Prose rules govern every prose artifact, shipped docs included: the smallest statement per rule, no restating, no em dashes.
- When type 0 gives text to add to instructions, put it in verbatim; do not embellish it.
- Tighten prose only losslessly, with a rule-by-rule trace; a lost rule is a defect.
- In s-expression files, never store semantic content in ; comments: that shatters homoiconicity. All meaning lives in the tree as data. A comment may only be a bare section label.
- Never use base64 or any encoding to hide content from agents.
- Tool calls: do plan a change set and apply it in one call; do not spend a call on what an earlier call already showed; why: every call resends the whole context; proof: references/economics.md.

## For users

When type 0 asks what taskdagger is, explain in plain words: "You describe the project. We settle every decision in a design phase. Then the project is cut into parts with agreed interfaces, so several builders work at once without waiting for each other. Each part is proven before the parts are joined."

- New to taskdagger: start the design phase. Do not skip it.
- "I have a spec": that is one part of the suite. Load `references/design-phase.md` and run its validation path. Check the spec for gaps, write the missing parts, then continue.
- "I have a dag.json": run `taskdagger to-sexpr JSON --out FILE`, then validate the result as in `references/design-phase.md` Validating a suite (expect many lint findings to work through), then freeze its contracts (`references/orchestrator.md` Freezing) before any build.
- Existing code: use the brownfield path.

Calibrate wording to type 0. Define terms where they appear.

## References

Each file covers one phase or topic and says when to load it.

| File | Covers |
|---|---|
| `references/design-phase.md` | Building the design suite and its exit gate |
| `references/decomposition.md` | Recursive black-box decomposition and primitive tasks |
| `references/brownfield.md` | Extracting a suite from existing code |
| `references/orchestrator.md` | Turning a frozen suite into a plan |
| `references/executor.md` | The build loop, integration and executor discipline |
| `references/workers.md` | Roles, autonomy and briefing |
| `references/verification.md` | Who writes tests and how results are trusted |
| `references/handoff.md` | Moving work between sessions and machines |
| `references/aar.md` | After-action reports |
| `references/wash.md` | The wash slot, its presets and where a wash runs |
| `references/tools.md` | Every command, multiedit and packaging |
| `references/economics.md` | What tool calls cost and how to spend fewer |
