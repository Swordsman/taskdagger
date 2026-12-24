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

1. Write the contract source. Contracts compile from the tree: write a project macro in `design/macros.tdg` for each repeated contract shape, and one call of it per contract in a module file under `design/modules/`, each file reached from the root's `:contains`. A contract of no repeated shape stays a base `contract` form. Every contract carries interface, invariants, side effects and fixtures, and a build unit also a task form; give each unit of nontrivial logic its own function contract. Never write under the expansion dir (`:expansion :dir`, default `expanded/`): it is generated.
2. Declare every semantic convention with an explicit `:applies-to`. A convention with an unclear scope is worse than none, because it gets applied unevenly.
3. Expand: `taskdagger expand`. Every contract file, stub, work order and view the root's `:outputs` table declares is generated, never written by hand. Run it after every source edit and before lint; `taskdagger expand --check` writes nothing and reports any output that differs (L601), is missing (L602) or is not produced (L603), and source left under the expansion dir (L604).
4. Check each contract: `taskdagger contract-validate ID`.
5. Wash the contract set before any boundary contract freezes, where a miss becomes immutable: `taskdagger wash-start --phase blueprint --about contracts`, run what the slot sends (`references/wash.md`) and act on every finding. Let it run clean before step 6.
6. Run the freeze gate: `taskdagger freeze-check ID --explain`. Fix every error the explanation names. Then `taskdagger freeze-contract ID`, which works on a macro call and a base form alike. Run `taskdagger expand` again afterwards, so the expansion stamps the new maturity. Boundary contracts must be frozen before build; internal contracts may stay provisional.
7. Derive and check the plan: `taskdagger plan`. It derives tasks, edges, chunks and tiers from the project contract's ordering and bindings, and refuses cycles, missing test paths, artifact collisions and tiers without an integration task.
8. If a chunk's quality metric is low, run `taskdagger suggest-chunks` and bring the proposal to type 0. Never rechunk alone.
9. Run `taskdagger expand --check`, `taskdagger lint`, `taskdagger verify-hashes` and `taskdagger view ascii` as a final look. A contract changed after the wash gets its own wash before it freezes.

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

- Prefer tests that set up a realistic condition with one provably correct outcome, chosen so that matching it needs every tested aspect right at once, over tests that check for one specific failure: contracts encode only what was anticipated, and a test that verifies the single correct state catches any deviation, anticipated or not.
- Unit tests cover what contracts do not: state transitions, side effects inside a component, interaction between internal sub-components, and semantic alignment, meaning the component reads domain concepts the documented way (the polarity problem: everything can pass contract checks while being semantically inverted).
- Contract fixtures belong in a task's test suite, but the suite must go beyond them.
- A task's tests assert over the task's own artifacts, never over the repository at large: a test that scans a directory other tasks will write into asserts about the future and will be wrong. A task that owns a repo-wide invariant (a layout contract) asserts the invariant, as a superset or boundary check, never an exact manifest of current contents.

## Freezing

A contract freezes only through the gate. The gate needs a review: a `(review :by :at)` form on the contract, written after a reviewer other than its author has read it. Without one the gate reports C280.

A minimal worked set: the project macro `calc-fn` in `design/macros.tdg` gives every calculator function one shape, and `design/modules/core.tdg` holds the project, its one module, two calls of `calc-fn` and the tier's integration contract as base forms. Source carries no `:maturity` (see below).

`design/macros.tdg`:

```lisp
(macro calc-fn (id fors desc sig entry review fixtures test-path artifacts)
  :doc "A calculator function: one function contract built as one build task."
  :by inferred
  (quasiquote (contract (unquote id) :level function :for (unquote fors) :review (unquote review)
     :interface (interface :description (unquote desc) :signature (unquote sig)
                           :side-effects (none) :entry (unquote entry))
     :fixtures (unquote fixtures)
     :task (task :kind build :test-path (unquote test-path) :artifacts (unquote artifacts)))))
```

`design/modules/core.tdg`:

```lisp
(contract c-calc :level project :for (wt-add)
  :review (review :by "type 2 reviewer" :at "2026-12-22")
  :interface (interface :description "The calculator project.")
  :hierarchy (contains c-core) :ordering (sequence c-core))
(contract c-core :level module :for (wt-add)
  :review (review :by "type 2 reviewer" :at "2026-12-22")
  :interface (interface :description "Core tier.")
  :hierarchy (contains c-add c-sub i-calc) :ordering (sequence (par c-add c-sub) i-calc))
(calc-fn c-add (wt-add) "Adds two ints." "add(a: int, b: int) -> int" "tests.adapters.calc:add"
  (review :by "type 2 reviewer" :at "2026-12-22")
  ((fixture "happy" :input (:a 1 :b 2) :expected-output 3)
   (fixture "bad type" :input (:a "x" :b 2) :expected-error TypeError))
  "tests/test_add.py" ("src/calc/add.py" "tests/adapters/calc.py"))
(calc-fn c-sub (wt-add) "Subtracts two ints." "sub(a: int, b: int) -> int" "tests.adapters.calc:sub"
  (review :by "type 2 reviewer" :at "2026-12-22")
  ((fixture "happy" :input (:a 3 :b 2) :expected-output 1)
   (fixture "bad type" :input (:a "x" :b 2) :expected-error TypeError))
  "tests/test_sub.py" ("src/calc/sub.py"))
(contract i-calc :level function :for (wt-add)
  :review (review :by "type 2 reviewer" :at "2026-12-22")
  :interface (interface :description "Composes the tier." :signature "integ(n: int) -> int"
                        :side-effects (none) :entry "tests.adapters.calc:integ")
  :fixtures ((fixture "double" :input (:n 2) :expected-output 4)
             (fixture "bad type" :input (:n "q") :expected-error TypeError))
  :task (task :kind integration :test-path "tests/test_integ.py" :artifacts ("tests/test_integ.py")))
```

Freeze each function contract. A project or module contract carries structure, not fixtures, and stays provisional unless it has its own signature, side effects and fixtures. `taskdagger freeze-contract ID` works on any contract, a macro call or a base form: it runs the gate on the expanded contract and, on a pass, writes the freeze record, `freezes.tdg` in the records dir, with the contract's replay key (signature, invariants, fixtures, side effects) and a digest of the whole expanded contract. Source never states `:maturity`: the expansion stamps it from the record, `provisional` with no record, `frozen` with one, `broken` once the expanded contract no longer matches its digest. `contracts` and `contract-status` read the stamped maturity, and `init --force` keeps freezes. Any change to a frozen contract's expanded form, through its call or its macro, makes it broken: `verify-hashes` reports CC008 and its task is blocked until the contract is renegotiated.

After any plan edit, run `taskdagger sync` (every command that reads state also syncs in memory), so new tasks and chunks appear in run state.

- Check each convention against the contracts it touches before freezing.
- Every new contract starts provisional; run the cross-contract consistency check before freezing.
- A contract is ready to freeze when its signature is fully specified, it passes the consistency checks, it has fixtures and both parties have reviewed it.
- A contract states its type, parties, description, side effects (an explicit none when there are none) and verification strategy.
- Declare side effects: parallelism analysis depends on them.
- Contract maturity moves observed, provisional, frozen, broken, and only through taskdagger commands.
- Fixtures without ratification freeze bugs that happen to have tests; ratification without fixtures freezes intent that may be wrong. For a critical boundary neither alone suffices; for a non-critical one either is acceptable.
- An interface-conformance check with no registry is skipped and reported as skipped, never as passed.
- Generate stubs only after freezing.
- Precedence: frozen contract, then convention, then organisational label.
- Where a convention and a frozen contract truly conflict, one of them is defective. That is an escalation, never an interpretation: a worker who resolves it silently produces something internally consistent and wrong, and the disagreement stays invisible until integration.
- A category label files a task; it never specifies it. When a task's label says a field is normally exposed and its frozen contract omits it, the label loses.
