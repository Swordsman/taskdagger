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

- In an ephemeral environment, pick one durability strategy for run state and keep it: commit it at session boundaries only, or reconstruct it on resume (init plus the freeze loop, then completion re-derived from the commit history). Either is correct; the middle ground, state that is neither committed nor reconstructable because nobody said which, forces ad-hoc calls when a container is about to be reclaimed.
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

- Set up a comm channel to remote workers before dispatch, so the build manager can call a time-out. It is rarely needed with black-box workers, but when it is needed it is needed at once, and it is far easier to set up before dispatch than during a fire. Assume type 0 wants one; they will say if not.
- Pick one network path for signalling and transfer. Where code and filesystem access exist (localhost, LAN, cloud, Tailscale), the options include sockets, a REST or other API, MCP, websockets, ngrok and a plain web server. Where none exist, type 0 copying and pasting by hand always works as the fallback.
- Before dispatching to an environment without this skill, verify the work orders really are self-contained: conventions included, write-safety guidance included where it applies, and no reference to any skill doc. A worker with nothing but its work order must be able to finish the job.
- Upload-restricted platforms: .txt is accepted almost everywhere uploads exist, .pdf usually, .md often refused (rename it to .md.txt, which works), .zip almost always refused. To move several files through such a gate, pack them as one MIME multipart container inside a .txt file (mimepack, aimpack, munpack or a hand-written container): MIME is plain text, forgiving and readable in place, far better than zip for agent workflows.
- No base64 unless the content is truly binary: base64 bloats tokens and raises the risk of a hallucinated decode.
- Never compress a container. Compression saves about 2 percent of the size and costs content that cannot be read in place, decode steps, early compactions, context rot, lost details and wasted repair time.
- On a platform with no upload at all, paste the raw container text into the chat; it is just text, so it works.
- A remote worker that dies gives no signal; it simply stops. So the dispatch record holds the dispatch time, the expected completion window (an upper bound from the task's effort estimate) and the time of the last sign of life. A worker past its window with no signal is presumed lost and is re-dispatched against the same work order, never adopted from whatever its environment holds.
- The dispatch record is also what makes accountability possible afterwards: without it, a lost worker and a task never dispatched cannot be told apart from the commit history.
- Remote wash: send the tool along, set TASKDAGGER_WASH_DIR and TASKDAGGER_WASH_ID, and return the wash record with the work.
