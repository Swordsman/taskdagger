"""Independent review r6c repros: behaviour carried from v2 and fidelity to type 0's rulings.
Each test is expected to FAIL until its finding is fixed."""
import re
import subprocess
import sys
from pathlib import Path

import pytest
import hy  # noqa: F401
from taskdagger import wash, lint_provenance, workorder
from taskdagger.wash_presets import v2_wash
from taskdagger.manifest import defaults
from taskdagger.diag import Diagnostic, format_text
from taskdagger.loader import load_texts

ROOT = Path(__file__).resolve().parents[3]
H = '(suite s :title "t" :version "1" :status draft) '
BRIEF = ('(intent-brief ib1 :thesis "A tiny calculator library." :problem "People need to add numbers." '
         ':solution-shape "One module that adds." :success-criteria ("add of 1 and 2 is 3"))\n')


def td(*args, cwd):
    return subprocess.run([sys.executable, "-m", "taskdagger", *args], cwd=cwd,
                          capture_output=True, text=True, timeout=600)


def scaffold(tmp_path):
    brief = tmp_path / "brief.tdg"
    brief.write_text(BRIEF)
    r = td("scaffold", str(brief), "proj", cwd=tmp_path)
    assert r.returncode == 0, r.stderr
    return tmp_path / "proj"


def v2_record():
    slot = wash.resolve_slot(defaults(), str(ROOT))
    return wash.start("design", "suite", "r6c", slot)


def test_v2_wash_preset_is_one_generation():
    # v2 default wash: "Read the prompt below. Run it. Let the generation go" (cbtdag references/wash.md:9);
    # the multi-pass machine is cold storage (manifest.md "Multi-pass tuning (cold storage)"); type 0:
    # "put the washing machine on ice ... point usage at a md file" (F-out-03, F-wash-01). The shipped
    # skill says the same (skill/references/wash.md:9). The preset loops passes until two are empty.
    rec, closed = v2_wash.run(v2_record(), lambda p: "1 item one plenty left\n2 item two plenty left")
    assert closed, "one generation did not close the v2-wash cycle"


def test_v2_wash_prompt_carries_no_washing_machine_notices():
    rec = v2_record()
    for i in range(12):
        rec, _ = v2_wash.run(rec, lambda p, i=i: f"1 new item {i} plenty left")
    prompt = v2_wash.pass_prompt(rec)
    assert "MACHINE HANDLES THE REST" not in prompt and "PASSES IN" not in prompt


def test_orchestrator_washes_before_any_freeze():
    # v2 orchestrator.md exit gate: wash "let it run clean before any boundary contract is frozen".
    text = (ROOT / "skill/references/orchestrator.md").read_text()
    steps = text.split("## Plan assembly", 1)[1].split("## Executable fixtures", 1)[0]
    assert steps.index("wash-start") < steps.index("freeze-contract")


def test_worker_wash_section_embeds_the_prompt():
    # v2 work_order_template.md step 11 and v3 skill/references/workers.md:92: embed the wash prompt so a
    # worker with no skill (and no taskdagger CLI) can run it.
    ctx = {"manifest": defaults(), "id": "t-x", "suite": "design"}
    body = "\n".join(workorder.sec_wash(ctx))
    assert v2_wash.read_prompt()[:80] in body


def test_fresh_scaffold_lints_as_the_skill_says(tmp_path):
    # skill/references/design-phase.md:30: "Commands run from DIR ... taskdagger lint on a fresh scaffold
    # reports zero errors and one warning per success criterion, L206". dc-fix6-A: no convention stub means L512 too.
    # Group C checks the documented counts with the root named; D's separate repro checks root discovery.
    proj = scaffold(tmp_path)
    doc = (ROOT / "skill/references/design-phase.md").read_text()
    assert "zero errors and one warning per success criterion, L206" in doc and "design/suite.tdg" in doc
    assert "L512" in doc
    r = td("--suite", "design", "lint", cwd=proj)
    assert "0 errors, 2 warnings" in r.stdout + r.stderr, r.stdout + r.stderr


def test_convention_why_must_trace():
    # Ruling 10:21 #3: a convention is adopted only if its why traces to type 0 or a real project need;
    # L521 accepts any non-blank text.
    m = load_texts({"s.tdg": H + '(convention cv-a :kind other :rule "r" :applies-to () :why "x" :by inferred)'})[0]
    assert "L521" in [d.code for d in lint_provenance.check(m)]


def test_type0_decisions_hold_only_type0_choices():
    # "Nothing the user did not say may be tagged type0" (redo brief); dc-wash-v2 is :by type0 while its
    # :why calls itself an executor decision.
    text = (ROOT / "design/spec.tdg").read_text()
    form = text.split("(decision dc-wash-v2", 1)[1].split("\n(decision", 1)[0]
    assert not (":by type0" in form and "Executor decision" in form)


def test_frozen_contract_without_freeze_record_fails(tmp_path):
    # A contract written :maturity frozen (as design/macros.tdg fn-contract, tier, build-module and
    # integration stamp every contract) never passed the gate (no review, C280), yet lint and verify-hashes
    # both exit 0; v2 and v3 say every new contract starts provisional and freezes only through the gate.
    proj = scaffold(tmp_path)
    d = proj / "design"
    (d / "c.tdg").write_text(
        '(contract c-p :level project :maturity provisional :interface (interface :description "p.") '
        ':hierarchy (contains f-x) :ordering (sequence f-x))\n'
        '(contract f-x :level function :maturity frozen :interface (interface :signature "x(a: int) -> int" '
        ':side-effects (none) :entry "m:x") :fixtures ((fixture "h" :input (:a 1) :expected-output 1) '
        '(fixture "e" :input (:a "q") :expected-error TypeError)))\n')
    suite = (d / "suite.tdg").read_text().replace('"scenarios.tdg")', '"scenarios.tdg" "c.tdg")')
    (d / "suite.tdg").write_text(suite)
    assert td("expand", cwd=d).returncode == 0
    lint = td("lint", cwd=d)
    vh = td("verify-hashes", cwd=d)
    assert lint.returncode != 0 or vh.returncode != 0, lint.stdout + vh.stdout


def test_text_diagnostic_names_its_subject():
    # `taskdagger lint` prints "-: error L601: file differs ..." with no file; v2 checks named the defect.
    d = Diagnostic("L601", "error", "file differs from re-expansion", subject="contracts/modules/t2-lint.tdg")
    assert "contracts/modules/t2-lint.tdg" in format_text(d)


def test_lint_reports_unreached_suite_file(tmp_path):
    # dc-redo-tree: an unreached .tdg is M010. plan and verify-state report it; lint, the exit-gate command,
    # does not.
    proj = scaffold(tmp_path)
    (proj / "design" / "stray.tdg").write_text('(why w-stray :term x :text "stray" :by inferred)\n')
    r = td("lint", cwd=proj / "design")
    assert "M010" in r.stdout + r.stderr, r.stdout + r.stderr
