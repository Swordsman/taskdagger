# r3 end-to-end session

Installed CLI only (`.venv/bin/taskdagger`), skill docs as the manual, temp dirs under /tmp/e2e. Outputs shortened. Repro builder: `tests/review/r3/mksuite.sh`; cases: `tests/review/r3/run.sh N`.

## 1. Scaffold
- `taskdagger --help`: lists options only, no commands. (F12)
- `scaffold brief.txt proj` with a prose brief: `Z003: brief does not read: forbidden character ':'`. Docs never give the brief's format; found it in a t4 fixture: `(intent-brief ID :thesis ... :success-criteria (...))`. (F9)
- `scaffold brief.tdg proj`: exit 0, writes `suite.tdg mission.tdg spec.tdg` at the root. design-phase.md says `design/mission.tdg`, `design/spec.tdg`, and "The scaffold already lints". (F9)
- `lint` on the scaffold: exit 1, 7 errors (L501 x6 scenario kinds, L510 no open-question), 5 warnings. Every diagnostic prints as `-:` with no file or line. (F9, F13)

## 2. Contracts
- Wrote spec forms, 6 scenarios, a walk, project/module/function contracts, adapters, src. `lint`: exit 0, but prints a JSON stats block (by_rule refs 14, terms 4) with no diagnostics even with `-v`. (F18)
- `contract-validate c-add`, `i-calc`: fixtures ok.
- `freeze-check c-add --explain`: C280 "no second-party review". No skill doc mentions `:review` or its syntax; found `(review :by :at)` in vocab/core.tdg. (F10)
- `freeze-check i-calc`: C201 no signature (integration contracts need a signature; undocumented).
- `freeze-contract c-add`, `i-calc`: exit 0, "maturity frozen". The .tdg file is unchanged; only `.taskdagger/state.json` changed. `contract-status` then says `provisional: 3`. (F4)

## 3. Plan
- `plan` with function contracts directly under the project: P207 "task in no chunk or in two". Needed a module contract between project and tasks; docs imply it (chunk = module contract) but no example.
- After adding module `c-core`: `plan` exit 0; chunks lists `c-core: [c-add]` while tasks put i-calc in c-core too. (F19)
- Edited c-add's frozen signature: `contract-hash` changes, `verify-hashes` `bad: 0`, `verify-state` clean, `ready` still lists c-add. (F5)

## 4. Execution
- `init`: `CE002 state exists; use --force` (state was made by freeze-contract before the module existed). (F2)
- `work-order c-add --out wo-add.md`: header "Frozen. Implement exactly these" above `:maturity provisional`. (F4)
- `archive-lookup c-add` on a miss: prints nothing. (F15)
- `complete` before start: S001, good. `start`, `report-done --evidence`, `complete` for both tasks: ok.
- `chunk-start c-core`: `{}`. `chunk-verify c-core`: `S003 unknown chunk c-core`. `expose-outputs c-core`: prints c-add anyway. `completion-report`: `complete: true`, `chunks: {}`, `evidence: 0`, `attempts: 0`, exit 0. (F2, F3)
- Copy, `init --force`: tasks and chunk now present, but both freeze records gone (state contracts provisional, hash null); i-calc stays pending after c-add completes; `blocked` prints nothing. (F2, F15)
- `report-done --evidence missing.txt`: CE004, good. `report-done --evidence bad.txt` whose content is `FAILED 1 test`: accepted. state.evidence stays `[]`. (F3)
- Re-froze, finished i-calc. `chunk-verify c-core`: `S006 lacks ok evidence for checks [1..7]`. No command records chunk evidence; no doc says how. `completion-report` exits 0 with `complete: true` and `chunks: {c-core: false}`, contrary to executor.md. (F3)

## 5. Archive and replay
- `archive-save c-add --impl-ref --work-order`: ok; `archive-list`, `archive-lookup` hit; `replay-report` c-add hit; from a second root with `--archive DIR`: hit. Without passing evidence: A001 refused. Works.

## 6. AAR and wash
- `aar-scaffold milestone m1`: prints a form with `:milestone TODO` and zero counts (state not read); files nothing. `aar-validate` on it: exit 0 with TODO left in. (F7)
- Filed the report under `.after-action-reports/cli/STAMP-m1.tdg` as aar.md says: `aar-compile` prints nothing, `wash-prewash` 0 findings. Copied to `.taskdagger/aar/`: compiled, prewash matched, including the AAR file itself. (F6, F17)
- A report written in the suite root (natural reading of "a .tdg file") breaks `view ascii` and `suggest-chunks` with M005 while `lint` and `render-docs` pass. (F14)
- `wash-start --phase design --about suite`, `wash-prompt`, `wash-collect` (free text, 0 items parsed, state dry), `wash-load`: ok. `wash-status`: prints nothing. (F15)

## 7. Docs and bundle
- `render-docs`: 8 files; `--check` clean. `cite-verify --offline`: clean. `schema-export`: 48 KB. `manifest-check`, `package --check`: clean.

## 8. Legacy bridge and migrate
- `from-sexpr contracts/calc.tdg --out dag.json`: writes the file, then M003 no suite header, exit 1.
- `from-sexpr all.tdg` (whole suite) with `--out` outside the root: CS002. Inside the root, a `.tdg` output is then loaded as part of the suite. (F14)
- dag2.json: i-calc `dependencies: []` (the ordering edge is lost), `contracts: []`, no fixtures. `to-sexpr` back: 0 fixtures, i-calc kind build (was integration), all provisional. (F8)
- `migrate tdag-sample.json --out m.json`: writes .tdg forms into m.json; without `--out` the .tdg is JSON-escaped inside `out`. Docs never define "tdag DAG". `migrate dag2.json`: ok. (F16)

## 9. Dragonglass
- `--dag dragonglass/dag.json` (and `TASKDAGGER_FILE`) with `status`, `queues`, `ready`, `crit-path`, `blocked`, `contracts`, `index`, `structure`, `task ID`, `completion-report`: every one exit 1, 104 `U001 conflicting spellings ...; the canonical spelling wins` errors, `--json` data null. Diagnostics go to stdout. (F1, F13)
- `to-sexpr` then query the converted suite: `ready`, `crit-path` (length 11), `status`, `contract-status` (29 frozen, 140 provisional) work. Lint: 158 errors (L401 98, L411 53). SKILL.md says convert, validate, "then go to the build". (F20)

## 10. multiedit
- tools.md example `edit --dry-run <<JSON` with `idx`/`subidx`: usage error, paths required. With a path: `ME008 entry 0 missing 'block'`. Working form: `{"idx":0,"block":0,...}`. (F11)
- `python3 -m taskdagger.multiedit` works only with the venv python; no console script. (F21)
- All-or-nothing holds. A failed marker in the second file's edit is reported as `idx:0`. (F11)
