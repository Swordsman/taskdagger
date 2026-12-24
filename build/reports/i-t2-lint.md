STUCK (UPDATED) on i-t2-lint fixtures "own suite lints clean" and "agrees with bootstrap checker"
Files: tests/t2/test_lint_integration.py, tests/adapters/t2_lint.hy
run_fixtures i-t2-lint: 2/4 (planted defects, missing root pass). pytest: 6 passed, 2 xfailed (strict, tied to the blockers).
Adapter changes: lint-root passes :root, so the expansion rule set runs on real roots; case-texts now resolves class constants, + and str.replace (tools/test_check_tdg.py RulesTests uses self.BASE); CASE-CODES covers the provenance and rules cases (L520/L524, L530, L533; the "covered" case must report no L53x). All 8 check_tdg cases are flagged by the built lint.
Blockers (design defects; design/ frozen for builders):
1. L303 error: term wash-slot (:cat component) contains term wash (:cat protocol), design/spec.tdg:19.
2. L504 error: what wt-base (design/spec.tdg:146) has no walk validating it.
3. L504 error: what wt-expand (design/spec.tdg:151) has no walk validating it.
4. tools/check_tdg.py "outputs" reports build/workorders/c-t1/c-tree.md and index.md differ from regeneration: tools/workorder.py annotates owned paths "exists already" from disk, so creating tests/data/t1/tree/views (required by the c-tree fixture) staled the generated orders. Fix: regenerate (python3 tools/workorder.py), or make the generator not read disk.
The interim check_tdg.py does not run L303 or L504, so it cannot catch 1-3.
