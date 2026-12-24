# Orchestrator

Load this when the suite passes the design exit gate and its contracts are not yet frozen, or no plan has been derived. It turns a frozen suite into a validated build plan. The design phase is in `references/design-phase.md`; task and chunk shaping is in `references/decomposition.md`.

## Init routing

Check what exists, then route:

| Found | Route |
|---|---|
| A suite that passes the design exit gate | Plan assembly, below. |
| A suite that fails lint or lacks parts | Back to the design phase. |
| A legacy `dag.json` | Ask type 0 whether to convert it. If yes, run `taskdagger to-sexpr JSON --out FILE`, then lint the result and continue from Clarification rounds. A tdag DAG converts with `taskdagger migrate`. |
| Nothing | Tell type 0 a design suite is needed, and start the design phase. |

- Only mission and spec are normative; consult the others for ambiguity; a gap is a finding to raise, never one to fill by guessing.
- Migrating a legacy DAG: a provisional contract per edge, generated fixtures, a chunk per queue, freeze only clear matches, then report (taskdagger migrate).

## Clarification rounds

Before writing contracts, check that the suite says enough to write them. If it does not, ask type 0 two or three specific questions per round. Useful questions: known team or agent boundaries (they shape chunks), interfaces already fixed elsewhere (freeze them early), external API contracts (they arrive frozen), and how much renegotiation type 0 will tolerate.

Hold at most three rounds. Then proceed on stated assumptions. Record each assumption in the suite as a decision form or an open question, so it is visible and checkable. Never guess silently. An answer that changes a decision goes back into the spec first, then into the contracts.

## Plan assembly

Assemble the plan in a disposable context: a fresh type 2, or a dedicated type 1 session when no subagents exist. Assembly reads and writes a lot, and every later message would re-bill that context. Do not carry it into the executor's conversation. Hand back only the result and the command output that proves it.

Steps, in order:

1. Write every module contract under `design/contracts/`, with function contracts for each unit of nontrivial logic. Each carries interface, invariants, side effects, fixtures and, for a build unit, a task form.
2. Declare every semantic convention with an explicit `:applies-to`. A convention with an unclear scope is worse than none, because it gets applied unevenly.
3. Check each contract: `taskdagger contract-validate ID`.
4. Run the freeze gate: `taskdagger freeze-check ID --explain`. Fix every error the explanation names. Then `taskdagger freeze-contract ID`. Boundary contracts must be frozen before build; internal contracts may stay provisional.
5. Derive and check the plan: `taskdagger plan`. It derives tasks, edges, chunks and tiers from the project contract's ordering and bindings, and refuses cycles, missing test paths, artifact collisions and tiers without an integration task.
6. If a chunk's quality metric is low, run `taskdagger suggest-chunks` and bring the proposal to type 0. Never rechunk alone.
7. Run `taskdagger lint`, `taskdagger verify-hashes` and `taskdagger view ascii` as a final look.
8. Wash at the gate before the last freeze, where a miss becomes immutable: `taskdagger wash-start --phase blueprint --about plan`.

Every tier needs a task that composes its outputs. Deferring all composition to a later tier is a decomposition error. A tier that holds UI needs a task that renders it and has the result looked at.

- Normalise a plan into one epic of 3 to 8 queues; lint warns outside the size bands.
- Decompose a queue into subsystems, components and tasks within the size bands.
- Task ids are unique and immutable once assigned.
- Classify each contract as internal to a chunk or a boundary.
- Default to one chunk per queue; split a queue with more than five subsystems into sub-chunks after asking type 0.
- Put every task in exactly one chunk.
- Validate the plan for graph integrity, artifact flow, coverage, missing work, collisions, effort and contract completeness before handing it back.
- In enforced mode the plan also emits stubs and chunk verification specs.
- Legacy field aliases normalise to one spelling; conflicting spellings stop the run unless the override is set.
- Settings override in this order: task hints, then the manifest, then the command line.
- Use the manifest's environment profiles (development, production, ci) for settings that vary by environment.
- Validate the manifest against the plan before execution (taskdagger manifest-check).
- A stub chunk gate requires stub generation.
- If design.sources says ask and type 0 is unavailable, the step waits.
- Decomposition runs inline unless the manifest says delegated.
- Keep drone provider settings vendor-neutral.
- Rate limits, secret resolution, external service health checks and notifications belong in the manifest.

## Executable fixtures

A fixture is executable data, never pseudocode. Each has an input and either an expected output or an expected error, and its contract names an `:entry` that runs it:

```lisp
(fixture "happy path" :input (:a 1 :b 2) :expected-output 3)
(fixture "wrong type" :input (:a "x" :b 2) :expected-error TypeError)
```

Rules:

- The input is a keyword list passed as keyword arguments to the entry. The result is compared as data, not as text a reader interprets.
- Every contract has at least one happy-path fixture and one error fixture before it can freeze.
- A fixture states one provably correct outcome. Prose such as "returns a sensible value" is not a fixture.
- When the entry needs setup, write an adapter under `tests/adapters/` that builds the case and calls the real function. An adapter never raises on its own behalf.
- Test data lives under `tests/data/` and is created by the task whose fixtures need it.

Run one contract's fixtures with `taskdagger contract-validate ID`.

- Prefer tests with one provably correct outcome that need every aspect right at once.
- Unit tests cover what contracts miss: state transitions, internal side effects, semantic alignment (polarity).
- Fixtures belong in the suite but the suite must go beyond them.
- Tests assert only over own artifacts; a repo-wide invariant is asserted as a superset or boundary.

## Freezing

A contract freezes only through the gate. The gate needs a review: a `(review :by :at)` form on the contract, written after a reviewer other than its author has read it. Without one the gate reports C280.

A minimal worked set: a project contains a module, the module contains a build function and an integration function, each with a task.

```lisp
(contract c-calc :level project :maturity provisional :for (wt-add)
  :review (review :by "type 2 reviewer" :at "2026-12-22")
  :interface (interface :description "The calculator project.")
  :hierarchy (contains c-core) :ordering (sequence c-core))
(contract c-core :level module :maturity provisional :for (wt-add)
  :review (review :by "type 2 reviewer" :at "2026-12-22")
  :interface (interface :description "Core tier.")
  :hierarchy (contains c-add i-calc) :ordering (sequence c-add i-calc))
(contract c-add :level function :maturity provisional :for (wt-add)
  :review (review :by "type 2 reviewer" :at "2026-12-22")
  :interface (interface :description "Adds two ints." :signature "add(a: int, b: int) -> int"
                        :side-effects (none) :entry "tests.adapters.calc:add")
  :fixtures ((fixture "happy" :input (:a 1 :b 2) :expected-output 3)
             (fixture "bad type" :input (:a "x" :b 2) :expected-error TypeError))
  :task (task :kind build :test-path "tests/test_add.py" :artifacts ("src/calc/add.py" "tests/adapters/calc.py")))
(contract i-calc :level function :maturity provisional :for (wt-add)
  :review (review :by "type 2 reviewer" :at "2026-12-22")
  :interface (interface :description "Composes the tier." :signature "integ(n: int) -> int"
                        :side-effects (none) :entry "tests.adapters.calc:integ")
  :fixtures ((fixture "double" :input (:n 2) :expected-output 4)
             (fixture "bad type" :input (:n "q") :expected-error TypeError))
  :task (task :kind integration :test-path "tests/test_integ.py" :artifacts ("tests/test_integ.py")))
```

Freeze each function contract. A project or module contract carries structure, not fixtures, and stays provisional unless it has its own signature, side effects and fixtures. `taskdagger freeze-contract ID` runs the gate, then rewrites that contract's `:maturity` to `frozen` in its .tdg file and records the contract's hash in the freeze record, `freezes.tdg` in the records dir. The tree is the one source of maturity; `contracts` and `contract-status` read it, and `init --force` keeps freezes. Editing a frozen contract afterwards is caught by `verify-hashes` (CC008).

After any plan edit, run `taskdagger sync` (every command that reads state also syncs in memory), so new tasks and chunks appear in run state.

- Check each convention against the contracts it touches before freezing.
- Every new contract starts provisional; run the cross-contract consistency check before freezing.
- Freeze when fully specified, consistent, fixtured and reviewed by both parties.
- A contract states its type, parties, description, side effects (an explicit none when there are none) and verification strategy.
- Declare side effects: parallelism analysis depends on them.
- Contract maturity moves observed, provisional, frozen, broken, and only through taskdagger commands.
- For critical boundaries neither fixtures nor ratification alone suffices.
- An interface-conformance check with no registry is skipped and reported as skipped, never as passed.
- Generate stubs only after freezing.
- Precedence: frozen contract, then convention, then organisational label.
- A genuine convention-contract conflict is an escalation, never an interpretation.
- A category label files a task; it never specifies it.
