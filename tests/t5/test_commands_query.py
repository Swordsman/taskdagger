"""c-commands-query: fixtures (both runners) plus read-only behaviour of the query handlers."""
import io
import os

import pytest

from tests.adapters.cli import read_result

from taskdagger.cli import main
from taskdagger.fixtures import run_contract
from taskdagger.expand import load_expanded

CIDS = [("f-query-handlers", 2), ("f-q-ready", 4), ("f-q-task", 3), ("f-q-completion-report", 4)]
MINI = "tests/data/t5/mini"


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


def q(*argv, env=None):
    out = io.StringIO()
    code = main(list(argv) + ["--sexp", "--suite", MINI], env or {}, out)
    return code, read_result(out.getvalue())


@pytest.fixture(autouse=True)
def at_root(monkeypatch, root):
    monkeypatch.chdir(root)


def test_queries_never_write():
    before = sorted(os.listdir(MINI))
    for cmd in (["status"], ["ready"], ["dry-run"], ["completion-report"], ["view", "ascii"], ["hints"]):
        q(*cmd)
    assert sorted(os.listdir(MINI)) == before


def test_crit_path_aliases_agree():
    results = {name: q(name)[1]["data"] for name in ("crit-path", "critical-path", "critpath")}
    assert len({repr(v) for v in results.values()}) == 1
    assert results["crit-path"]["path"][0] == "c-a"


def test_dry_run_waves_cover_every_task_once():
    code, out = q("dry-run")
    waves = out["data"]
    assert code == 0 and waves[0] == ["c-a"]
    assert sorted(i for w in waves for i in w) == ["c-a", "c-b", "c-c", "c-d", "i-t0", "i-tz"]


def test_dependents_and_deps():
    assert q("deps", "c-d")[1]["data"] == ["c-a", "c-b", "c-c", "i-t0"]
    assert q("dependents", "c-c")[1]["data"] == ["c-d", "i-t0", "i-tz"]


def test_unknown_ids_and_view_kind():
    assert q("contract", "zz")[1]["diagnostics"][0]["code"] == "CQ002"
    assert q("chunk", "zz")[1]["diagnostics"][0]["code"] == "CQ003"
    assert q("view", "png")[1]["diagnostics"][0]["code"] == "CQ005"
    assert q("stalled", "--minutes", "0")[1]["diagnostics"][0]["code"] == "CQ006"


def test_stalled_uses_injected_clock(tmp_path):
    import shutil
    suite = tmp_path / "s"
    shutil.copytree(MINI, suite)
    run = lambda *a, env=None: main(list(a) + ["--suite", str(suite), "--sexp"], env or {}, io.StringIO())
    clock = {"TASKDAGGER_NOW": "2026-12-22T00:00:00Z"}
    run("init", env=clock)
    run("start", "c-a", env=clock)
    out = io.StringIO()
    main(["stalled", "--suite", str(suite), "--sexp"], {"TASKDAGGER_NOW": "2026-12-22T02:00:00Z"}, out)
    assert read_result(out.getvalue())["data"] == ["c-a"]
    out = io.StringIO()
    main(["stalled", "--suite", str(suite), "--sexp"], {"TASKDAGGER_NOW": "2026-12-22T00:30:00Z"}, out)
    assert read_result(out.getvalue())["data"] == []


def test_completion_report_rows():
    code, out = q("completion-report")
    assert code == 1 and out["data"]["complete"] is False
    assert {r["id"] for r in out["data"]["tasks"]} == {"c-a", "c-b", "c-c", "c-d", "i-t0", "i-tz"}


def test_completion_report_lists_drifted_frozen_contracts(tmp_path, root, monkeypatch):
    # dc-fix6-D, r6d-18: a frozen contract edited after its freeze keeps the run from being complete
    import shutil
    dst = tmp_path / "s"
    shutil.copytree(root / "tests/data/t5/mini-review", dst)
    monkeypatch.chdir(dst)

    def run(*argv):
        out = io.StringIO()
        code = main(list(argv) + ["--suite", str(dst), "--sexp"], {}, out)
        return code, read_result(out.getvalue())

    assert run("freeze-contract", "c-a")[0] == 0
    assert run("completion-report")[1]["data"]["drifted"] == []
    p = dst / "contracts.tdg"
    p.write_text(p.read_text().replace("c-a-signature", "c-a-signature2", 1))
    code, doc = run("completion-report")
    assert code == 1 and doc["data"]["drifted"] == ["c-a"] and "CC008" in [d["code"] for d in doc["diagnostics"]]
