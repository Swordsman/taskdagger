done
UPDATED (redo build).
Files: design/skill/tools.tdg, skill/references/tools.md (regenerated view), tests/t5/test_doc_tools.py.
Acceptance:
- .venv/bin/python tools/run_fixtures.py d-tools: 2/2 passed
- pytest: 14 passed in 24.00s
- python3 tools/check_tdg.py: every check PASS. c-lint-rules on design/: 0 diagnostics; full built lint: info only (L103, L301). c-derive check-views on design/: clean.
Tree edit (r-tools-b7, Whole suite table): added render-views, pack and unpack rows (in the frozen f-suite-handlers fixture, missing from the table); schema-export now says s-expression schema forms (c-schema-export, JSON banned); wash-start drops --budget (c-cli invariant: wash-start --phase P --about A). The table set now equals the union of the frozen handler-names fixtures; test compares against those fixtures, so it needs no CLI. Old test of tools/gen_tools_md.py replaced by a check that the second writer is gone. Multiedit example parses as (edits (edit ...)).
Design defect: c-cli invariant lists wash commands wash-start, wash-pass, wash-prewash, wash-load, wash-status, while f-suite-handlers fixture 'suite names' has wash-prompt and wash-collect and no wash-pass. The table follows the fixture (executable); the rebuilt CLI (c-t5-commands) decides, and t-tools must follow it.
Test file regenerated to the current contract: no word budget (dc-redo-rules); both fixture runners; the doc equals c-derive render-view of its template byte for byte; template and every rule node live in the owned .tdg; every rule renders (placed or a shown status) with its text present; type0 rules carry :quote; c-lint-rules clean for the unit's rules; headings in template order; references resolve; hygiene (ASCII only, no home paths, no repeated lines); invariant phrases.
Tree edits change the suite digest, so the digest-bearing views (FEATURES.md, errata.md, plan-summary.md, gate-sweep.md, prose/) were re-rendered with c-derive write-views in a separate commit; after merging, re-run write-views rather than merging those files by hand. design/suite.aimpack was not regenerated.

Renegotiated (dc-reneg-build5 item 3): the c-cli/c-commands-suite wash design defect is settled (wash-prompt, wash-collect); r-tools-b7 rows wash-prompt (ID) and wash-collect (ID OUTPUT-FILE [--tokens TOKENS]) now match the built CLI; every other row was compared with the CLI usage and matches.
