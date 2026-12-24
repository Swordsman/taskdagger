# Handoff

Load this when work moves to another session, another harness or another machine: a session ending, a build resuming, or workers running outside the executor's environment. The build loop is in `references/executor.md`.

The rule behind both sections: the tree and the state file carry the work. Conversation history does not.

## Session handoff

A new session must be able to resume from disk alone. Leave it three things:

1. The state file: `state.tdg` in the records dir the root names (default `.taskdagger/`). It is the single live record of task and chunk status, evidence and events. Write it only through `taskdagger` commands, which lock it and check its revision.
2. The last revision: the state's revision counter and the last commit, so the next session can tell whether anything moved since.
3. The next command: the exact `taskdagger` command to run next, such as `taskdagger ready` or `taskdagger chunk-verify ID`.

Write these in a short handoff note committed beside the suite. Conventions for that note:

- One live location for state. A README is not status.
- Declare assumptions the next session cannot see, each marked as an assumption.
- Every path and reference in it resolves from the suite root. No home paths.
- Mark the note retired when its work completes, so no one resumes from a stale note.
- When two notes disagree, the newer one says so at its end and names the older one it replaces.

The receiving session starts by checking, not trusting: `taskdagger verify-state`, `taskdagger status`, then the next command. A claim in the note that state does not back is unverified.

- Pick one durability strategy (commit at session boundaries, or reconstruct) and keep it.
- Stop once the plan is ready, so the build runs in a fresh session without old context; the plan carries everything it needs.
- A handoff bootstraps the next session: what it will need, the priorities, and pointers to anything it might want.
- File decisions to disk before acting on them, so a compaction loses nothing.

## Distributed execution

Distributed execution moves tasks to workers in other environments: another harness, another model provider, another machine. Frozen contracts make this safe, because a worker needs only its work order.

What transfers: the suite plus state. Never chat history.

- To a worker: its work order, from `taskdagger work-order ID --out FILE`, plus any stub or required implementation paths it names. Nothing else.
- To another executor: the whole suite and the state file. Pack the suite as one aimpack MIME text when the platform restricts uploads; it unpacks with munpack.
- Back from a worker: its artifacts, its test output as an evidence file, and its done or stuck report.

Before dispatching elsewhere, take in the environment:

- What it can run: language, packages, network, file upload limits.
- Whether the skill is available there. If not, the work order must stand alone, and it is built to.
- How results come back, and through which channel the executor will hear about progress.

Lost-worker detection. A remote worker that goes quiet is not finished. `taskdagger stalled --minutes N` lists in-progress tasks with no event in N minutes. Ask the worker, then redispatch against the same work order if it is gone.

Received results go through the same gate as local ones: `taskdagger report-done ID --evidence FILE`, then `taskdagger complete ID`, then chunk verification. A remote result is never trusted on its report alone.

- Set up a comm channel proactively; assume type 0 wants one.
- Network options; manual copy-paste always works as a fallback.
- Verify work orders really are self-contained (conventions, write safety, no skill references) before dispatch to a skill-less environment.
- Upload limits: .txt everywhere, rename .md to .md.txt, zip usually refused.
- No base64 unless content is binary.
- Never compress.
- With no upload, paste the container into chat.
- Dispatch record: timestamp, expected window, last signal.
- The dispatch record separates a lost worker from a never-dispatched task.
- Remote wash: send the tool along, set TASKDAGGER_WASH_DIR and TASKDAGGER_WASH_ID, and return the wash record with the work.
