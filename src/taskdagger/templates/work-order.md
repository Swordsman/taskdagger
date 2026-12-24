# Work order template

## Contract Hash

### no-archive

Archive: not consulted; build from scratch.

### hit

Replay the archived implementation and run the fixtures against it; build only if they fail.

## Task

### no-description

see the contract below

### shared

Shared, read only (an earlier task creates them; if one is absent when you need it, report STUCK): {paths}

## Acceptance Criteria

### run-from

Run every command from the project folder, the folder that holds {suite}/.

### fixtures

1. Every fixture passes: `taskdagger --suite {suite} contract-validate ID` reports every fixture ok for each of {fixture-ids}.

### no-fixtures

1. No contract above declares fixtures; its invariants are the test basis.

### tests

2. The tests at {test-path} pass, run with the test command the Semantic Conventions give; they include every fixture above plus tests of your own.

### writes-design

3. You may write under {suite}/, only the paths listed as yours; afterwards `taskdagger --suite {suite} expand` regenerates every output the root's :outputs rows list, and `taskdagger --suite {suite} expand --check` and `taskdagger --suite {suite} lint` report no errors.

### reads-design

3. You do not edit {suite}/: `taskdagger --suite {suite} expand --check` and `taskdagger --suite {suite} lint` still report no errors.

### contracts-only

4. Your code uses only the contracts listed under Dependency Contracts and Referenced Contracts, the standard library and what the Semantic Conventions allow.

### paths-only

5. You create or modify only the paths listed as yours under Task.

## Mode

### spec-only

spec-only: the contracts are the specification: build to them and report which fixtures you ran.

### validated

validated: every fixture of the contracts above must pass before you report done.

### enforced

enforced: every fixture and every test must pass, chunk verification gates on them, and your report carries the acceptance commands' output.

### other

{mode}: see the manifest's enforcement settings.

## Contract

### intro

Frozen. Implement exactly these; they are the whole specification.

## Dependency Contracts

### none

No dependency contracts.

## Fixtures

### intro

Every fixture must pass.

### none

No fixtures are declared; the contract's invariants are the test basis.

## Semantic Conventions

### none

No semantic conventions apply to this contract.

### disagree

Where a convention and a contract in the work order disagree, the contract governs, and the disagreement is a defect in one of them: report stuck rather than resolving it yourself, because a silent resolution hides the defect until integration.

## How-Nots

### none

No recorded how-nots apply.

## Composability Requirements

### lines

Composability is structural, not cosmetic: single responsibility, independently testable, dependencies injected, state separate from computation, helpers extractable. The contract is the complexity budget.

## Testing Requirements

### lines

Tests are part of this task, not a follow-up: the task is not done until they pass. They cover only this task's own artifacts ({artifacts}).

Test scope: assert over your own artifacts only. Do not scan directories other tasks will write into: a test that asserts the exact contents of a shared directory fails the moment a later task adds a file. Where you own a repo-wide invariant (a layout contract), assert the invariant (superset, boundary), not a snapshot of current contents.

The contract fixtures are the floor of your test suite, not the ceiling: beyond them, write unit tests for internal correctness, meaning state transitions, side effects, sub-component interactions and semantic alignment with the conventions.

Prefer tests that set up a realistic condition with exactly one provably correct outcome, so any deviation, from any failure mode anticipated or not, registers as a failure: one correct alignment state, infinitely many detectable wrongs. Avoid tests that only check whether one specific thing went wrong one specific way.

## Write Safety

### existing

These artifacts already exist:

### writes-design

You write under {suite}/: change only the design paths listed as yours, and regenerate every generated file with `taskdagger --suite {suite} expand`, never by hand.

### rules

Write existing files atomically: write a temporary file, then rename it.

If write, swap and cleanup fit in one tool call, write atomically everywhere. If the swap needs a separate call, use atomic writes strategically: every tool call re-sends your whole context, so a separate swap roughly doubles the write's token cost; weigh your token, quota and context situation first.

For a very large write that quota or tokens could cut off midway, split it into several smaller appends or parts, so an interruption loses one part, not the whole operation.

## Wash

### intro

Worker wash: passing tests is not finished; sort into A, B, C; stay inside your own patch; a hunch about anything beyond it is a C.

### slot

The wash slot is {slot}.

### preset

Run the prompt below exactly as written and let one generation go:

### prompt

Run the prompt below exactly as written:

### prompt-missing

The prompt file {path} is missing; report STUCK and say so.

### skill

Load the skill {name} and run its wash.

### program

The wash is run by the program {entry}; ask the executor for its prompt.

### groups-intro

Sort what the wash surfaces into three groups:

### groups

A, stuff you actually found: real findings, things actually wrong. A made-up finding is worse than useless: it sends the next pass chasing a ghost. If you cannot name what breaks and where, it is not an A.

B, stuff you looked at and ruled out: an actual decision, you looked and concluded no. Recording it means nobody chases it twice, and it shows the sweep really ran.

C, stuff you could not settle, and anything else worth recording. Unsure goes in C, never in B and never on the floor: C is the queue for a fresh agent, a stronger model or a human.

### own-patch

Stick to your own patch. You cannot see the rest of the project, so nothing out there can be an A of yours; a hunch that genuinely worries you is a C.

## Drone Execution

### default-provider

the executor's default

### default-rounds

provider default

## Warm Start

### verdict

Archive verdict {verdict}: start from the archived entry {entry} and re-verify everything.

### patch

Patch the previous implementation to satisfy the current contract rather than rebuilding from scratch.

## Source Material

### intro

Write from the suite itself; read each file whole, one call per file. The suite's .tdg files win over any rendered view.

### siblings

Sibling documents other tasks write (read only, never edit): {paths}

## Files

### none

No artifact or dependency files exist yet.

### tree-alone

This order is generated from the tree alone, so it lists no file: read each artifact before you change it.

## Spec Citations

### none

No spec nodes are cited.

## Completion Protocol

### intro

Report exactly one of:

### done

- DONE: a summary of what you built, the tests you ran and their result.

### stuck

- STUCK: every blocker you found, not just the first, each with what you tried.

### enforced

Paste the acceptance commands' output into the report.

### wash

Wash before you report, DONE or STUCK alike: a STUCK report spends executor attention, so it should be the real list.

### drone

Also report the execution mode and the number of round trips.

### report-file

If the Semantic Conventions name a report file, write the report there.
