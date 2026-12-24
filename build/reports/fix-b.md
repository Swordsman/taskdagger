# fix-b (area B, t3-t4) DONE
Commits on td/fix-b: c-state/c-store (earlier builder), c-archive (earlier builder), c-workorder r2-2 (reviewed uncommitted change, kept), c-aar r3-9/r3-10/r3-20, c-scaffold r3-12, c-bridge r3-11, r3 regression flips.
Repros: r2 1-4 pass (no xfail); r3 cases 9-12 pass (xfail dropped via FIXED in tests/review/r3/test_e2e.py).
APIs for area C:
- state: apply-event sync event {"kind" "sync" "contracts" {id {maturity hash current}}}; sync-state(state plan contracts [now ready-fn]) -> #(state diags); verify-state(state plan [contracts]) gives S028; report-done takes optional "evidence" {check evidence-kind ok detail}, S018 on ok false.
- store: load-ledger(root) -> {} or {id {hash at by}}; save-ledger(root ledger) -> count; file .taskdagger/freezes.json.
- aar: AAR-DIR ".taskdagger/aar"; scaffold-aar(type id harness :now :state STATE) fills counts; validate-aar gives E006 on TODO (str, id, or list item); state-counts(state).
- scaffold: writes design/{suite,mission,spec,scenarios}.tdg, returns root-relative paths.
- bridge: tasks export metadata.kind (non-build), metadata.maturity (non-provisional), fixtures; native sexpr values export as {"$sexpr": text}; deps include derived-plan deps.
Notes: E006 also flags id placeholders (milestone TODO) and scaffold fills required (list str) with ("TODO"), so every type scaffolds to E006 only (fixture). Scaffold adds draft carry stubs (term, prior-art, convention, decision) and a stub why-not when the brief has no non-goals, so full lint shows only L206.
For C: tests/review/r3/mksuite.sh assumes the old flat scaffold layout (appends to proj/mission.tdg); run.sh case 8 still writes .after-action-reports. maturity rewrite in place is set-maturity in t5 common.hy (C).
