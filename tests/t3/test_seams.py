"""c-seams: fixtures (both runners) plus grouping and threshold edges."""
import pytest

from taskdagger.fixtures import run_contract
from taskdagger.expand import load_expanded
from taskdagger.plan import Chunk, Edge, Plan
from taskdagger.seams import Proposal, suggest_chunks


def test_contract_fixtures(fixture_rows):
    rows = fixture_rows("f-suggest-chunks")
    assert len(rows) == 3 and all(ok for _, ok, _ in rows), rows


def test_c_fixtures_runner_agrees(monkeypatch, root):
    monkeypatch.chdir(root)
    m, _ = load_expanded("design")
    ev = run_contract(m, "f-suggest-chunks")
    assert len(ev) == 3 and all(e.ok for e in ev), [(e.label, e.detail) for e in ev]


def plan(metric):
    c = Chunk("c", ("a", "b", "c", "d"), (), (), (), None, None, None, metric)
    edges = (Edge("a", "b", "order"), Edge("b", "c", "bind"), Edge("a", "c", "order"), Edge("d", "x", "bind"))
    return Plan("p", {}, edges, {"c": c}, ("c",), (), ())


def test_groups_follow_edges_among_members_only():
    assert suggest_chunks(plan(20)) == [Proposal("c", 20, (("a", "b", "c"), ("d",)))]


def test_threshold_bounds_and_skip():
    assert suggest_chunks(plan(50)) == []
    assert suggest_chunks(plan(0), 0) == []
    for bad in (-1, 101, True, "50"):
        with pytest.raises(ValueError) as e:
            suggest_chunks(plan(0), bad)
        assert e.value.code == "P301"


def test_plan_unchanged_and_type_checked():
    p = plan(10)
    suggest_chunks(p)
    assert p == plan(10)
    with pytest.raises(TypeError):
        suggest_chunks("x")
