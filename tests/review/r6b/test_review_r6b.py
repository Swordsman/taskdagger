"""Independent review r6b repros (tiers t3, t4, t5: code vs contracts). Each is expected to FAIL until fixed."""
import io
import os
import shutil
from pathlib import Path

import pytest
import hy  # noqa: F401

ROOT = Path(__file__).resolve().parents[3]


@pytest.fixture
def at_root(monkeypatch):
    monkeypatch.chdir(ROOT)
    return ROOT


def design_world():
    from taskdagger.expand import load_expanded
    from taskdagger.plan import derive_plan
    model, _ = load_expanded("design")
    plan, _ = derive_plan(model)
    return model, plan


def mini_copy(tmp_path):
    dst = tmp_path / "mini"
    shutil.copytree(ROOT / "tests/data/t5/mini-built", dst)
    return dst


def test_tier_can_reach_verifying_after_every_task_completes(at_root):
    # c-plan makes every nested module contract a sub-chunk; a build-module (a task whose :hierarchy holds
    # function contracts) becomes an EMPTY chunk. c-state roll-up never moves an empty chunk out of pending
    # (pending -> building needs a member) and a parent needs every child chunk verified, so no tier of the
    # project's own design can ever reach verifying, and verify-chunk is impossible.
    from taskdagger.state import new_state, apply_event
    from taskdagger.manifest import defaults
    model, plan = design_world()
    s = new_state(plan, model, defaults(), now="2026-01-01T00:00:00Z")
    for c in s["contracts"]:
        s["contracts"][c]["maturity"] = "frozen"
    for _ in range(len(plan.tasks) + 1):
        ready = [t for t, v in s["tasks"].items() if v["status"] == "ready"]
        if not ready:
            break
        for t in ready:
            for k in ("start", "report-done", "complete"):
                s, _ = apply_event(s, {"kind": k, "task": t}, plan, model, now="2026-01-01T00:00:01Z")
    assert all(v["status"] == "completed" for v in s["tasks"].values())
    assert s["chunks"]["c-t4-work"]["status"] == "verifying"


def test_work_order_section_prose_lives_in_the_tree(at_root):
    # Ruling 09:48: every work-order section comes from expanding the one tree; readable prose comes only from
    # gloss and template nodes. Rewritten for dc-fix6-b: the prose constants are gone from workorder.hy, every slot
    # block of the work-order template is the text of a rule node, the shipped copy is the template's rendering, and
    # the wash groups are the wash doc's own rules, not a copy.
    import taskdagger.workorder as wo
    from taskdagger.derive import render_template
    from taskdagger.model import field
    model, _ = design_world()
    for name in ("COMPOSABILITY", "MODES", "WASH_CATEGORIES"):
        assert not hasattr(wo, name), name
    rendered = render_template(model, "t-work-order")
    assert rendered == wo.read_template()
    rules = {f.id: str(field(f, "text")) for f in model.forms if f.head == "rule"}
    texts = set(rules.values())
    slots = wo.parse_template(rendered)
    assert [b for bs in slots.values() for b in bs if b not in texts] == []
    assert slots[("Wash", "groups")] == [rules["r-wash-6"], rules["r-wash-7"], rules["t0-unsure-c"]]


def test_work_order_files_and_write_safety_see_existing_artifacts(at_root):
    # Artifact paths are relative to the project folder (cv-build-paths; Acceptance Criteria say run from the
    # folder that holds design/), but build-context checks existence against model.root (design/), so every
    # order says "No artifact or dependency files exist yet" and drops Write Safety, though the files exist.
    from taskdagger.workorder import generate_work_order
    from taskdagger.manifest import defaults
    model, plan = design_world()
    assert (ROOT / "src/taskdagger/wash.hy").is_file()
    text = generate_work_order(model, plan, "c-wash", defaults(), None, "2026-01-01T00:00:00Z")
    assert "## Write Safety" in text
    assert "src/taskdagger/wash.hy" in text.split("## Files", 1)[1].split("## Spec Citations", 1)[0]


def test_generated_work_orders_follow_the_project_manifest(tmp_path, at_root):
    # cli work-orders-generator calls work-orders with defaults(), not the project's manifest, so the expansion
    # output (the orders workers get) says validated while `work-order` says enforced for the same task.
    from taskdagger.cli import main
    d = mini_copy(tmp_path)
    t = (d / "suite.tdg").read_text()
    t = t.replace(':records (records :dir "records"))',
                  ':records (records :dir "records")\n  :outputs ((output contracts :path "expanded" :generator c-expand '
                  ':check "x" :doc "x") (output work-orders :path "wo" :generator c-workorder :check "x" :doc "x")))')
    (d / "suite.tdg").write_text(t)
    (d / "records/manifest.tdg").write_text("(manifest base :kind base :enforcement (enforcement :mode enforced))\n")
    assert main(["--suite", str(d), "expand"], {}, io.StringIO(), io.StringIO()) == 0
    order = (d / "wo/t0/c-a.md").read_text()
    assert "## Mode\nenforced:" in order


def test_wash_records_go_under_the_roots_records_dir(tmp_path, at_root):
    # c-wash: default DIR is RECORDS/wash (cv-records). Code takes the manifest default ".taskdagger/wash"
    # literally, so a root with (records :dir "records") gets its wash records outside its records dir.
    from taskdagger import wash
    d = mini_copy(tmp_path)
    r = wash.start("design", "x", "w1", wash.resolve_slot(None, str(d)))
    assert wash.save_record(str(d), r, None, {}).startswith("records/")


def test_write_work_order_goes_under_the_roots_records_dir(tmp_path, at_root):
    # c-workorder: write-work-order writes RECORDS/work-orders/TASK-ID.md; code hard-codes .taskdagger.
    from taskdagger.workorder import write_work_order
    d = mini_copy(tmp_path)
    assert write_work_order(str(d), "c-a", "# Work Order: c-a\n") == "records/work-orders/c-a.md"


def test_v2_wash_prompt_ships_inside_the_package():
    # The default wash slot (preset v2-wash) reads skill/wash/v2-wash.md four folders above the module file.
    # pyproject package-data ships only *.hy and vocab/*.tdg, so any non-editable install (pip install of the
    # wheel) resolves the prompt outside site-packages and load/check/run of the default preset fail with
    # FileNotFoundError.
    import taskdagger
    from taskdagger.wash_presets import load_preset
    pkg = os.path.dirname(os.path.abspath(taskdagger.__file__))
    p = os.path.abspath(load_preset("v2-wash").prompt_path)
    assert os.path.commonpath([pkg, p]) == pkg


def test_help_purposes_agree_with_the_tree(at_root):
    # --help purposes are hand-written in src/taskdagger/commands/purposes.hy, a second copy beside the tree's
    # tools rows (skill/references/tools.md); they have drifted: --help still says schema-export emits JSON Schema.
    from taskdagger.cli import main
    out = io.StringIO()
    main(["--help"], {}, out, io.StringIO())
    line = [l for l in out.getvalue().splitlines() if l.strip().startswith("schema-export")][0]
    assert "JSON" not in line


def test_spec_citations_carry_a_cited_decisions_why(at_root):
    # c-workorder: Spec Citations carries each cited node's text; node-lines prints only a :text field, so cited
    # decisions and conventions appear as bare ids and their :why / :rule never reach the worker.
    from taskdagger.workorder import generate_work_order
    from taskdagger.manifest import defaults
    model, plan = design_world()
    text = generate_work_order(model, plan, "c-wash", defaults(), None, "2026-01-01T00:00:00Z")
    cites = text.split("## Spec Citations", 1)[1].split("## Completion Protocol", 1)[0]
    block = cites.split("- dc-wash-v2\n", 1)[1].split("\n- ", 1)[0]
    assert "The wash doc is type 0's v2 wash prompt" in block


def test_text_mode_diagnostic_names_its_subject(at_root):
    # c-cli text mode prints each diagnostic through format-text, which shows FILE:LINE or "-" but never the
    # subject, so a plan prints "-: info P211: effort absent" once per task with no way to tell which task.
    from taskdagger.cli import main
    err = io.StringIO()
    main(["--suite", "tests/data/t5/mini", "plan"], {}, io.StringIO(), err)
    p211 = [l for l in err.getvalue().splitlines() if "P211" in l]
    assert p211 and all(any(t in l for t in ("c-a", "c-b", "c-c", "c-d", "i-t0", "i-tz")) for l in p211)


def test_built_wheel_carries_the_prompt_and_the_work_order_template(tmp_path):
    # dc-fix6-b: an installed wheel (not the editable checkout) loads the v2-wash prompt and the work-order template.
    import subprocess
    import sys
    import sysconfig
    wheel = tmp_path / "wheel"
    subprocess.run([sys.executable, "-m", "pip", "wheel", "--no-deps", "--no-build-isolation", "-q", "-w", str(wheel), str(ROOT)],
                   check=True)
    target = tmp_path / "site"
    subprocess.run([sys.executable, "-m", "pip", "install", "--no-deps", "-q", "--target", str(target),
                    str(next(wheel.glob("*.whl")))], check=True)
    code = ("import sys; sys.path[:0] = [sys.argv[1], sys.argv[2]]; import hy; import taskdagger.wash_presets as wp;"
            "import taskdagger.workorder as wo; p = wp.load_preset('v2-wash');"
            "assert p.prompt_path.startswith(sys.argv[1]), p.prompt_path; assert 'calm down breathe' in wp.preset_text(p);"
            "assert wo.TEMPLATE_FILE.startswith(sys.argv[1]); assert ('Mode', 'validated') in wo.parse_template(wo.read_template())")
    r = subprocess.run([sys.executable, "-S", "-c", code, str(target), sysconfig.get_paths()["purelib"]],
                       capture_output=True, text=True, cwd=tmp_path)
    assert r.returncode == 0, r.stderr
