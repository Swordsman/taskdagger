#!/usr/bin/env bash
# Usage: run.sh N. Each case exits 0 when the defect is FIXED, 1 while it reproduces.
set -u; H=$(cd "$(dirname "$0")" && pwd); T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mk(){ bash "$H/mksuite.sh" "$T/s" && cd "$T/s/proj"; }
q(){ taskdagger "$@" >/dev/null 2>&1; }
case $1 in
1) # Dragonglass-style legacy dag with key-spelling conflicts: queries must return data
   DG=${DRAGONGLASS:-/home/claude/dragonglass/dag.json}; [ -f "$DG" ] || exit 0
   cd "$T"; out=$(taskdagger --dag "$DG" --json ready 2>/dev/null)
   python3 -c "import json,sys;d=json.loads(sys.argv[1]);sys.exit(0 if d['data'] is not None and d['exit']==0 else 1)" "$out";;
2) # state made by an early freeze-contract never learns later plan changes; init refuses without --force
   mk; q freeze-contract c-add
   sed -i 's/(contains c-add i-calc) :ordering (sequence c-add i-calc)/(contains c-add c-sub i-calc) :ordering (sequence c-add c-sub i-calc)/' design/contracts/calc.tdg
   sed -n '/^(contract c-add/,/artifacts/p' design/contracts/calc.tdg | sed 's/c-add/c-sub/; s/maturity frozen/maturity provisional/; s/calc\/add.py/calc\/sub.py/; s/test_add/test_sub/; s/adapters\/calc.py/adapters\/sub.py/' >> design/contracts/calc.tdg
   q plan || exit 1; q init
   taskdagger start c-sub 2>&1 | grep -q "unknown task" && exit 1; exit 0;;
3) # init --force must not silently drop freeze records
   mk; q freeze-contract c-add; q init --force
   python3 -c "from taskdagger.reader import read_file;from taskdagger.fixtures import from_data;from taskdagger.nodes import SList;n=read_file('design/.taskdagger/state.tdg')[0];s=from_data(SList(n[1:]));exit(0 if s['contracts']['c-add']['maturity']=='frozen' else 1)";;
4) # a chunk can be verified through the CLI after all its tasks complete
   mk; q plan; q init; q freeze-contract c-add; q freeze-contract i-calc
   for t in c-add i-calc; do q start $t; q report-done $t --evidence ev-$t.tdg; q complete $t; done
   q chunk-start c-core
   for n in 1 2 3 4 5 6 7; do q record-evidence --chunk c-core --check $n --evidence ev-c-core.tdg; done
   q chunk-verify c-core;;
5) # report-done evidence is recorded (completion-report counts it)
   mk; q plan; q init; q freeze-contract c-add; q start c-add; q report-done c-add --evidence ev-c-add.tdg
   python3 -c "from taskdagger.reader import read_file;from taskdagger.fixtures import from_data;from taskdagger.nodes import SList;n=read_file('design/.taskdagger/state.tdg')[0];s=from_data(SList(n[1:]));exit(0 if s['evidence'] else 1)";;
6) # contract-status agrees with freeze-contract
   mk; q freeze-contract c-add; taskdagger --sexp contract c-add 2>/dev/null | grep -q ':maturity "frozen"';;
7) # editing a frozen contract is detected by verify-hashes
   mk; q freeze-contract c-add; sed -i 's/b: int) -> int/b: int, c: int) -> int/' design/contracts/calc.tdg
   ! q verify-hashes && exit 0; ! q verify-state && exit 0; exit 1;;
8) # aar-compile sees a report filed where the docs say reports live (AAR-DIR)
   mk; mkdir -p design/.taskdagger/aar/cli
   printf '(aar-milestone m1 :milestone "x" :generated-at "2026-12-22T00:00:00Z" :harness "cli" :total-tasks 0 :completed 0 :chunks-total 0 :chunks-verified 0 :findings (f1))\n(finding f1 :text "t" :shape "s" :detector "QQQ")\n' > design/.taskdagger/aar/cli/20261222T000000Z-m1.tdg
   taskdagger aar-compile 2>/dev/null | grep -q f1;;
9) # aar-validate rejects an unfilled scaffold
   cd "$T"; taskdagger aar-scaffold milestone m1 > m.tdg 2>/dev/null; ! q aar-validate m.tdg;;
10) # from-sexpr keeps the ordering-derived dependency i-calc -> c-add
   mk; q from-sexpr design/suite.tdg --out ../d.json
   python3 -c "import json;d=json.load(open('../d.json'));t={x['id']:x['dependencies'] for x in d['tasks']};exit(0 if 'c-add' in t['i-calc'] else 1)";;
11) # scaffold output lints clean, as design-phase.md says
   cd "$T"; echo '(intent-brief ib1 :thesis "t" :problem "p" :solution-shape "s" :success-criteria ("one") :non-goals ("ng"))' > b.tdg
   q scaffold b.tdg p; cd p; q lint;;
12) # scaffold writes design/ layout the docs describe
   cd "$T"; echo '(intent-brief ib1 :thesis "t" :problem "p" :solution-shape "s" :success-criteria ("one"))' > b.tdg
   q scaffold b.tdg p; [ -f p/design/mission.tdg ];;
13) # multiedit edit as documented in tools.md (multiedit console script; paths, idx, block)
   cd "$T"; printf 'a\nb\n' > f.txt
   echo '(edits (edit :idx 0 :block 0 :start "b" :text "B"))' | multiedit edit --dry-run f.txt 2>&1 | grep -q '^+B';;
14) # top-level --help lists commands
   taskdagger --help 2>&1 | grep -q freeze-contract;;
15) # a non-suite .tdg in the root (an AAR) must not break view while lint passes
   mk; q aar-scaffold milestone m1; taskdagger aar-scaffold milestone m1 > m1.tdg; q view ascii;;
16) # completion-report must exit 1 while a chunk is unverified (executor.md)
   mk; q plan; q init; q freeze-contract c-add; q freeze-contract i-calc
   for t in c-add i-calc; do q start $t && q report-done $t --evidence ev-$t.tdg && q complete $t || exit 1; done
   ! q completion-report;;
*) echo "unknown case"; exit 2;;
esac
