# Decomposition

Load this during the design phase when a contract is too large for one worker, and when shaping tasks and chunks before the plan. It covers how to break a contract down, when to stop, and how dependencies are analysed. The suite itself is described in `references/design-phase.md`.

## Recursive decomposition

The project is the first contract. The mission gives its outside, the spec names what is inside. Every finer contract has the same form: an interface, a hierarchy (`:hierarchy (contains ...)`), an ordering of its children, and the references that bind one child's output to the next one's input.

For each contract, ask in order:

1. Does prior art already satisfy it? A package, a public repository or a local project whose interface and invariants match. Type 0's approval, or the sourcing setting, makes the match terminal.
2. If not, is it axiomatic? A competent worker builds it from its contract alone. It has one responsibility, and its whole problem fits in working memory without planning an inner architecture.
3. If neither, decompose it. Treat it as a small project: write its sub-spec and its child contracts, then ask the same questions of each child.

Stop at axioms or prior art. A contract the operator calls terminal is terminal.

Depth limit 3, from the setting `design.recursion-depth-limit`. Reaching the limit is a diagnosis, not a target: a contract that needs a fourth level is usually misspecified at its parent. Stop and bring it to type 0.

Each level emits an inventory:

- The sub-spec: the contract's inner architecture.
- The child contracts: the interfaces between its parts.
- An axiom inventory: terminal contracts to build, each with why it is terminal.
- A prior-art inventory: terminal contracts met by existing code, each naming the dependency and what it provides.

Check parent coverage at every level. The union of the child interfaces must cover every capability the parent promises. A capability no child covers is a gap; a child that covers nothing the parent promises is scope creep.

Two modes, chosen per project and recorded as a decision form:

- Inline: the design thread decomposes each contract in turn. Cheaper; fine for a modest contract count.
- Delegated: each contract goes to its own type 2. The main thread checks that the decompositions agree with each other and with the parent.

Shape parts for reuse where it costs nothing. Reuse is a side goal and never distorts the design.

This protocol says what to achieve, not a fixed procedure. Exercise judgment about where to cut, when to stop and which prior art fits. When type 0 is unavailable, make the call a competent colleague would make from the instructions already given.

## Primitive tasks

A task is a build unit: a contract whose children have no children, carrying a `(task ...)` form with a test path and artifacts. All of these must hold:

1. It is one coherent unit of work.
2. A worker can build it without asking "what do you mean?"
3. It produces at least one artifact.
4. Its acceptance criteria are testable. Tests are part of the task, never a separate task.
5. No two tasks claim the same artifact path, test paths included.

Token estimate guide, for implementation plus its unit tests:

| Kind | Tokens |
|---|---|
| Config or setup | 300 to 500 |
| Simple interface | 500 to 800 |
| Data access endpoint | 900 to 1400 |
| External API integration | 1200 to 1800 |
| Complex logic | 1400 to 2200 |

Adjust for language verbosity. A task estimated far above the top row is not primitive: decompose it.

Granularity: every unit with nontrivial logic gets its own contract. A chunk quality metric below `quality.threshold` (default 50) is a warning, not a reason to merge. A dense cut means look for a narrower waist. `taskdagger suggest-chunks` offers advisory chunkings when the metric is low; type 0 confirms.

- A contract that will not come out clean means split: the inability to write it is the design feedback.
- The default is to split; only trivially obvious units (pass-through, no branching, a constant) stay unsplit. A leaf with a quality metric of zero is not a problem.
- Optimise lifecycle cost across all projects, not build-time tokens: authoring, reuse, debuggability, replaceability, onboarding, structural quality. Fine granularity pays from the start; a contract larger than its code is still worth it.
- One purpose per contract, helpers as contracts of their own, so a merge two sessions stomp leaves the helpers intact and relinkable.
- Composability is structural, not cosmetic: single responsibility, independently testable, dependencies injected, state separate from computation, helpers extractable. The contract is the complexity budget.

## Recursive chunks

A chunk is a module contract whose tasks build and verify together. A chunk may itself contain chunks.

At build time a nested chunk runs as its own taskdagger project under a sub-executor. The parent executor plays type 0 for it: it commissions the work and receives the result. The sub-executor never talks to the human. The normal build loop runs inside unchanged.

The frozen boundary is the recursion cut. Renegotiation, breaks or drift inside a chunk never travel upward past its frozen boundary. The parent sees only whether the promised interface still holds.

Verification follows the same cut. A nested chunk verifies its own boundary once, at its own level. The parent cannot start verifying until every child chunk is verified, and then checks only its own boundary.

Freeze wide at the parent boundary. Subdivide freely inside it with provisional contracts, which skip the freeze ceremony.

- Do not re-derive two solved blockers. Live dataflow is mostly a testing-time need, not a coding-time one: workers build and test against stubs generated from frozen contracts (a stub returns the happy-path fixture and raises the error case), and composition against real implementations waits for chunk verification and integration. An interface that can be written down can be frozen, so its consumer starts at once. Writing code in parallel and blocking only for integration testing is the design, not a workaround.
- Integration is inherently after: real implementations can only be shown to compose once they exist. It is the irreducible sequential tail, and it needs no escape hatch because it is cheap relative to the build, by design.
- Two tasks whose side effects touch the same resource (one database, one file, one piece of external state) cannot safely run at the same time whatever their contracts say; that is why side effects are a required contract field. Partition the resource, or order just those tasks. taskdagger's ready list does not compare side effects, so the executor checks shared resources itself before dispatching tasks together.
- Human gates wait on a person; type 0 places them during the build briefing.
- Concurrency limits are manifest settings, never hard-coded.
- An interface too entangled to specify narrowly gives a wide, brittle contract; the graph is telling you those tasks belong in one chunk. Do not fight dense cores: merge them, and parallelise at the next boundary out.
- Specification and freezing are a small, cheap, mostly sequential cost paid to unlock a large parallel build. The method does not remove sequential work: it moves it to where it is cheapest (writing interfaces down) and out of where it is most expensive (implementation). Amdahl's law still applies; replay shrinks the serial and parallel parts further by turning fulfilled contracts into lookups.
- Every task belongs to exactly one connected chunk; the chunk's verification task is not a member.
- Chunks move pending, in progress, verifying, verified or failed, and only through taskdagger commands.
- A chunk gate (contract, stub or verified) limits what its consumers may claim; the completion report records that limit.
- A broken boundary makes its consumers respond per the drift policy; their work is not necessarily wasted.

## Dependency analysis

Phase 1.5 runs after the plan exists and before the first dispatch. It is skippable only when the plan is for planning or review only.

For each task or group of related tasks:

1. Find candidate libraries for its domain.
2. Check whether a library's types can serve as contract definitions.
3. Check whether it can generate stubs or check fixtures.
4. Record the suggestion against the task.

Library suggestions are advisory. They never change the plan or a contract.

One part is not advisory: the runtime dependency closure. For each pool, list the runtime dependencies its tasks need and name the one task that declares them in the manifest, lockfile or environment file. Do not dictate tooling; the project chooses. The executor checks the closure in its smoke check (`references/executor.md`).

- In dependency analysis look for contract-native types, stub generators and enforcement tools for the stack.
- The DAG stays environment-agnostic: library choices are late-bound and per environment, so a contract defined with one library (a Zod schema in development) can be swapped for an equivalent (pydantic in a Python service) without changing the contract's meaning.
