"""c-views: fixtures (both runners) plus view and renderer edge cases."""
import pytest
import hy  # noqa: F401

from taskdagger.fixtures import run_contract
from taskdagger.loader import load_texts
from taskdagger.expand import load_expanded
from taskdagger.plan import derive_plan
from taskdagger.views import Graph, ViewError, ascii, dot, graph_of, mermaid, node_id

CIDS = [("f-graph-of", 2), ("f-mermaid", 2), ("f-dot", 2), ("f-ascii", 2)]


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


def model(text):
    return load_texts({"s.tdg": text})[0]


DIAMOND = ('(contract c-a :level module :maturity provisional :hierarchy (contains f-b f-c)) '
           '(contract f-b :level function :maturity provisional :hierarchy (contains f-d)) '
           '(contract f-c :level function :maturity provisional :hierarchy (contains f-d)) '
           '(contract f-d :level function :maturity provisional) '
           '(contract c-z :level module :maturity provisional)')


def test_ascii_repeats_marked_and_isolated_nodes_listed():
    assert ascii(model(DIAMOND), "contract-hierarchy") == (
        "c-a\n  f-b\n    f-d\n  f-c\n    f-d (see above)\nc-z\n")


def test_node_id_shared_across_renderers():
    m = model(DIAMOND)
    assert 'f_d["f-d"]' in mermaid(m, "contract-hierarchy")
    assert 'f_d [label="f-d"];' in dot(m, "contract-hierarchy")
    assert node_id("a.b-c") == "a_b_c"


def test_collision_subject():
    with pytest.raises(ViewError) as e:
        graph_of(model('(why a-b :term x :text "x") (why a_b :term y :text "y")'), "why-chain")
    assert e.value.code == "VW001" and e.value.subject == "a_b"


def test_hierarchy_view_needs_model():
    with pytest.raises(ValueError):
        graph_of(object(), "contract-hierarchy")


def test_build_dag_groups_by_chunk(root):
    m, _ = load_expanded(str(root / "design"))
    plan = derive_plan(m)[0]
    g = graph_of(plan, "build-dag")
    assert g.nodes == tuple(sorted(plan.tasks))
    members = {t for _, ms in g.groups for t in ms}
    assert members == {k for k, t in plan.tasks.items() if t.chunk}
    text = mermaid(plan, "build-dag")
    assert text.count("  subgraph ") == len(g.groups) == text.count("  end")
    assert dot(plan, "build-dag").startswith("digraph build_dag {\n")
