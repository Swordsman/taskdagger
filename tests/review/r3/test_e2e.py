"""REVIEW-r3 CLI repros. Each case in run.sh exits 0 once the defect is fixed."""
import os, shutil, subprocess, pytest
HERE = os.path.dirname(os.path.abspath(__file__))
CASES = {1: "dragonglass unqueryable", 2: "freeze before init loses chunks", 3: "init --force drops freezes",
         4: "chunk-verify impossible via CLI", 5: "report-done evidence not recorded", 6: "contract-status ignores freeze",
         7: "frozen contract edit undetected", 8: "aar dir split", 9: "aar-validate accepts TODO",
         10: "from-sexpr drops deps", 11: "scaffold does not lint", 12: "scaffold layout differs from docs",
         13: "multiedit docs wrong", 14: "help lists no commands", 15: "stray tdg breaks view", 16: "completion-report ignores unverified chunk"}
SEV = {1: 1, 2: 2, 3: 2, 4: 3, 5: 3, 6: 4, 7: 5, 8: 6, 9: 7, 10: 8, 11: 9, 12: 9, 13: 11, 14: 12, 15: 14, 16: 3}
FIXED = set(CASES)  # every r3 defect fixed (areas A, B, C): kept as regression tests
need = pytest.mark.skipif(shutil.which("taskdagger") is None, reason="taskdagger not on PATH")
@need
@pytest.mark.parametrize("n", sorted(CASES), ids=[CASES[k] for k in sorted(CASES)])
def test_case(n, request):
    if n not in FIXED:
        request.node.add_marker(pytest.mark.xfail(strict=True, reason=f"REVIEW-r3-{SEV[n]}"))
    r = subprocess.run(["bash", os.path.join(HERE, "run.sh"), str(n)], capture_output=True, text=True, timeout=300)
    assert r.returncode == 0, r.stdout + r.stderr
