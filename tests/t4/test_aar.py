"""c-aar: fixtures (both runners) plus validation, scaffolding, filing and check edge cases."""
import os

import pytest

from taskdagger.aar import (Check, compile_findings, file_aar, run_checks, scaffold_aar,
                            validate_aar)
from taskdagger.fixtures import run_contract
from taskdagger.expand import load_expanded

CIDS = [("f-validate-aar", 8), ("f-scaffold-aar", 2), ("f-file-aar", 2),
        ("f-compile-findings", 2), ("f-run-checks", 2)]
AB = '(aar-abandonment ab1 :subject c-x :generated-at "t" :harness "cli" :reason "r" :state-left "s"{})'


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


def codes(diags):
    return sorted(d.code for d in diags)


def test_empty_file_is_e001_and_read_error_reported():
    assert codes(validate_aar({"a.tdg": ""})) == ["E001"]
    assert validate_aar({"b.tdg": "(aar-abandonment"})[0].code.startswith("R")


def test_milestone_overflow_e005():
    t = scaffold_aar("milestone", "m1", "cli", now="2026-12-22T00:00:00Z")
    t = t.replace(":completed 0", ":completed 3").replace(":milestone TODO", ":milestone k1")
    d = validate_aar({"m.tdg": t})
    assert [(x.code, x.subject) for x in d] == [("E005", "m1")]


def test_unknown_field_gives_v_diagnostic():
    assert "V006" in codes(validate_aar({"a.tdg": AB.format(" :mood \"ok\"")}))


def test_scaffold_uses_clock_and_harness():
    t = scaffold_aar("completion", "c9", "web", now=lambda: "2026-01-02T03:04:05Z")
    assert t.startswith("(aar-completion c9 ") and '"2026-01-02T03:04:05Z"' in t and '"web"' in t
    assert "(coverage :pools-total 0" in t


def test_file_aar_writes_text_and_rejects_bad_clock(tmp_path):
    text = AB.format("")
    rel = file_aar(str(tmp_path), text, now="2026-12-22T01:02:03Z")
    assert (tmp_path / rel).read_text() == text
    with pytest.raises(ValueError):
        file_aar(str(tmp_path), text, now="yesterday")


def test_compile_order_dedupe_files_and_default_severity():
    texts = {"a.tdg": '(finding f1 :text "a" :shape "s" :detector "x" :files ("*.md"))',
             "b.tdg": '(finding f1 :text "dup" :shape "s" :detector "y") (finding f2 :text "b" :shape "s" :detector "z")'}
    assert compile_findings(texts) == [Check("f1", "x", "warning", ("*.md",)), Check("f2", "z", "warning", ())]


def test_run_checks_globs_and_lines(tmp_path):
    (tmp_path / "a.tdg").write_text("ok\nFIXME one\nFIXME two\n")
    (tmp_path / "n.md").write_text("FIXME md\n")
    all_tdg = run_checks([Check("f", "FIXME", "warning", ())], str(tmp_path))
    assert [(d.subject, d.severity) for d in all_tdg] == [("f a.tdg:2", "warning"), ("f a.tdg:3", "warning")]
    md = run_checks([Check("g", "FIXME", "error", ("*.md",))], str(tmp_path))
    assert [d.subject for d in md] == ["g n.md:1"]


def test_scaffold_counts_from_state():
    from taskdagger.aar import state_counts
    st = {"tasks": {"a": {"status": "completed", "attempts": 2}, "b": {"status": "completed", "attempts": 1},
                    "c": {"status": "skipped", "attempts": 0}, "d": {"status": "pending", "attempts": 0}},
          "contracts": {"x": {"maturity": "frozen"}, "y": {"maturity": "frozen"}, "z": {"maturity": "broken"}},
          "events": [{"kind": "break-contract", "contract": "y"}, {"kind": "break-contract", "contract": "z"}]}
    assert state_counts(st) == {"total-tasks": 4, "completed": 2, "skipped": 1, "failed-then-recovered": 1,
                                "total-contracts": 3, "contracts-held": 1, "contracts-renegotiated": 2,
                                "chunks-total": 0, "chunks-verified": 0}
    st2 = dict(st, chunks={"k1": {"status": "verified"}, "k2": {"status": "pending"}})
    assert ":chunks-total 2 :chunks-verified 1" in scaffold_aar("milestone", "m1", "cli", now="2026-12-22T00:00:00Z", state=st2)
    t = scaffold_aar("completion", "c1", "cli", now="2026-12-22T00:00:00Z", state=st)
    assert ":total-tasks 4 " in t and ":contracts-renegotiated 2 " in t
    m = scaffold_aar("milestone", "m1", "cli", now="2026-12-22T00:00:00Z", state=st)
    assert ":total-tasks 4 " in m and "contracts-held" not in m


def test_unnamed_finding_is_e007():
    rep = ('(aar-abandonment ab1 :subject c-x :generated-at "t" :harness "cli" :reason "r" :state-left "s" :findings (fd1)) '
           '(finding fd1 :text "x" :shape "y") (finding fd2 :text "x" :shape "y")')
    assert [(d.code, d.subject) for d in validate_aar({"a.tdg": rep})] == [("E007", "fd2")]


def test_placeholder_e006_and_run_checks_skip_aar_dir(tmp_path):
    t = scaffold_aar("abandonment", "ab1", "cli", now="2026-12-22T00:00:00Z")
    assert {d.subject for d in validate_aar({"a.tdg": t}) if d.code == "E006"} >= {"ab1 reason", "ab1 subject"}
    (tmp_path / "spec.tdg").write_text("ok\nTODO\n")
    d = tmp_path / ".taskdagger" / "aar" / "cli"
    d.mkdir(parents=True)
    (d / "r.tdg").write_text("TODO\n")
    chk = [Check("fd1", "TODO", "warning", ())]
    assert [x.subject for x in run_checks(chk, str(tmp_path))] == ["fd1 spec.tdg:2"]
    chk2 = [Check("fd1", "TODO", "warning", ("**/*.tdg",))]
    assert [x.subject for x in run_checks(chk2, str(tmp_path))] == ["fd1 spec.tdg:2"]
