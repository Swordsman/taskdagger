"""c-lint-refs: fixtures (both runners) plus rule edge cases."""
import pytest

from taskdagger.fixtures import run_contract
from taskdagger.loader import load_texts
from taskdagger.expand import load_expanded
from taskdagger.lint_refs import check, ref_edges

HDR = '(suite s :title "t" :version "1" :status draft) '
CIDS = [("f-refs-check", 8), ("f-ref-edges", 2)]


def codes(text, only=None):
    m, _ = load_texts({"s.tdg": HDR + text})
    return sorted((d.code, d.subject) for d in check(m) if only is None or d.code in only)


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


def test_own_design_has_no_unsafe_refs(monkeypatch, root):
    monkeypatch.chdir(root)
    m, _ = load_expanded("design")
    assert [d for d in check(m) if d.severity != "info"] == []


def test_bind_to_unknown_id_is_unresolved_despite_port_form():
    out = codes('(contract c-m :level module :maturity provisional :hierarchy (contains f-a f-b) '
                ':references (refs (bind (from f-a :port x) (to f-q :port y)))) '
                '(contract f-a :level function :maturity provisional) (contract f-b :level function :maturity provisional)',
                only={"L101"})
    assert out == [("L101", "contract c-m :references")]


def test_duplicate_bind_and_gate_condition_ignored():
    out = codes('(contract c-m :level module :maturity provisional :hierarchy (contains f-a f-b) '
                ':ordering (sequence f-a (gate (maturity zz frozen) f-b)) '
                ':references (refs (bind (from f-a :port x) (to f-b :port y)) (bind (from f-a :port x) (to f-b :port y)))) '
                '(contract f-a :level function :maturity provisional) (contract f-b :level function :maturity provisional)',
                only={"L101", "L102"})
    assert out == [("L102", "contract c-m :references")]


def test_several_roots_info():
    out = codes('(contract c-a :level module :maturity provisional) (contract c-b :level module :maturity provisional)',
                only={"L105", "L104"})
    assert out == [("L105", "s")]


def test_edges_in_load_order_across_files():
    m, _ = load_texts({"a.tdg": HDR + '(why w1 :term a :text "x")',
                       "b.tdg": '(what t1 :term b :for (w1 w1) :text "y")'})
    assert ref_edges(m) == [("t1", "for", "w1"), ("t1", "for", "w1")]


def test_nested_typed_fields_are_refs():
    got = codes('(why w1 :term a :text "x" :phase p1) (phase p1 :order 1 :text "a")', only=("L101", "L103"))
    assert got == [("L103", "why w1 :phase")]


def test_untyped_field_is_not_a_ref():
    assert codes('(why w1 :term zz :text "x")', only=("L101",)) == []


def test_tool_generators_resolve_in_every_suite():
    # dc-fix6-c r6d-4: a user suite's :outputs rows name the tool's own generators without defining them.
    for g in ("c-expand", "c-derive", "c-workorder", "c-stubs", "c-commands-contract"):
        root = '(suite s :title "t" :version "1" :status draft :outputs ((output views :path ":views" :generator %s :check "L601")))' % g
        m, _ = load_texts({"s.tdg": root})
        assert [d.code for d in check(m)] == [], g
