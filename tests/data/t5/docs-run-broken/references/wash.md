# Wash

Load this at a phase gate, before a freeze, before chunk verification, integration or an escalation, and whenever you need to recover what is already in your context. A wash surfaces what attention has not: items said early and never revisited, corrections noted but not applied, decisions whose premises shifted.

## The wash slot

The wash is a slot. The manifest's `wash.slot` picks what fills it: a prompt, a program that runs prompts, a skill, a preset, or none. taskdagger ships two presets: `v2-wash`, type 0's v2 prompt in `wash/v2-wash.md`, and `none`.

- With the v2-wash preset, read the prompt in wash/v2-wash.md, run it as written and let one generation go.
- The prompt suppresses convergence attractors: no formatting, structure or goal.
- Number every item, name once, continue until exhausted, never seek the end.
- The multi-pass washing machine is shelved.
- Never show a washed agent the wash's termination criterion; stop rules stay off agent-facing text and out of the shipped skill.
- To recover what is already in your context, run a self-wash, not grep.

## Slots

- After the generation, sort every item into slot A, B or C and act on the findings before the gate opens.
- A: real findings only; if you cannot name what breaks and where, it is not an A.
- B: considered and rejected, an actual decision.
- Watch for padding A: empty B and C mean the bar collapsed.
- Restating an earlier item in new words is not a new finding.
- C holds what you could not settle. Unsure goes in C, never in B and never on the floor: C is the queue for a fresh agent, a stronger model or a human.

## Where a wash runs

The manifest sets the wash per phase under `wash`.

- Wash before chunk verification, before integration, before escalation; a wash that will not converge may be escalated as is.
- Workers wash only when enabled; never wash a worker's work on its behalf.
- Worker sweep is narrow; anything beyond your wall is a C.
- A nested chunk washes at its own boundaries and never re-washes the parent boundary.
- Turn worker wash on per task for conventions-heavy, unfamiliar or previously burned tasks.
- A wash is the final act of each phase and runs clean, through the manifest's wash slot, before the next phase starts. Defaults: design, assembly and executor on, workers off. Address every finding before the gate opens.

## Scope

A wash is always scoped, by phase and subject.

- Pick the scope: an artifact review sweeps one artifact for defects and runs short; a session sweep covers the whole conversation for attention lapses and runs longer.

## Escalating and results

Sweep inward first, then bring type 0 something specific.

- Take systemic findings, the same kind over and over, or a phase that looks underspecified, to type 0.
- Phrase a sweep question as "is there anything important/useful/etc we're forgetting/overlooking/etc, or anything like that?"; never a find or which form that implies results exist.
