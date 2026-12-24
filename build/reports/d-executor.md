done
UPDATED (redo build).
Files: design/skill/executor.tdg, skill/references/executor.md (regenerated view), tests/t5/test_doc_executor.py.
Acceptance:
- .venv/bin/python tools/run_fixtures.py d-executor: 2/2 passed
- pytest: 11 passed in 25.61s
- python3 tools/check_tdg.py: every check PASS. c-lint-rules on design/: 0 diagnostics; full built lint: info only (L103, L301). c-derive check-views on design/: clean.
Gap found and fixed: the contract invariant 'the Phase 2 loop is intent-driven ... (F-out-15, type 0)' was in no rule. Added rule t0-intent-driven (section Phase 2 loop, status type0, :by type0, :source and :quote copied from feature F-out-15 in design/features.tdg): state intent, make no tool calls for the worker, worker proposes a plan, greenlight/reject/escalate, record each decision with taskdagger note. Test checks the rule's provenance and placement.
Test file regenerated to the current contract: no word budget (dc-redo-rules); both fixture runners; the doc equals c-derive render-view of its template byte for byte; template and every rule node live in the owned .tdg; every rule renders (placed or a shown status) with its text present; type0 rules carry :quote; c-lint-rules clean for the unit's rules; headings in template order; references resolve; hygiene (ASCII only, no home paths, no repeated lines); invariant phrases.
Tree edits change the suite digest, so the digest-bearing views (FEATURES.md, errata.md, plan-summary.md, gate-sweep.md, prose/) were re-rendered with c-derive write-views in a separate commit; after merging, re-run write-views rather than merging those files by hand. design/suite.aimpack was not regenerated.
