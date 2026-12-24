# Tool-call economics

Load this when planning the tool calls of a build, a review or any long session. SKILL.md carries the short form.

## Cost model

Every tool call sends back the entire context window. A session of n calls whose context grows with each result pays for every context it resends, so its cost grows with the square of n, not with n.

## Do

- Plan the change set first, then apply every edit in one patch or script call, with the tests and the commit in the same call.
- Put independent reads in one call.
- Use multiedit for every operation it implements.

## Do not

- Do not spend a call checking what an earlier call already showed.
- Do not split one change across many small calls.
- Do not read a file in pieces with head or tail; read it whole once.

## Why

The point of batching, and of multiedit, is fewer tool calls and so less token burn: every call resends the whole context.

## Receipts

The derivation and the measured cases are in the v2 source: Swordsman/cbtdag, references/tool_call_economics.md. The token-cost comparison of Hy source against canonical text (dc-reader-choice) is recorded here when measured.
