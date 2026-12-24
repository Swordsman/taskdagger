# Tools

Load this for a command's exact name, arguments or purpose. Run the tools; never read their source.

The command is `taskdagger`; `python -m taskdagger` is the same.

## Commands

Every command and alias.

### Query (read-only)

| Command | Arguments | Purpose |
|---|---|---|
| `status` |  | Task and chunk status with roll-up. |
| `queues` |  | The tiers of the plan. |
| `tasks` | `[--queue QUEUE]` | Every task, or one tier's tasks. |
| `task` | `ID` | One task: status, dependencies, artifacts. |
| `ready` | `[--tier TIER]` | Tasks that may start now, in topological order. |
| `blocked` |  | Tasks that cannot start, and why. |
| `crit-path` |  | The critical path, computed from the plan. |
| `critical-path` |  | Alias of crit-path. |
| `critpath` |  | Alias of crit-path. |
| `deps` | `ID` | What a task depends on. |
| `dependents` | `ID` | Everything that depends on a task. |
| `artifacts` | `ID` | The artifacts a task owns. |
| `libs` | `[ID]` | Libraries declared by one task or all. |
| `hints` |  | Dependency hints from Phase 1.5. |
| `index` |  | A compact index of the plan. |
| `structure` |  | Dependency levels and communities. |
| `contracts` |  | Every contract with its maturity. |
| `contract` | `ID` | One contract. |
| `contract-status` |  | Maturity roll-up across contracts. |
| `frozen-boundary` |  | Frozen boundary contracts. |
| `broken` |  | Broken contracts. |
| `parallel-ready` |  | Ready tasks under parallel readiness. |
| `chunks` |  | Every chunk with its status. |
| `chunk` | `ID` | One chunk. |
| `chunk-ready` |  | Ready tasks grouped by chunk. |
| `contract-libs` |  | Declared libraries and their verification status. |
| `task-contracts` | `ID` | The contracts a task provides and requires. |
| `task-stubs` | `ID` | The stub paths planned for a task's dependencies. |
| `dry-run` | `[--mode MODE]` | Simulates dispatch waves; writes nothing. |
| `stalled` | `[--minutes MINUTES]` | In-progress tasks with no event for N minutes (default 60). |
| `completion-report` |  | Final status per task; exits 1 unless all completed or skipped. |
| `view` | `KIND [--out OUT]` | A diagram of the plan: mermaid, dot or ascii. |

### Execution state

| Command | Arguments | Purpose |
|---|---|---|
| `plan` |  | Derives the plan from the tree and checks it. |
| `init` | `[--mode MODE] [--force]` | Creates execution state. |
| `start` | `ID` | Marks a task in progress. |
| `report-done` | `ID --evidence EVIDENCE` | Records a worker's done report with its evidence file. |
| `complete` | `ID [MESSAGE]` | Completes a task; refused without a prior report-done. |
| `fail` | `ID ERROR` | Marks a task failed. |
| `skip` | `ID [--reason REASON]` | Skips a task. |
| `force-retry` | `ID` | Resets the attempts of a failed task, recorded. |
| `note` | `ID TEXT` | Adds a note to a task's event log. |
| `verify-state` |  | Checks state for consistency. |
| `chunk-start` | `ID` | Starts building a chunk. |
| `chunk-verify` | `ID` | Records a chunk's verification from its evidence. |
| `verify-chunk` | `ID` | Alias of chunk-verify. |
| `chunk-fail` | `ID REASON` | Marks a chunk failed. |
| `fail-chunk` | `ID REASON` | Alias of chunk-fail. |
| `expose-outputs` | `ID` | Makes a verified chunk's outputs visible to consumers. |
| `restart-chunk` | `ID` | Resets a failed chunk and its members. |
| `work-order` | `ID [--out OUT]` | Generates a task's work order. |
| `record-evidence` | `[--task TASK] [--chunk CHUNK] [--check CHECK] --evidence EVIDENCE [--kind KIND]` | Records one evidence file for a task or chunk check. |
| `sync` |  | Makes saved state follow the plan and contract maturity. |

### Contracts

| Command | Arguments | Purpose |
|---|---|---|
| `lint` | `[--only ONLY]` | Lints the whole tree. |
| `contract-validate` | `ID` | Checks one contract's structure and runs its fixtures. |
| `freeze-check` | `ID [--explain]` | Runs the freeze gate. |
| `freeze-contract` | `ID` | Freezes a contract that passes the freeze gate. |
| `break-contract` | `ID REASON` | Breaks a frozen contract and blocks its dependants. |
| `promote-contract` | `ID RATIONALE` | Promotes an observed contract; the rationale is required. |
| `contract-hash` | `[ID]` | Shows contract identity hashes. |
| `verify-hashes` |  | Checks recorded freeze hashes. |
| `archive-save` | `ID [--impl-ref IMPL-REF] [--work-order WORK-ORDER]` | Archives a fulfilled contract with its evidence. |
| `archive-lookup` | `ID` | Looks a contract up in the archive. |
| `archive-list` |  | Lists archived contracts. |
| `archive-info` | `HASH` | Shows one archived contract. |
| `archive-reindex` |  | Rebuilds the archive index. |
| `replay-report` |  | Shows which tasks the archive can replay. |
| `stub` | `[ID] [--all]` | Generates stubs from frozen contracts. |

### Whole suite

| Command | Arguments | Purpose |
|---|---|---|
| `render-docs` | `[--check] [--out OUT]` | Renders docs from the tree; --check reports stale files. |
| `render-views` | `[--check]` | Renders every view the root declares; --check writes nothing and reports missing or stale views. |
| `expand` | `[--check]` | Writes every output the root's :outputs rows declare, the core expansion included; --check writes nothing and reports outputs that differ, are missing or are not produced, and source under the expansion dir. |
| `package` | `[--check] [--out OUT]` | Builds the skill bundle; --check also lints every skill document. |
| `pack` | `[--out OUT] [--check]` | The whole tree in, one literal pack file out (stdout or --out PATH); --check writes nothing and reports layout warnings. |
| `unpack` | `PACK --out DIR` | A pack file in, its tree out under DIR (any path, empty or absent). |
| `schema-export` | `[--out OUT]` | Exports the vocabulary as s-expression schema forms. |
| `schema-check` |  | Checks a legacy DAG's field names. |
| `to-sexpr` | `JSON [--out OUT]` | Legacy dag.json in, .tdg out (stdout or --out PATH). |
| `from-sexpr` | `TDG [--out OUT]` | .tdg in, legacy dag.json out (stdout or --out PATH); nothing written on error. |
| `migrate` | `TDAG [--out OUT]` | A v2 dag.json, or a tdag v1.3 DAG (the predecessor's dag.json: one epic, its queues and tasks, no chunks or contracts), in; .tdg out (stdout or --out PATH). |
| `cite-verify` | `[--offline]` | Checks every claim's quote at its source. |
| `scaffold` | `BRIEF DIR` | Starts a new suite from an intent brief. |
| `suggest-chunks` |  | Proposes chunkings; advisory. |
| `manifest-check` |  | Validates the manifest. |
| `wash-start` | `--phase PHASE --about ABOUT` | Opens a wash record at a gate. |
| `wash-prompt` | `ID` | Prints the text the wash slot sends for the next pass; saves nothing. |
| `wash-prewash` |  | Runs the checks compiled from findings before a wash. |
| `wash-load` | `ID` | Shows a wash record. |
| `wash-collect` | `ID OUTPUT-FILE [--tokens TOKENS]` | Runs the next wash pass with the reply in OUTPUT-FILE as the model's answer and saves the record. |
| `wash-status` |  | Counts worker-phase washes per washer. |
| `aar-scaffold` | `TYPE ID [--harness HARNESS] [--file]` | Scaffolds an after-action report. |
| `aar-validate` | `FILE` | Validates an after-action report. |
| `aar-compile` |  | Compiles findings with detectors into checks. |

Exit codes: 0 clean; 1 on any error diagnostic; 2 for a usage error (CL001 unknown command, CL007 bad arguments).

## Global options

Accepted before or after the command.

| Option | Meaning |
|---|---|
| `--suite DIR` | The suite root. Default: `design/` when `design/suite.tdg` exists, else the current directory. Commands run from the project directory, and path arguments resolve against it. |
| `--dag FILE` | Read a legacy dag.json instead of a suite; beats `TASKDAGGER_FILE`. Both `--suite` and `--dag` is CL004. |
| `--archive DIR` | An archive to read; repeatable. Order: each `--archive`, then `TASKDAGGER_ARCHIVE` entries, then `.taskdagger/contract-archive`. Writes go to the first. |
| `--sexp` | Print one s-expression, `(result :data D :diagnostics (DIAG ...) :exit N)`. |
| `-v` | More detail. |

Set `TASKDAGGER_NOW` to a UTC time to fix the clock that `stalled` uses.

## Packaging

- Ship the skill as NAME.skill (a zip with the extension renamed), NAME.aimpack and NAME.aimpack.txt hardlinked to it, with taskdagger package. Never bundle the design suite or test projects. Commit the .skill; leave the aimpack outputs untracked.
- The plugin copy of the skill is a reflection of the built bundle: regenerate it with reflect-plugin and never edit it by hand. Its check mode reports drift.
- Docs split by audience: README.md for humans; SKILL.md, its references and llms.txt for agents. Operator notes that carry a data hazard, such as a wash stop rule, stay off the source and out of the bundle.

## Multiedit

Multiedit reads and edits files in one call. It replaces bash, read and edit for every operation it implements, on one file or many.

Run it as `multiedit COMMAND` (or `python -m taskdagger.multiedit`).

Read: `read PATH...` prints each file in ten-line blocks labelled `idx:subidx` (file place, block).

Edit: `edit PATH...` takes one s-expression of edits on standard input, `(edits (edit ...) ...)`. Each edit names `:idx` (the file's place in PATHS), `:block` (its subidx), a `:start` marker and the new `:text`. Without `:end`, the one match of `:start` is replaced; with `:end`, the span through `:end`. `:if-contains` skips an entry unless its block holds that text. Errors name the entry's list place.

```sh
multiedit read src/a.py src/b.py
multiedit edit --dry-run src/a.py src/b.py <<'EOF'
(edits (edit :idx 1 :block 2 :start "def old(" :text "def new("))
EOF
```

Rules:

- All or nothing: nothing is written unless every edit resolves.
- A marker must match exactly once in its block. No match is ME001, with the nearest lines as near misses; several matches is ME002.
- `--dry-run` prints the diff and writes nothing.
- `--work-order FILE` checks every file against the hashes in the work order's Files table and refuses the batch on any drift (ME004) or any file not listed (ME005).
- `--session ID` records each file's hash on read. `read --check` and `stale` list files changed since; `edit` refuses stale files (ME007).

File commands: `mv`, `cp`, `rm`, `mkdir [-p]`. Lookups: `grep PATTERN [-C N]`, `hash` (16-hex sha256), `wc`, `stale`.

Errors print `ME0xx: message` and exit 1.

- Write s-expressions that run and feed transforming code, never as decoration. taskdagger's own formats hold no JSON.
- multiedit replaces your bash, read and edit tools for every operation it implements, on one file or many; grep and glob are no exception.
- Read multiedit output whole; never pipe it through head or tail. Misuse fails loudly, because a misused multiedit is worse than none.
- multiedit exists to cut tool calls: every call resends the whole context, so burn grows with the square of the call count.
- The main thread never trims its own input with head or tail; delegate the reading and trimming.
