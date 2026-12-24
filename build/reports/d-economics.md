done
UPDATED (redo build).
Files: design/skill/economics.tdg, skill/references/economics.md (regenerated view), tests/t5/test_doc_economics.py (new).
Acceptance:
- .venv/bin/python tools/run_fixtures.py d-economics: 2/2 passed
- pytest: 12 passed in 24.94s
- python3 tools/check_tdg.py: every check PASS. c-lint-rules on design/: 0 diagnostics; full built lint: info only (L103, L301). c-derive check-views on design/: clean.
Gap found and fixed: the invariant says the cost model and the why are type 0's words; the Why rule (r-economics-b3) was inferred. Replaced it with t0-econ-why, :by type0, quote 'It exists for the purpose of minimizing tool calls to prevent token burn' (cbtdag session Repository exploration and assessment, 2026-08-30, as recorded in build/review/audit-revisions-and-sessions.md). The 2026-08-31 do/don't/why/proof shape is noted in the file comment. Tests: Cost model and Why rules are type0; SKILL.md carries the do, do-not, why line pointing here.
Test file regenerated to the current contract: no word budget (dc-redo-rules); both fixture runners; the doc equals c-derive render-view of its template byte for byte; template and every rule node live in the owned .tdg; every rule renders (placed or a shown status) with its text present; type0 rules carry :quote; c-lint-rules clean for the unit's rules; headings in template order; references resolve; hygiene (ASCII only, no home paths, no repeated lines); invariant phrases.
Tree edits change the suite digest, so the digest-bearing views (FEATURES.md, errata.md, plan-summary.md, gate-sweep.md, prose/) were re-rendered with c-derive write-views in a separate commit; after merging, re-run write-views rather than merging those files by hand. design/suite.aimpack was not regenerated.
