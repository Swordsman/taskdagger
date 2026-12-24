# Workers

Load this before the first dispatch, when resuming a paused build, when a worker fails or reports stuck, and when the executor is tempted to step in. It covers who does what, how work is handed out, and what to do when it goes wrong. The build loop itself is in `references/executor.md`.

## Roles

| Role | Who | Does |
|---|---|---|
| Executor | Type 1 | Coordinates the build. Reads state, dispatches, records, opens gates. Never builds. |
| Sub-executor | Type 2 | Runs a nested chunk as its own project. The parent executor is its type 0. |
| Worker | Type 2 | Builds exactly one task from its work order. Reports done with evidence, or stuck. |
| Pilot | Type 2 | A worker that drives an external model instead of writing the code itself. Writes the tests itself. |
| Drone | External model | Generates the implementation for a pilot, reached over an API. Never sees the tests. |

A pilot is a worker in every other respect: one work order in, one report out.

## Dispatch rules

For every worker:

- A worker receives its work order and nothing else. No plan, no other tasks, no state.
- A worker that cannot verify an external library symbol reports stuck. It never shims a symbol it could not verify, because a shim hides a wrong contract.
- A worker reports stuck when a contract looks wrong or unbuildable, with the contract id, the fixture and the reason. It never works around a frozen contract.

For a pilot and its drone, three requirements, each from a real failure:

- Call the drone in the foreground with an explicit client timeout. Once tokens flow, also bound the gap between tokens, because keep-alive lines keep a stalled socket busy. Retry with backoff.
- Send the request body through a heredoc. Shell inlining mangles contract text silently.
- Send the work order, the contract and the fixtures. Withhold the pilot's own tests. A drone that sees the tests removes the verification the split pays for.

The pilot owns a bounded retry, set per provider in the manifest under `drone.providers`, and reports stuck when the bound is reached. Record the mode and the round-trip count per task, so a runaway is visible.

Reach for a pilot when a task has heavy generation and objective fixtures, or when the primary quota is under pressure. A task that turns on subtle contract judgment gains most from an independent test author and least from a cheaper generator; weigh both.

- Split a large task into about five steps; commit with tests green after each, and write files atomically (temp file, then rename).

## Autonomy ladder

Workers are black boxes. The executor does not micromanage, fix "just this bit", or take over part of a task. When a worker fails or the executor is tempted to intervene, climb this ladder in order:

1. Talk to the worker. Ask what went wrong. Most problems end here.
2. Reset the task. A work order is a Markdown file and an empty folder. Wipe the output and redispatch.
3. Try a different model on the reset.
4. Try a different environment. Contracts are portable; a hard task can move somewhere cheaper or more forgiving (`references/handoff.md`).

Only past the ladder, and only with type 0's permission, consider anything more. The single exception that needs no permission is in `references/executor.md` under Intervention.

A failure makes the contract suspect. Contract workers rarely fail without outside interference, such as an exhausted quota, a killed session or an environment fault. A failure not explained by those usually means the contract is ambiguous, contradictory, unbuildable or missing a convention. Assess the contract before blaming the worker. If it is at fault, `taskdagger break-contract ID REASON`, fix it, freeze it again and redispatch. File a failure after-action report (`references/aar.md`): contract faults are the most valuable lesson the system records.

Discovery spikes. A contract can only freeze once someone knows what to write in it. When an interface depends on discovery, such as probing an external API, exploring a dataset or finding golden values for fixtures, run a small spike task first. Its deliverable is the information needed to freeze. Everything downstream then runs in parallel.

- Environment examples; ask type 0 which others exist.

## Build briefing

Before the first dispatch, and again on every resume, brief type 0. Type 0 should never learn the shape of the build by watching it happen.

Present:

- How many workers run, in how many waves. Read the waves from `taskdagger dry-run`.
- The expected cost, flagged plainly when it is high.
- Noteworthy tasks and why: milestones, large or difficult tasks, tasks under unusual constraints, bottlenecks (`taskdagger crit-path`), and optional tasks type 0 might defer.

Give no human time estimates. Agent time does not track human time. Waves, counts and dependencies describe the shape; cost describes the weight.

Collect, before dispatch:

- Pause points: milestones, wave boundaries, or before expensive tasks.
- Constraints: approval gates, budget ceilings, ordering preferences.
- External environments: whether any tasks should run elsewhere. If so, load `references/handoff.md` first.
- A channel to remote workers, when workers run elsewhere.

Then dispatch.

- Fold a comm channel into the plan, assume type 0 wants one, ask for the endpoints.
- The work order's Contract Hash section tells the worker how replay treats its result.
- A work order has fixed sections: task, acceptance, mode, provided and required contracts with status and path.
- The Conventions section lists every convention that applies, or says plainly that none apply.
- Convention vs contract: contract governs, the disagreement is a defect, report stuck rather than resolve it.
- The executor allocates each task's test path; the worker writes tests there.
- Test scope: own artifacts; repo-wide invariant as superset.
- Fixtures are the floor; add unit tests for state, side effects, sub-component interaction, semantic alignment.
- Prefer one-correct-outcome tests over tests for one specific failure.
- Write existing files atomically: write a temporary file, then rename it.
- Weigh atomic writes against tool-call cost when the swap needs a separate call.
- Split very large writes into parts so interruption loses one part.
- The work order has a Wash section only when the worker wash is on.
- Worker wash: passing tests is not finished; sort into A, B, C; stay inside your own patch; a hunch about anything beyond it is a C.
- The Chunk context section tells the worker where its task sits.
- A warm start section gives the previous implementation and what changed, for the worker to patch.
- A task that needs tests but has no test path is malformed; fix the plan before dispatch.
- Embed the wash prompt in the work order when the worker wash is on, so a worker with no skill installed can run it.
- If the replay verdict cites different conventions, treat the old implementation as a warm start only.
- Write convention-sensitive fixtures so the hash is convention-aware.
- A stuck report gets washed too, before it goes up.
- Adversarial split: implementation brief without tests, test brief without implementation; executor runs both suites and reports the intersection.
- A pilot's work order names the drone provider, its timeout and its round limit.
- Work orders are stored in the records dir under work-orders/.
- Work orders carry each cited node's why chain and source URLs, not ids alone.
- Give each worker the walkthrough steps and scenarios that exercise its task.
- Brief a capable model with everything task-specific and nothing it already knows.
- Write agent-facing prompts in human-sounding phrasing; rigid formal text reads as another AI and gets disregarded.
