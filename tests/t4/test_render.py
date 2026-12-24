"""c-render: fixtures (both runners) plus determinism, audience, plan and pack edge cases."""
import email
import hashlib

import pytest
import hy  # noqa: F401

from taskdagger.fixtures import run_contract
from taskdagger.loader import load_texts
from taskdagger.expand import load_expanded
from taskdagger.render import boundary_for, check_docs, pack_suite, render_docs, write_docs

CIDS = [("f-render-docs", 4), ("f-write-docs", 3), ("f-check-docs", 5), ("f-pack-suite", 2)]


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


def docs(text, audience="human"):
    return render_docs(load_texts({"s.tdg": text})[0], audience)


WHAT = ('(why w :term speed :text "Fast.") '
        '(what t :term the-gate :for (w) :text "Gate." :gloss (gates task :when contract-frozen))')


def test_gloss_by_audience():
    assert "- **gloss**: The gate gates task when contract frozen holds." in docs(WHAT)["spec.md"]
    assert "- **gloss**: (gates task :when contract-frozen)" in docs(WHAT, "agent")["spec.md"]


def test_empty_kinds_say_none_and_format_rules():
    d = docs(WHAT)
    assert d["scenarios.md"].endswith("# Scenarios\n\nNone.\n")
    assert d["plan.md"].endswith("# Plan\n\nNone.\n")
    for text in d.values():
        assert text.endswith("\n") and not text.endswith("\n\n")
        assert all(line == line.rstrip() for line in text.split("\n"))


def test_walk_sorted_by_step():
    d = docs('(walk k2 :step 2 :text "Second." :validates (x)) (walk k1 :step 1 :text "First." :validates (x))')
    body = d["walkthrough.md"]
    assert body.index("### k1") < body.index("### k2")


def test_decision_lists_choice_then_rejections():
    d = docs('(decision dc-x :chose a :why "A wins." :over ((option b :reason "B loses.")))')
    assert "Chose **a**: A wins.\n\nRejected:\n\n- **b**: B loses." in d["decisions.md"]


def test_digest_ignores_form_order():
    a = docs('(term a :cat role :text "A.") (term b :cat role :text "B.")')
    b = docs('(term b :cat role :text "B.") (term a :cat role :text "A.")')
    assert a["mission.md"].split("\n")[0] == b["mission.md"].split("\n")[0]


def test_own_suite_has_tier_contract_files(root):
    d = render_docs(load_expanded(str(root / "design"))[0])
    assert "contracts/c-t4-docs.md" in d and "## f-render-docs (function, frozen)" in d["contracts/c-t4-docs.md"]
    assert "- file set" in d["contracts/c-t4-docs.md"]


def test_missing_out_dir_gives_d001_everywhere(root, tmp_path):
    root = str(root / "tests/data/t4/mini-suite")
    diags = check_docs(root, str(tmp_path / "nowhere"))
    assert {d.code for d in diags} == {"D001"} and len(diags) == 7


def test_write_then_check_clean(root, tmp_path):
    out = str(tmp_path / "o")
    assert write_docs(str(root / "tests/data/t4/mini-suite"), out) == sorted(write_docs(str(root / "tests/data/t4/mini-suite"), out))
    assert check_docs(str(root / "tests/data/t4/mini-suite"), out) == []


def test_boundary_is_deterministic_and_absent_from_parts():
    texts = ["a --taskdagger-", "taskdagger-0"]
    b = boundary_for(texts)
    assert b == boundary_for(texts) and b.startswith("taskdagger-") and all(b not in t for t in texts)


def test_pack_round_trip_bytes(root):
    text = pack_suite(str(root / "tests/data/t4/pack-suite"), "me", "2026-01-01T00:00:00Z")
    parts = email.message_from_string(text).get_payload()
    assert [p.get_filename() for p in parts] == ["suite.tdg", "a.tdg", "sub/b.tdg"]
    assert parts[0]["X-Author"] == "me" and parts[0]["X-Timestamp"] == "2026-01-01T00:00:00Z"
    raw = open(str(root / "tests/data/t4/pack-suite/sub/b.tdg"), "rb").read()
    assert parts[2]["X-Sha256"] == hashlib.sha256(raw).hexdigest()
    assert text.endswith("--\n")


def test_pack_ignores_unreached_files(root):
    text = pack_suite(str(root / "tests/data/t4/pack-suite"), "me", "2026-01-01T00:00:00Z")
    assert "archive/old.tdg" not in text


def test_pack_without_suite_root_fails(tmp_path):
    (tmp_path / "x.tdg").write_text("(term a :cat role :text \"A.\")\n")
    with pytest.raises(FileNotFoundError):
        pack_suite(str(tmp_path))
