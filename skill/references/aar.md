# After-action reports

Load this at a milestone, after a failure, when work is abandoned, at completion, or at the end of a working session. After-action reports capture what happened before the context that knew it is lost. Failed and abandoned work holds the most valuable lessons and is the least likely to get a retrospective, so write reports as you go, not only at the end.

## When

| Type | Write it when |
|---|---|
| `session` | A session ends: a wave completes, work pauses, a chunk verifies. |
| `milestone` | A chunk verifies or a tier integrates. |
| `failure` | A task fails after retries, a chunk fails verification, a contract breaks, or a convention proves missing. |
| `abandonment` | Work stops before completion, for any reason. |
| `completion` | The project completes: every chunk verified and every tier integrated. |

The executor writes them. Anyone may review them. Write them at natural breaks, never mid-dispatch.

- Write milestone reports when a chunk verifies, a queue completes, and at 25, 50 and 75 percent of tasks done.

## Format

A report is a `.tdg` file holding one `aar-TYPE` form and the `finding` forms it names in `:findings`. Reports live in the AAR directory, `.taskdagger/aar/HARNESS/` under the suite root, one file per report, named by UTC stamp and id. Only reports there are compiled, and checks never scan that directory.

1. Scaffold it: `taskdagger aar-scaffold TYPE ID --harness H --file`. With `--file` the draft is written in the AAR directory and its path printed; without it the text is printed. Counts come from run state when it exists. Every other required field holds the placeholder `TODO`.
2. Replace every placeholder with what actually happened. State exact findings with evidence. Never grade with scores or pass rates; a rating tracks nothing.
3. Label a root cause as a hypothesis unless it was proven.
4. Check it: `taskdagger aar-validate FILE`. A `TODO` left anywhere is E006, so an unfilled scaffold never validates. Fix every diagnostic.

Key fields by type:

- `aar-failure`: `:failure-type` (task-failure, chunk-verification-failure, contract-drift or semantic-misalignment), `:subject`, `:what-happened`, `:root-cause`, `:recovery`, and `:convention` when a convention was missing or violated.
- `aar-abandonment`: `:reason` and `:state-left`, which says what is done, what is half done and what must not be trusted.
- `aar-completion`: counts of tasks and contracts, and `:coverage`, which separates pools whose tests merely pass from pools verified in composition.

A finding is a lesson. It states the defect, and its `:shape` states the general class of defect without this project's specifics. A finding with a `:detector`, a Python regular expression matched per line of suite text, compiles into a check:

- `taskdagger aar-compile` lists the checks compiled from every report.
- `taskdagger wash-prewash` runs them over the suite before the next wash.

Findings become checks; they are never pasted into a wash prompt. Past findings in a prompt prime the wash to repeat them instead of finding new ones.

When the defect was in taskdagger itself rather than the project, also file a GitHub issue on its repository with the command, the input and the output.

- Record, in the completion report's semantic-alignment counts, every convention that should have been declared, and feed it back into future design phases: a missed convention is the stealth anti-symmetry failure the next design phase can prevent.
- Wash records, under `wash/` in the records dir, hold each cycle's phase, subject, slot, passes with their tokens and yields, and its numbered items. The A, B and C sort happens after the generation (`references/wash.md`), so write each slot's items and the reasons into the report.
- Mine wash records for pass counts, slot balance, restatement and slot C carry-over; turn recurring categories into checks.
- On any failure, pause the rest, prove the cause, fix it, test the fix, name the reasoning error behind it and persist a guardrail to disk.
- A guardrail covers the whole class of failure, not the one instance.

## Worked example

Dragonglass was a proof-of-concept project designed under the previous version of taskdagger. Its design-gate wash is the first recorded measurement of a wash. The numbers: 37 passes; 43 items kept in slot A, 21 binned to slot B, 33 left unresolved in slot C.

The report was started with `taskdagger aar-scaffold session dragonglass-design-wash --harness claude-code`, filled in, and checked with `taskdagger aar-validate`, which reports no diagnostics:

```lisp
(aar-session dragonglass-design-wash
  :session "dragonglass-poc-design"
  :generated-at "2026-08-04T18:00:00Z"
  :harness "claude-code"
  :tasks-attempted ()
  :tasks-completed ()
  :tasks-failed ()
  :contracts-frozen ()
  :went-well "The design wash ran 37 passes. It kept 43 items in slot A, binned 21 to slot B and left 33 unresolved in slot C."
  :went-poorly "Slot C was not drained before the contracts froze."
  :unexpected "Slot C ended larger than slot B, so a third of the findings needed a human or a stronger reviewer."
  :carry-forward ("Drain slot C with a fresh reviewer before the contracts freeze.")
  :findings (f-undrained-c))

(finding f-undrained-c
  :text "Thirty-three slot C items reached the freeze without a fresh reviewer."
  :shape "Unsettled sweep items carried past a gate unreviewed."
  :severity warning)
```

What it shows:

- Slot C held a third of the items. A large slot C is a queue of known unknowns for a fresh reviewer, a stronger model or type 0. Drain it before the next freeze.
- The finding has no detector, because no regular expression over suite text catches an undrained slot C. It stays a lesson for the executor. A finding whose defect does show in text, such as a banned term or a missing field, gets a detector and becomes a check.
