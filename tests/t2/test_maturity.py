"""c-maturity: fixtures (both runners) plus edge cases."""
import pytest

from taskdagger.fixtures import run_contract
from taskdagger.expand import load_expanded
from taskdagger.maturity import extract_skeleton, promote, skeleton_complete, transition
from taskdagger.writer import write_canonical

CIDS = [("f-transition", 10), ("f-promote", 6), ("f-is-stale", 3), ("f-extract-skeleton", 3),
        ("f-skeleton-complete", 3), ("f-retire-seam", 2)]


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


def test_discard_only_from_observed_and_promote_path():
    assert transition("observed", "discarded", "c") == ("discarded", [])
    assert transition("provisional", "discarded", "c")[1][0].code == "C101"
    assert transition("observed", "frozen", "c", via_promote=True) == ("frozen", [])
    with pytest.raises(ValueError):
        transition("frozen", "discarded2", "c")


def test_promote_empty_evidence_fails():
    m, rec, d = promote("observed", "c", "fixtures", [])
    assert m == "observed" and rec["evidence-count"] == 0 and d[0].code == "C111"


def test_skeleton_snake_case_kwargs_and_no_return():
    node = extract_skeleton("def load_all(x, *, y=1, **kw):\n    pass\n", "load_all", "m.py", "c", "t")
    text = write_canonical(node)
    assert text.startswith("(contract f-load-all ") and '"load_all(x, *, y=1, **kw)"' in text
    assert [d.subject for d in skeleton_complete("load_all(x, *, y=1, **kw)", "f", ["y", "kw", "return"])] == ["f y", "f kw", "f return"]
