# Build briefing: taskdagger v3

Source of truth: design/plan.tdg (c-taskdagger ordering). Work orders: build/workorders/ (index.md lists every unit with wave, tier and owned paths). Regenerate with `python3 tools/workorder.py` after any design change.

## Shape
73 units: 51 build, 11 docs, 10 integration, 1 scaffold. One chunk per tier; 8 top-level waves; t4's three chunks run in parallel.

| Wave | Chunk | Units | Inner waves (par groups) |
|---|---|---|---|
| 1 | c-t0 | 8 | k-skeleton; (c-nodes c-fsutil); (c-reader c-diag); c-writer; c-hyreader; i-t0 |
| 2 | c-t1 | 5 | c-vocab; c-model; c-loader; c-fixtures; i-t1 (fully sequential) |
| 3 | c-t2-lint | 7 | (5 lint passes); c-lint; i-t2-lint |
| 4 | c-t2-contracts | 7 | (c-hashing c-freeze-checks c-graph); (c-maturity c-freeze-assembly); c-freeze; i-t2-contracts |
| 5 | c-t3-plan | 5 | c-plan; (c-plan-check c-seams c-readiness); i-t3-plan |
| 6 | c-t3-exec | 5 | c-manifest; c-state; (c-store c-archive); i-t3-exec |
| 7 | c-t4-docs, c-t4-legacy, c-t4-work | 6+4+6 | each: parallel builds, then one, then its integration |
| 8 | c-t5-surface | 20 | (4 handlers, multiedit, package); doclint; commands-suite; cli; (11 docs); i-t5-surface |

Peak parallelism: 11 docs workers in t5; otherwise 2 to 5. Cost profile: moderate per unit (one module plus tests each); highest in wave 8.

## Noteworthy jobs
- Bottleneck: k-skeleton. Owns the dependency closure (hy==1.3.1, pytest) and pyproject; nothing builds before it. After it lands, rerun `sh tools/venv.sh` to editable-install the package.
- Bottleneck: c-cli and c-doclint in t5; the 11 docs tasks wait on doclint.
- Milestone: c-fixtures (t1). tools/run_fixtures.py is the bootstrap stand-in; i-t1 should show both runners give the same verdicts on t0 and t1 fixtures (check by hand: no design fixture asserts this). After i-t1, prefer the real runner.
- Milestone: i-t2-lint. The built lint replaces tools/check_tdg.py as the gate (fixture "agrees with bootstrap checker").
- Large: c-freeze-checks (12 contracts), c-state (11), c-wash (10), c-manifest (9). Higher retry odds.
- Unusual constraints: c-multiedit stays standalone Python (dc-multiedit-python). Docs tasks get read-only design sources in their orders.
- Shared paths between parallel units (first in plan order owns; the other reads and must wait or report stuck): tests/adapters/lint_common.hy (c-lint-contract; read by the other 4 lint passes), tests/data/t3/plan-check-clean and plan-low-metric (c-plan-check; c-seams), tests/data/t4/sift-dag.json (c-aliases; c-bridge), tests/data/t4/absent (c-render; c-aar, c-wash), tests/data/t5/mini (c-commands-contract; the other handlers). Dispatch the owner first or have it land its shared file before siblings start.
- Cross-parallel dependencies found in contract text: c-bridge uses c-aliases (same par group in t4-legacy); c-schema-export and i-t4-docs use c-bridge (t4-legacy, parallel tier). Run t4-legacy's c-aliases and c-bridge first, or treat as stubs.

## Pause points (proposed; confirm before dispatch)
After wave 1 (k-skeleton and the reader prove the Hy toolchain), after i-t1 (runner agreement), after i-t2-lint (gate switch), before wave 8 (largest spend).

## How each worker checks its work
From the taskdagger folder, after `sh tools/venv.sh`:
1. `.venv/bin/python tools/run_fixtures.py UNIT-ID` exits 0 (all fixtures pass).
2. `.venv/bin/python -m pytest TEST-PATH` passes.
3. `python3 tools/check_tdg.py` prints PASS throughout (design/ untouched).
4. Report in build/reports/UNIT-ID.md (`done` or `stuck` first line).

## Requirement detection caveat
Requires-contracts are inferred: integration tasks get their whole tier; other units get earlier units whose contract ids, module names, function names or type names their contract text mentions. Review a work order's Requires list if a worker reports a missing dependency.
