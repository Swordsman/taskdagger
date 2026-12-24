"""c-commands-exec: fixtures (both runners) plus state lifecycle, races and work orders."""
import io
import os
import shutil

import pytest

from tests.adapters.cli import read_result

from taskdagger.cli import main
from taskdagger.fixtures import run_contract
from taskdagger.expand import load_expanded
from taskdagger.store import load_state, save_state

CIDS = [("f-exec-handlers", 2), ("f-e-report-done", 6), ("f-e-record-evidence", 5), ("f-e-complete", 4)]
CLOCK = {"TASKDAGGER_NOW": "2026-12-22T00:00:00Z"}


@pytest.mark.parametrize("cid,n", CIDS)
def test_contract_fixtures(fixture_rows, cid, n):
    rows = fixture_rows(cid)
    assert len(rows) == n and all(ok for _, ok, _ in rows), rows


@pytest.mark.parametrize("cid,n", CIDS)
def test_c_fixtures_runner_agrees(monkeypatch, root, cid, n):
    monkeypatch.chdir(root)
    m, _ = load_expanded("design")
    ev = run_contract(m, cid)
    assert len(ev) == n and all(e.ok for e in ev), [(e.label, e.detail) for e in ev]


@pytest.fixture
def suite(tmp_path, root, monkeypatch):
    dst = tmp_path / "mini"
    shutil.copytree(root / "tests/data/t5/mini", dst)
    monkeypatch.chdir(dst)  # commands run from the project directory; path arguments resolve there (dc-fix6-D S3)
    return str(dst)


def run(suite, *argv):
    out = io.StringIO()
    code = main(list(argv) + ["--suite", suite, "--sexp"], CLOCK, out)
    doc = read_result(out.getvalue())
    return code, [d["code"] for d in doc["diagnostics"]], doc["data"]


def test_full_task_lifecycle_records_events(suite):
    assert run(suite, "init")[0] == 0
    for argv in (["start", "c-a"], ["report-done", "c-a", "--evidence", "records/evidence/c-a.tdg"], ["complete", "c-a", "done"]):
        assert run(suite, *argv)[:2] == (0, [])
    st = load_state(suite)
    assert st["tasks"]["c-a"]["status"] == "completed"
    kinds = [e["kind"] for e in st["events"]]
    assert [k for k in kinds if k != "sync"] == ["start", "report-done", "complete"]
    done = next(e for e in st["events"] if e["kind"] == "report-done")
    assert done["evidence"]["ok"] is True
    assert run(suite, "ready")[2] == ["c-b", "c-c"]


def test_init_refuses_existing_state_without_force(suite):
    run(suite, "init")
    assert run(suite, "init")[1] == ["CE002"]
    assert run(suite, "init", "--force")[0] == 0


def test_unknown_task_is_ce001_before_state(suite):
    run(suite, "init")
    assert run(suite, "start", "zz")[1] == ["CE001"]
    assert run(suite, "chunk-verify", "zz")[1] == ["CE001"]


def test_fail_retry_and_skip(suite):
    run(suite, "init")
    run(suite, "start", "c-a")
    assert run(suite, "fail", "c-a", "boom")[0] == 0
    assert load_state(suite)["tasks"]["c-a"]["error"] == "boom"
    assert run(suite, "skip", "c-b", "--reason", "later")[0] == 0
    assert load_state(suite)["tasks"]["c-b"]["status"] == "skipped"


def test_lost_race_is_ce005(suite, monkeypatch):
    import taskdagger.commands.common as cli
    run(suite, "init")
    real = cli.load_world

    def stale_world(ctx):
        w = real(ctx)
        save_state(ctx.root, w["state"], w["state"]["revision"])  # someone else saves first
        return w

    monkeypatch.setattr(cli, "load_world", stale_world)
    assert run(suite, "start", "c-a")[1] == ["CE005"]


def test_work_order_is_self_contained_text(suite):
    code, codes, text = run(suite, "work-order", "c-b")
    assert code == 0 and codes == [] and text.startswith("# Work Order: c-b")
    code, codes, path = run(suite, "work-order", "c-b", "--out", "wo/c-b.md")
    assert code == 0 and codes == [] and path == "wo/c-b.md"
    with open(suite + "/wo/c-b.md", encoding="utf-8") as f:
        assert f.read() == text


def test_verify_state_and_plan(suite):
    assert run(suite, "verify-state")[1] == ["CE003"]
    run(suite, "init")
    assert run(suite, "verify-state")[:2] == (0, [])
    code, _, plan = run(suite, "plan")
    assert code == 0 and plan["tiers"] == ["t0", "tz"]


@pytest.mark.parametrize("text,code", [
    ('(evidence :ok "yes" :detail "")\n', "CE006"),
    ('(evidence :ok true :detail 5)\n', "CE006"),
    ('(other :ok true)\n', "CE006"),
    ('(evidence :ok true) (evidence :ok true)\n', "CE006"),
    ('(evidence :ok true :detail "x"\n', "CE006"),
    ('(evidence :ok false :detail "x")\n', "CE007"),
])
def test_report_done_refuses_bad_evidence_records(tmp_path, root, text, code, monkeypatch):
    import shutil
    suite = str(tmp_path / "s")
    shutil.copytree(os.path.join(root, "tests/data/t5/mini"), suite)
    monkeypatch.chdir(suite)
    with open(os.path.join(suite, "records", "evidence", "x.tdg"), "w", encoding="utf-8") as f:
        f.write(text)
    from tests.adapters.cli import run_codes
    for argv in (["init"], ["start", "c-a"]):
        run_codes(argv + ["--suite", suite])
    assert run_codes(["report-done", "c-a", "--evidence", "records/evidence/x.tdg", "--suite", suite]) == {"exit": 1, "codes": [code]}
