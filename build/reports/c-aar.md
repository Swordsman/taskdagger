done
# c-aar
Files: src/taskdagger/aar.hy, tests/adapters/aar.hy, tests/t4/test_aar.py, tests/data/t4/finding-suite/spec.tdg. src/taskdagger/vocab/aar.tdg was already present from the contract drafts and is used unchanged.
Acceptance: run_fixtures c-aar 14/14 passed; c-fixtures runner agrees (in pytest); pytest tests/t4/test_aar.py 17 passed; check_tdg.py all PASS; full suite 529 passed (before c-scaffold).
Notes:
- Also imports taskdagger.reader, nodes and writer (not in Requires; used through public interfaces).
- validate-aar limits heads to aar-* and finding (V013 for anything else); read errors become one R diagnostic for the file.
- E003/E005 only fire when the numbers are ints (a V005 already covers non-ints).
- `now` accepts None (utc-now), a callable, or an ISO string; file-aar refuses a non-ISO clock with ValueError and any error-level diagnostic with ValueError.
- compile-findings walks texts in dict order; :files globs are matched with pathlib glob under the root; empty = find-suite-files.
Redo build re-verify 2026-12-23: UNCHANGED; run_fixtures c-aar 15/15, pytest tests/t4/test_aar.py 19 passed.
