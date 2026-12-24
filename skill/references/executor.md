# Executor

Load this when the plan is validated and the build is about to start or is under way. Type 1 is the executor; type 2s are workers. Worker roles and briefing are in `references/workers.md`; test authorship and probes are in `references/verification.md`; command details are in `references/tools.md`.

The executor coordinates. It reads state, dispatches work orders, records results and opens gates. It never builds.

## Smoke check

Before the first wave enters a pool, confirm that one worker in that pool can import the pool's dependencies and run its test command. One command turns a late, confusing failure into an early, obvious one.

Watch for the silent skip. A missing dependency that crashes reports itself. A test runner that finds no tests and exits zero reports success with no coverage, and that passes chunk verification. Check that the test count is above zero.

Also confirm that the runtime dependency closure from Phase 1.5 has an owning task.

## Phase 2 loop

Start state once with `taskdagger init`. Brief type 0 on the gameplan first (`references/workers.md`). Then loop:

1. `taskdagger ready` lists tasks that may start, in topological order. `taskdagger chunk-ready` groups them by chunk. Readiness is contract-gated: a task may start once every contract it requires is frozen, not once upstream code exists.
2. For each ready task, check the archive: `taskdagger archive-lookup ID`. On an exact hit, run the archived implementation against the current fixtures. If they pass, record it and skip the worker. A replayed artifact still goes through chunk verification and integration, because a hash match proves the same interface, not the same behaviour. On a near miss, dispatch with the old implementation attached as a warm start.
3. Otherwise generate the work order: `taskdagger work-order ID --out FILE`. It holds only the task's contract, the contracts it requires, fixtures, conventions, relevant how-nots, its test path and cited spec nodes.
4. Mark the task started and dispatch it as one action: `taskdagger start ID`, then dispatch at once.
5. Collect each report. A worker reports done with evidence, or stuck with its blocker.
6. Record done: `taskdagger report-done ID --evidence FILE`, then `taskdagger complete ID`. FILE is an evidence record, one `.tdg` form headed `evidence`, for example `(evidence :contract c-add :label "unit tests" :ok true :detail "12 passed")`; report-done refuses a file that is not one (CE006) or whose `:ok` is false (CE007). Completion without a prior report is refused. Record failure with `taskdagger fail ID ERROR`.
7. When every task in a chunk is complete: `taskdagger chunk-start ID` if not yet started, then run its verification task and record one Evidence file per chunk check, `taskdagger record-evidence --chunk ID --check N --evidence FILE` for N 1 to 7 (member suites, internal composition, boundary fixtures against the real code, interaction, semantic alignment, metric, no undeclared boundaries), then `taskdagger chunk-verify ID`. Without all seven it is refused (S006). `record-evidence --task ID` records extra task evidence the same way. On a pass, `taskdagger expose-outputs ID` makes its outputs visible to consumers. On a failure, `taskdagger chunk-fail ID REASON`, assess the blast radius, and `taskdagger restart-chunk ID` when fixed.
8. If an implementation shows a frozen contract is wrong, `taskdagger break-contract ID REASON`. Dependants are blocked by cascade. Fix the contract, freeze it again, and redispatch.

After any edit to the plan, run `taskdagger sync` so run state gains new tasks and chunks; every command that reads state syncs in memory first. Use `taskdagger status`, `taskdagger blocked`, `taskdagger stalled` and `taskdagger dry-run` to see where things stand. Run `taskdagger verify-state` when anything looks inconsistent.

- Before the build, verify the contracts: boundaries frozen, fixtures pass, contracts consistent, stubs generated; halt on a provisional boundary.
- Replay from a project with different or absent conventions is a warm start, never an exact hit.
- When drift is detected, apply the manifest's drift policy: notify, halt or continue.
- Dispatch runs task lookup, contract and stub lookup, hashing and the archive check before generating the order; taskdagger work-order ID does all of these in one call.
- On task failure: ask the worker, check the retry budget, redispatch (elsewhere if needed) with the partial work as context; when retries run out, fail it, check what downstream it blocks, and assess the contract.
- On chunk failure, tell internal composition from boundary conformance: the first is reworked inside the chunk, the second may break the boundary contract.
- Pick the drift policy per project in the manifest; halt is the safe choice for frozen boundaries.
- The completion report records which chunk gate was used and what that gate does not prove.
- Tasks move pending, ready, in progress, completed, failed, blocked or skipped, and only through taskdagger commands.
- Contract states change only through freeze-contract, break-contract and promote-contract.
- A chunk holding a nested chunk is blocked while the nested chunk is.
- A parent is blocked when a child's boundary contract breaks.
- Readiness mode is a manifest setting: parallel, sequential or hybrid.
- Three gates guard execution: contract readiness, chunk verification and tier integration.
- A plan without contracts runs sequentially, as a plain task DAG.
- Readiness and hashing have one reference implementation, the tool; never reimplement them in an executor script.
- The loop is intent-driven. State each task's intent in its work order and make no tool calls on the worker's behalf. The worker proposes a plan; greenlight it, reject it or escalate it to type 0. Record each decision and its reasoning as a state event with `taskdagger note ID TEXT`.

## Phase 3 integration

After every chunk in a tier is verified:

1. Run the tier's integration task against real implementations, not stubs.
2. Exercise real chunks composed together along realistic end-to-end paths. Contracts prove each boundary alone; emergent effects only show up composed.
3. Check that declared conventions hold end to end against known-correct results. Two chunks can each pass while reading a convention oppositely.
4. State which pools the integration actually exercised. A check that routes around a pool proves nothing about it.
5. A UI pool needs a rendered screenshot that a human or a vision-capable model has looked at once.
6. Write a milestone after-action report (`references/aar.md`).

A tier with no task that composes its outputs is reported as unverified, in that word. Integration tests set up realistic whole-system conditions with exactly one provably correct outcome.

When every tier is integrated, `taskdagger completion-report` must exit 0. It reports complete only when every task is completed or skipped and every chunk is verified, so an unverified chunk keeps it at exit 1.

## Discipline

Each rule records a failure from a real build.

- A brief that names files says how to read them: concatenate them in one shell call.
- Bind start to dispatch. A task in progress with no live worker is invisible. Before each wave, reconcile in-progress tasks against live workers.
- The executor's own filtering and scheduling logic is build-critical. Check what it selects against the plan before it drives dispatch.
- Harness status is not task status. See `references/verification.md`.
- Never load the whole plan into a worker or into your own context. Query it.
- Batch tool calls. One call that runs five commands beats five calls.

Checkpoint commits are not completion reports. When workers are in flight in an ephemeral environment, commit their output for durability. The commit message states that it is not a completion report, lists the tasks in flight, and gives each artifact's status: complete but unverified, or a snapshot only. Nothing is marked complete in state on a checkpoint. Code on disk is not a finished task.

A worker that never reported may have produced working code, or may have stopped mid-write. Redispatch against the same work order. If the artifact is plainly complete and redispatch is wasteful, verify it independently and record it as executor-verified, not worker-reported.

- Keep artifacts reachable: link reports and wash records from the live-state record.
- A reference to another session records its session id and transcript location.

## After compaction

The executor is the long-lived role, so it gets compacted. After any compaction, re-read state from disk before acting: `taskdagger status --sexp` and `taskdagger verify-state`. Treat every claim about build state in a compaction summary as unverified. State lives on disk; context is only a cache of it.

## Intervention

The executor never does a worker's job. Intervening destroys the audit record of what the worker produced, makes the result unfit for the archive, and pulls the worker's code into the executor's context, where every later message re-bills it. Use the ladder in `references/workers.md` instead.

One narrow exception. The executor may edit a completed task's artifact without asking only when all four conditions hold:

1. The task is complete and its worker is gone.
2. The defect blocks dispatch or verification of other tasks.
3. The fix is mechanical, such as moving a file, correcting scope or removing a collision, and implements no part of the task's contract.
4. Redispatching the owning task would be disproportionate.

If any condition fails, ask type 0 first. Condition 3 is the load-bearing one: it separates unblocking from doing the job.

Record every such edit: what changed, why, and that the artifact is now partly executor-authored. Add it with `taskdagger note ID TEXT`. Such an artifact is not a clean archive entry and must not be saved as one.

- Never fix worker output yourself; let the agents handle it. Let the black box be black.
