# Wash

Load this at a phase gate, before a freeze, before chunk verification, integration or an escalation, and whenever you need to recover what is already in your context. A wash surfaces what attention has not: items said early and never revisited, corrections noted but not applied, decisions whose premises shifted.

## The wash slot

The wash is a slot. The manifest, `manifest.tdg` in the records dir (default `design/.taskdagger/manifest.tdg`), picks what fills it with the setting `wash.slot`, its wash section's `:slot`:

```lisp
(manifest m :kind base :wash (wash :slot (prompt "wash/mine.txt")))
```

Slot forms: `(preset v2-wash)`, the default, type 0's v2 prompt in `wash/v2-wash.md`; `(preset none)` or `none`, no wash; `(prompt PATH [:stop ENTRY])`, a prompt file, PATH relative to the suite root; `(skill NAME [:stop ENTRY])`, a skill to load; `(program ENTRY)`, a `module:function` that runs its own prompts. A prompt or skill slot closes when its one generation is collected, unless its `:stop` entry keeps it open; a program decides for itself. `taskdagger manifest-check` validates the manifest.

- With the v2-wash preset, read the prompt in wash/v2-wash.md, run it as written and let one generation go.
- The prompt suppresses every convergence attractor: no formatting, capitalization, punctuation or structure, and no goal beyond surfacing. Each new token is generated with the whole context in view, so by item 80 items 1 to 79 are in context and the model aims past its own output instead of repeating it. The oh-wait-there's-still-more lines are attention resets: the model re-scans the whole context instead of running on momentum. The categories are seed terms that aim attention at different regions of the context: mistakes, decisions, ideas, rejected ideas, intent, realizations, concerns, paradoxes and distractions.
- The generation is a numbered list (1, 2, 3, and so on) so every item stays tractable and searchable; each item is named once and the generation moves on. It goes on until it exhausts itself: the end presents itself once every possibility is covered, so never seek or focus on the end.
- The multi-pass washing machine is shelved: no pass loop, no empty-pass count, no notices. A user who wants one slots a program.
- Never show a washed agent the wash's termination criterion; stop rules stay off agent-facing text and out of the shipped skill.
- To recover what is already in your context, run a self-wash, not grep.

## Slots

- After the generation, sort every item into slot A, B or C and act on the findings before the gate opens.
- A, stuff you actually found: real findings, things actually wrong. A made-up finding is worse than useless: it sends the next pass chasing a ghost. If you cannot name what breaks and where, it is not an A.
- B, stuff you looked at and ruled out: an actual decision, you looked and concluded no. Recording it means nobody chases it twice, and it shows the sweep really ran.
- Watch yourself for padding A, admitting everything and rejecting nothing: if B and C are always empty, your bar has collapsed and you are agreeing with yourself instead of examining anything.
- Restating an earlier item in new words is not a new finding.
- C, stuff you could not settle, and anything else worth recording. Unsure goes in C, never in B and never on the floor: C is the queue for a fresh agent, a stronger model or a human.

## Where a wash runs

The manifest sets the wash per phase in its wash section (`:design`, `:blueprint`, `:executor`, `:worker`, each true or false). From the CLI: `taskdagger wash-start --phase P --about A` opens a record and prints its id, `taskdagger wash-prompt ID` prints what the slot sends, and `taskdagger wash-collect ID FILE` records the generation's output from FILE.

- The executor's gates are anchored to artifact boundaries, not the clock: wash before a chunk verification passes (the chunk against its boundary contracts), before whole-DAG integration (the composition) and before escalating anything to type 0, so what you escalate is the real list. Each runs clean before its gate opens, with one exception: a wash that will not converge is itself grounds for escalation, and its open findings go up as they stand. The rule is do not escalate an unexamined list, not do not escalate until clean; otherwise the two rules deadlock.
- Workers wash only where the manifest enables it, default off, since fixtures and unit tests already gate them objectively. Where it is on, the worker's wash is the worker's: re-washing a worker's task on its behalf is the interference worker autonomy forbids, and where it is off, do not make up for it by washing their work yourself.
- The worker sweep is narrow by construction: what you built against what you were asked to build. You cannot see the project, the DAG or other workers' territory, so nothing out there can be an A of yours; something beyond your wall that really looks wrong is a C, because someone with wider sight should settle it.
- A nested chunk run as a sub-DAG is a full recursive project and washes at its own phase boundaries. It never re-washes the parent's frozen boundary contract: that was swept before it froze, and the frozen boundary is the recursion invariant.
- Keep the worker wash off broadly, since a wash per task multiplies the most repeated cost, and turn it on per task where semantic alignment matters more than throughput: conventions-heavy tasks, unfamiliar domains, and workers whose output has burned you before.
- A wash is the final act of each phase and runs clean, through the manifest's wash slot, before the next phase starts. Defaults: design, assembly and executor on, workers off. Address every finding before the gate opens.

## Scope

A wash is always scoped, by phase and subject.

- Pick the scope: an artifact review sweeps one artifact for defects and runs short; a session sweep covers the whole conversation for attention lapses and runs longer.

## Escalating and results

Sweep inward first, then bring type 0 something specific. Asking a person "is there anything else?" over and over ends on politeness, not substance, and hands your job to someone who did not sign up for it. Run the wash, collect the results, then ask type 0 only about the findings that need their decision.

- Take systemic findings, the same kind over and over, or a phase that looks underspecified, to type 0.
- Phrase a sweep question as "is there anything important/useful/etc we're forgetting/overlooking/etc, or anything like that?"; never a find or which form that implies results exist.
