"""c-graph: fixtures (both runners) plus edge cases."""
import pytest

from taskdagger.fixtures import run_contract
from taskdagger.graph import GraphError, communities, critical_path, find_cycle, levels, reachable, topo_order
from taskdagger.expand import load_expanded

CIDS = [("f-topo-order", 3), ("f-find-cycle", 3), ("f-levels", 2), ("f-critical-path", 4),
        ("f-reachable", 2), ("f-communities", 4)]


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


def test_empty_graph():
    assert topo_order([], []) == {"order": [], "cycle": None}
    assert critical_path([], []) == {"path": [], "length": 0}
    assert communities([], []) == []


def test_self_loop_is_a_cycle_and_reachable_includes_start():
    assert find_cycle(["a"], [("a", "a")]) == ["a", "a"]
    assert reachable(["a", "b"], [("a", "b"), ("b", "a")], "a") == ["a", "b"]


def test_levels_downstream_of_cycle_unplaced():
    r = levels(["a", "b", "c"], [("a", "b"), ("b", "a"), ("b", "c")])
    assert r == {"levels": {}, "unplaced": ["a", "b", "c"]}


def test_weights_bool_and_float_rejected_and_zero_ok():
    for bad in (True, 1.5):
        with pytest.raises(GraphError) as e:
            critical_path(["a"], [], {"a": bad})
        assert e.value.code == "G003"
    assert critical_path(["a", "b"], [("a", "b")], {"a": 0, "b": 0}) == {"path": ["a"], "length": 0}


def test_duplicate_edges_and_deterministic_order():
    assert topo_order(["b", "a", "c"], [("a", "c"), ("a", "c")])["order"] == ["a", "b", "c"]


def test_communities_path_and_triangle_merge():
    assert communities(["a", "b", "c"], [("a", "b"), ("b", "c")]) == [["a", "b", "c"]]
    assert communities(["x", "y", "z", "q"], [("x", "y"), ("y", "z"), ("z", "x")]) == [["q"], ["x", "y", "z"]]
