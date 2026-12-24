# r3 end-to-end rerun (after fix round C)

Rerun of the lifecycle in build/review/r3-e2e.md with the installed `taskdagger` console script (the package's editable install in .venv) in a fresh temp dir, using only commands the skill docs name. Script: the commands shown below, in order; outputs cut to their first lines. The same journey is automated as i-t5-surface "documented lifecycle" (tests/adapters/t5_lifecycle.hy).

Result: every step gives its documented outcome. Expected non-zero exits: CE007 (failing Evidence refused), completion-report exit 1 and S006 before chunk evidence, E006 on the unfilled AAR draft, CC008 after editing a frozen contract.

Findings left open (not defects in area C's contracts):
- `--dag FILE` run inside a suite directory reads that directory's run state, so the legacy query also syncs against it and prints S027 warnings for the suite's tasks (step 14). Data is still right. Legacy state living at the root is the frozen c-cli layout; worth a design look.
- Module and project contracts do not pass the freeze gate (no signature, side effects or fixtures); orchestrator.md Freezing now says to freeze function contracts and leave structure contracts provisional.
- aar-scaffold milestone fills task counts from state but chunk counts stay 0 (c-aar state-counts has no chunk fields).
- After editing frozen c-add, no task shows blocked because its dependants had already completed; `broken` lists c-add.

## Transcript

```text
## 1. Scaffold
$ taskdagger scaffold brief.tdg proj
design/suite.tdg
design/mission.tdg
design/spec.tdg
design/scenarios.tdg
[exit 0]

$ taskdagger lint
0 errors, 1 warnings
-: warning L206: no what serves this why
[exit 0]

## 2. Author spec, contracts (orchestrator.md Freezing worked set), code, Evidence
$ taskdagger lint
0 errors, 1 warnings
-: warning L415: 1 contains children, outside the size band
[exit 0]

$ taskdagger contract-validate c-add
{"detail": "", "label": "happy", "ok": true}
{"detail": "", "label": "bad type", "ok": true}
[exit 0]

## 3. Freeze (tree, contract-status, ledger)
$ taskdagger freeze-contract c-add
{
 "contract": "c-add",
 "hash": "a88dc7fdf6602c05",
 "maturity": "frozen"
}
[exit 0]

$ taskdagger freeze-contract i-calc
{
 "contract": "i-calc",
 "hash": "b564a451b6727728",
 "maturity": "frozen"
}
[exit 0]

$ grep -n :maturity frozen design/contracts/calc.tdg
7:(contract c-add :level function :maturity frozen :for (wt-add) :review (review :by "type 2 reviewer" :at "2026-12-22")
11:(contract i-calc :level function :maturity frozen :for (wt-add) :review (review :by "type 2 reviewer" :at "2026-12-22")
[exit 0]

$ taskdagger contract-status
{
 "frozen": 2,
 "provisional": 2
}
[exit 0]

$ cat .taskdagger/freezes.json
{
 "c-add": {
  "at": "2026-12-22T22:34:25Z",
  "by": "cli",
[exit 0]

## 4. Plan
$ taskdagger plan
{
 "chunks": {
  "c-core": [
   "c-add",
   "i-calc"
  ]
 },
 "project": "c-calc",
 "tasks": {
  "c-add": {
   "chunk": "c-core",
   "deps": [],
   "tier": "c-core"
  },
  "i-calc": {
   "chunk": "c-core",
   "deps": [
    "c-add"
   ],
   "tier": "c-core"
  }
 },
 "tiers": [
  "c-core"
 ]
}
-: info P211: effort absent
-: info P211: effort absent
[exit 0]

## 5. Plan edit, sync, init --force
$ taskdagger init
{
 "c-add": "ready",
 "i-calc": "pending"
}
[exit 0]

$ taskdagger ready
c-add
c-sub
[exit 0]

$ taskdagger task c-sub
{
 "artifacts": [
  "src/calc/sub.py",
  "tests/adapters/sub.py"
 ],
 "chunk": "c-core",
 "deps": [
  "c-add"
 ],
 "id": "c-sub",
 "kind": "build",
 "status": "ready",
[exit 0]

$ taskdagger sync
state synced
[exit 0]

$ taskdagger freeze-contract c-sub
{
 "contract": "c-sub",
 "hash": "01f445087a6300fe",
 "maturity": "frozen"
}
[exit 0]

$ taskdagger init --force
{
 "c-add": "ready",
 "c-sub": "ready",
 "i-calc": "pending"
}
[exit 0]

$ python3 -c import json;print({k:v['maturity'] for k,v in json.load(open('.taskdagger/state.json'))['contracts'].items()})
{'c-add': 'frozen', 'c-calc': 'provisional', 'c-core': 'provisional', 'c-sub': 'frozen', 'i-calc': 'frozen'}
[exit 0]

## 6. Work order header vs :maturity
$ sh -c taskdagger work-order c-add | grep -n -A1 '^## Contract$'; taskdagger work-order c-add | grep -m1 ':maturity'
17:## Contract
18-Frozen. Implement exactly these; they are the whole specification.
  :maturity frozen
[exit 0]

## 7. Tasks with evidence
$ taskdagger start c-add
{
 "c-add": "in_progress"
}
[exit 0]

$ taskdagger report-done c-add --evidence ev/fail.json
-: error CE007: evidence reports failure: ev/fail.json
[exit 1]

$ taskdagger report-done c-add --evidence ev/ok.json
{
 "c-add": "in_progress"
}
[exit 0]

$ taskdagger complete c-add
{
 "c-add": "completed"
}
[exit 0]

$ taskdagger start c-sub
{
 "c-sub": "in_progress"
}
[exit 0]

$ taskdagger report-done c-sub --evidence ev/ok.json
{
 "c-sub": "in_progress"
}
[exit 0]

$ taskdagger complete c-sub
{
 "c-sub": "completed"
}
[exit 0]

$ taskdagger ready
i-calc
[exit 0]

$ taskdagger start i-calc
{
 "i-calc": "in_progress"
}
[exit 0]

$ taskdagger report-done i-calc --evidence ev/ok.json
{
 "i-calc": "in_progress"
}
[exit 0]

$ taskdagger complete i-calc
{
 "i-calc": "completed"
}
[exit 0]

## 8. Chunk evidence, chunk-verify, completion-report
$ taskdagger completion-report --json
{"data": {"chunks": {"c-core": false}, "complete": false, "tasks": [{"attempts": 0, "evidence": 1, "id": "c-add", "status": "completed"}, {"attempts": 0, "evidence": 1, "id": "c-sub", "status": "completed"}, {"attempts": 0, "evidence": 1, "id": "i-calc", "status": "completed"}]}, "diagnostics": [], "exit": 1}
[exit 1]

$ taskdagger chunk-verify c-core
-: error S006: c-core lacks ok evidence for checks [1, 2, 3, 4, 5, 6, 7]
[exit 1]

(record-evidence --chunk c-core --check 1..7 --evidence ev/ok.json)
$ taskdagger chunk-verify c-core
{
 "c-core": "verified"
}
[exit 0]

$ taskdagger completion-report --json
{"data": {"chunks": {"c-core": true}, "complete": true, "tasks": [{"attempts": 0, "evidence": 1, "id": "c-add", "status": "completed"}, {"attempts": 0, "evidence": 1, "id": "c-sub", "status": "completed"}, {"attempts": 0, "evidence": 1, "id": "i-calc", "status": "completed"}]}, "diagnostics": [], "exit": 0}
[exit 0]

## 9. Archive and replay from a second root
$ taskdagger archive-save c-add
{
 "contract": "c-add",
 "short-hash": "a88dc7fdf6602c05"
}
[exit 0]

$ taskdagger archive-lookup c-add
hit: c-add a88dc7fdf6602c05 in ./.taskdagger/contract-archive
[exit 0]

$ sh -c cd ../second && taskdagger replay-report --archive ../proj/.taskdagger/contract-archive
{"task": "c-add", "verdict": "hit", "verify-chunk": true}
{"task": "c-sub", "verdict": "miss", "verify-chunk": true}
{"task": "i-calc", "verdict": "miss", "verify-chunk": true}
[exit 0]

## 10. AAR
$ taskdagger aar-scaffold milestone m1 --file
.taskdagger/aar/cli/20261222T223434Z-m1.tdg
[exit 0]

$ taskdagger aar-validate .taskdagger/aar/cli/20261222T223434Z-m1.tdg
-: error E006: field m1 milestone is still the scaffold placeholder
[exit 1]

$ taskdagger aar-validate .taskdagger/aar/cli/20261222T223434Z-m1.tdg
[exit 0]

$ taskdagger aar-compile
Check(finding='f1', pattern='QQQ-MARK', severity='warning', files=())
[exit 0]

$ taskdagger wash-prewash
{
 "findings": 1
}
-: warning E010: finding f1 matches design/spec.tdg:16
[exit 0]

## 11. Wash
$ taskdagger wash-start --phase blueprint --about plan
{
 "about": "plan",
 "id": "cli-blueprint-1",
 "items": 0,
 "passes": 0,
 "phase": "blueprint",
 "state": "open",
 "tokens": 0
}
[exit 0]

$ sh -c taskdagger wash-prompt cli-blueprint-1 1 | head -3
Scope: phase blueprint, about plan.
Write one item per line, starting with A:, B: or C:.
A: a real finding, pointing at the exact place (a `backquoted` id, a path or a suite id).
[exit 0]

$ taskdagger wash-collect cli-blueprint-1 pass1.txt --tokens 10
{
 "about": "plan",
 "id": "cli-blueprint-1",
 "items": 0,
 "passes": 1,
 "phase": "blueprint",
 "state": "dry",
 "tokens": 10
}
[exit 0]

$ taskdagger wash-load cli-blueprint-1
{
 "about": "plan",
 "id": "cli-blueprint-1",
 "items": 0,
 "passes": 1,
 "phase": "blueprint",
 "state": "dry",
 "tokens": 10
}
[exit 0]

$ taskdagger wash-status
no worker-phase washes
[exit 0]

## 12. Docs
$ taskdagger render-docs
contracts/c-core.md
decisions.md
glossary.md
mission.md
plan.md
scenarios.md
spec.md
walkthrough.md
[exit 0]

$ taskdagger render-docs --check
docs up to date
[exit 0]

## 13. Conversions
$ taskdagger from-sexpr all.tdg --out ../out/d.json
../out/d.json
[exit 0]

$ taskdagger to-sexpr ../out/d.json --out ../rt/back.tdg
../rt/back.tdg
[exit 0]

$ sh -c taskdagger plan --json | python3 -c 'import json,sys;print(json.load(sys.stdin)["data"]["chunks"])'; cd ../rt && taskdagger plan --json | python3 -c 'import json,sys;print(json.load(sys.stdin)["data"]["chunks"])'
{'c-core': ['c-add', 'c-sub', 'i-calc']}
{'c-core': ['c-add', 'c-sub', 'i-calc']}
[exit 0]

$ taskdagger migrate tdag.json
(suite legacy :title "" :version "legacy" :status draft)
(contract "project:legacy" :level project :maturity provisional :hierarchy (contains a b) :references (refs (bind (from a :port done) (to b :port done))) :meta (meta :legacy "{\"$absent\":[\"epic\"]}"))
(contract "edge:a:b" :level function :maturity provisional :type interface :interface (interface :description "b consumes from a: no shared artifacts" :side-effects (none)) :fixtures ((fixture "happy" :input (json "{\"artifacts\":[]}") :expected-output (json "{\"accepted\":true}") :auto-generated true) (fixture "missing input" :input (json "{\"artifacts\":[]}") :expected-error "MissingArtifact" :auto-generated true)) :meta (meta :parties (parties :provider a :consumers (b)) :scope boundary))
(contract a :level function :maturity provisional :interface (interface :description "First") :task (task :kind build :test-path "" :artifacts ()) :meta (meta :legacy "{\"$absent\":[\"output_artifacts\",\"test_path\"],\"contract_ids\":[\"edge:a:b\"],\"metadata\":{\"contracts\":{\"provides\":[\"edge:a:b\"]}}}"))
[exit 0]

## 14. Legacy Dragonglass-shaped DAG
$ taskdagger --dag tests/data/t5/legacy/dag-conflict.json ready --json
{"data": ["a"], "diagnostics": [{"code": "S027", "message": "c-add is no longer in the plan; kept as completed", "severity": "warning", "subject": "c-add"}, {"code": "S027", "message": "c-sub is no longer in the plan; kept as completed", "severity": "warning", "subject": "c-sub"}, {"code": "S027", "message": "i-calc is no longer in the plan; kept as completed", "severity": "warning", "subject": "i-calc"}, {"code": "U001", "message": "conflicting spellings of contract_maturity; the canonical spelling wins", "severity": "warning", "subject": "contract c1 contract_maturity"}], "exit": 0}
[exit 0]

## 15. Edit a frozen contract
$ taskdagger verify-hashes
{
 "archives": [
  "./.taskdagger/contract-archive"
 ],
 "bad": 1
}
-: error CC008: frozen contract c-add edited after freeze
[exit 1]

$ taskdagger broken
c-add
[exit 0]

$ taskdagger blocked
no blocked tasks
[exit 0]

$ taskdagger verify-state
-: error CC008: frozen contract c-add edited after freeze
[exit 1]

```
