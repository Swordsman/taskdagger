# Verification

Load this when deciding who writes a task's tests, when a verification probe disagrees with a green task, and when a worker's harness dies or reports failure. The build loop that runs these checks is in `references/executor.md`.

A task is done when evidence shows it meets its contract, never when its author says so. Contract fixtures prove the interface; unit tests prove internal correctness. Neither substitutes for the other. Tests ship with the task. Who writes them is a separate, dispatch-time decision.

## Adversarial verification

One agent writing both the code and its tests encodes the same misreading in both, and the suite goes green. Splitting the roles breaks that shared misreading. In one measured build, a separate test author caught real bugs in 4 of 7 tasks, including a cancellation signal that was created and never wired to the request: abort logic that looked right and did nothing.

The pattern:

- The test author works from the contract, its fixtures and the acceptance criteria only.
- The test author never sees the implementation. This no-peeking property is the whole point; a test author who peeks brings the shared misreading back.
- The implementer never sees the hidden tests before handing in.

Generate the work order with `taskdagger work-order ID`, then give the test author a copy without any implementation paths or prior artifacts.

Apply the split where the evidence points, because it costs a second agent per task:

- Mechanisms that can be built and stay inert: lifecycles, cancellation, cleanup, signal wiring.
- Anything security-critical or ordering-critical.
- Contracts that are semantically subtle rather than mechanically fixtured.

Where a full split is unaffordable, ask of each test: "What would have to break for this test to fail, and can the test's inputs reach that?" One line per test catches the tests that cannot fail.

A pilot and drone pair is one way to get the split, with a cost saving (`references/workers.md`). The principle applies equally to two type 2 workers and no external model.

- Unit-test all non-ephemeral code before its first use: run the test on purpose, never be the test by accident.
- Independence rules (the decomposer is not the judge, the test author is not the implementer) yield when only one agent exists; no absolute may block the work.

## Probes

A verifier's probe can be as wrong as the code it checks. Probes are not privileged.

- A probe that fails against a task reporting green is a claim to check, not a defect to report.
- Validate the probe against the contract's own fixtures first. If the probe disagrees with the fixtures, the probe is wrong.
- Only a probe that agrees with the fixtures and still fails the implementation is a finding. Record it with the probe, the input and the output.

The same holds for the executor's own scripts: its filtering and selection logic drives dispatch, so check it against the plan before trusting it.

## Harness failures

A failed harness is not a failed task. Environments kill workers for reasons unrelated to the work: quota, reclaimed containers, restarts.

- A worker killed by its environment may have produced working output. A worker that reported done may not have. Run the tests before redispatching.
- Resume from the worker's transcript wherever work survived, instead of starting over.
- Never mark complete what was not reported. Output on disk is not evidence. Record done only through `taskdagger report-done ID --evidence FILE`.
- When the harness failed and the task did not, do not call `taskdagger fail`. Use `taskdagger note ID TEXT` to record what happened, then redispatch or resume.

Quarantine partial artifacts. A killed worker's half-written files must not sit where repo-wide gates collect them, or the next verification measures debris. Move them aside, or scope the gate to exclude them, before the next lint, test run or chunk verification. Record the quarantine with `taskdagger note ID TEXT`.
