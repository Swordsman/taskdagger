"""c-commands-contract: fixtures (both runners) plus freeze, break, promote, hashes, archive and stubs."""
import io
import shutil

import pytest

from tests.adapters.cli import read_result

from taskdagger.cli import main
from taskdagger.fixtures import run_contract
from taskdagger.expand import load_expanded
from taskdagger.store import load_state

CIDS = [("f-contract-handlers", 2), ("f-k-lint", 4), ("f-k-break", 4)]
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
    monkeypatch.chdir(root)
    dst = tmp_path / "mini"
    shutil.copytree(root / "tests/data/t5/mini", dst)
    return str(dst)


def run(suite, *argv):
    out = io.StringIO()
    code = main(list(argv) + ["--suite", suite, "--sexp"], CLOCK, out)
    doc = read_result(out.getvalue())
    return code, [d["code"] for d in doc["diagnostics"]], doc["data"]


def test_break_cascades_and_is_saved(suite):
    run(suite, "init")
    assert run(suite, "break-contract", "c-b", "wrong output")[0] == 0
    st = load_state(suite)
    assert st["contracts"]["c-b"]["maturity"] == "broken"
    assert run(suite, "broken")[2] == ["c-b"]


def test_freeze_of_frozen_contract_is_refused_with_cc003_first(suite):
    code, codes, _ = run(suite, "freeze-contract", "c-a")
    assert code == 1 and {"C206", "CC003"} <= set(codes)
    assert not (__import__("os").path.exists(suite + "/records/state.tdg"))


def test_promote_needs_rationale(suite):
    assert run(suite, "promote-contract", "c-a", " ")[1] == ["CC002"]


def test_contract_hash_short_is_prefix_of_full(suite):
    code, _, rows = run(suite, "contract-hash")
    assert code == 0 and {r["id"] for r in rows} >= {"c-a", "c-b", "t0"}
    assert all(r["full"].startswith(r["short"]) and len(r["short"]) == 16 for r in rows)


def test_archive_save_list_info_round_trip(suite):
    code, _, saved = run(suite, "archive-save", "c-a")
    assert code == 0
    listed = run(suite, "archive-list")[2]
    assert [e["short-hash"] for e in listed] == [saved["short-hash"]]
    assert run(suite, "archive-info", saved["short-hash"])[0] == 0
    assert run(suite, "archive-info", "0000000000000000")[1] == ["CC005"]
    assert run(suite, "verify-hashes")[:2] == (0, [])


def test_validate_and_freeze_check_report_evidence(suite):
    code, codes, rows = run(suite, "contract-validate", "c-a")
    assert code == 0 and [r["ok"] for r in rows] == [True, True]
    code, codes, rep = run(suite, "freeze-check", "c-a", "--explain")
    assert rep["contract"] == "c-a" and isinstance(rep["explain"], str)


def test_stub_written_under_root(suite):
    code, _, row = run(suite, "stub", "c-a")
    assert code == 0 and row["path"].endswith("c-a.py")
    assert run(suite, "stub", "zz")[1] == ["CC001"]


def test_lint_only_one_rule_set(suite):
    code, codes, report = run(suite, "lint", "--only", "refs")
    assert code == 0 and codes == [] and set(report["by-rule"]) <= {"refs"}


def test_lint_reports_the_load_errors_other_commands_refuse(suite):
    # dc-fix6-D, r6d-7: an orphan .tdg (M010) and a vocab error (V005) reach lint like every other command
    import os
    with open(os.path.join(suite, "stray.tdg"), "w", encoding="utf-8") as f:
        f.write('(why w9 :term t :text "x")\n')
    code, codes, _ = run(suite, "lint")
    assert code == 1 and "M010" in codes
    os.remove(os.path.join(suite, "stray.tdg"))
    spec = os.path.join(suite, "spec.tdg")
    text = open(spec, encoding="utf-8").read()
    assert ":cat " in text
    with open(spec, "w", encoding="utf-8") as f:
        f.write(text.replace(":cat ", ":cat nonsense-", 1))
    code, codes, _ = run(suite, "lint")
    assert code == 1 and any(c.startswith("V") for c in codes)
