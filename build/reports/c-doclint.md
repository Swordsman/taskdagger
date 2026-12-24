done
Files: src/taskdagger/doclint.hy, tests/t5/test_doclint.py, tests/data/t5/docs/{clean,no-exit,dangling,reserved,long,dup-line,unclosed-fence}.md
Acceptance: run_fixtures c-doclint 9/9 passed; pytest tests/t5/test_doclint.py 9 passed (both runners agree); check_tdg all PASS; built lint on design/: zero error/warning.
Notes:
- Requires c-package scan-reserved, which is not built in this tier slice (c-package left to a later builder). doclint imports taskdagger.package lazily and falls back to a local case-insensitive alphanumeric-token scan with the default terms {"chl"}; once package.hy exists it is used automatically. Reviewer: check the fallback can be deleted after c-package lands.
- absent.md and dup-line.md:3 in the owned list are fixture subjects, not files; not created.
- Code fences (``` or ~~~) exclude lines from headings, references, words and DL005; DL005 ignores punctuation-only lines (table rules, ---).
- References: link targets and backticked tokens starting references/ or scripts/, #anchor stripped, deduplicated.

Redo tier 5 (UNCHANGED): the c-doclint contract changed only in wording (dc-reneg-build4: references and scripts named as folder names), which the code already does (first folder references/ or scripts/). Re-verified: run_fixtures c-doclint 9/9 PASS; pytest tests/t5/test_doclint.py 9 passed (includes the c-fixtures runner); check_tdg all PASS. No code change.
