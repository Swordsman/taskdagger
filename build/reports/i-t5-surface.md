done

# i-t5-surface (redo build, re-verified by the executor helper after dc-reneg-build6, dc-reneg-build7, dc-migrate-source)

## Fixture results
- `.venv/bin/python tools/run_fixtures.py i-t5-surface`: 8/8 pass (documented lifecycle, own suite end to end, legacy dag, bundle check, multiedit suite, tools table in sync, expansion drift caught, unknown case); the built c-fixtures runner agrees.
- tests/t5/test_integration.py: all pass; BLOCKED is empty.

## What unblocked the two earlier failures
- documented lifecycle: the CLI's `expand [--check]` (dc-reneg-build6) writes the core expansion, so a scaffolded suite with contracts lints with 0 errors using the skill docs' commands only.
- expansion drift caught: the work-orders :outputs row lost :interim (dc-reneg-build7: one work-order format, the product generator), so an edited generated order is L601 like an edited stub.

## Earlier findings, status
- Bad legacy JSON input is CS007 (dc-reneg-build6), not CL006.
- The console script puts the working directory on sys.path (dc-reneg-build6).
- Still open, not blocking: the orchestrator's worked set lints with L415 (one-module project outside the size band); r-design-phase-b7 says commands run from DIR while c-scaffold makes design/ the root.

## Files
- tests/t5/test_integration.py (BLOCKED emptied). No adapter change was needed.
