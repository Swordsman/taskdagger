"""c-model: fixtures plus construction and query edge cases."""
import importlib

import pytest

from taskdagger.model import Form, children, field, ids, of_head, plist
from taskdagger.nodes import Int, SList, Sym
from taskdagger.reader import read_text


@pytest.fixture
def ad(monkeypatch, root):
    monkeypatch.chdir(root)
    return importlib.import_module("tests.adapters.model")


def model(ad, text, name="t.tdg"):
    return ad.model_of_named(".", {name: read_text(text, name)})


@pytest.mark.parametrize("cid,n", [("f-field", 4), ("f-ids", 3), ("f-plist", 2), ("f-children", 2), ("f-of-head", 2)])
def test_contract_fixtures(fixture_rows, cid, n):
    rows = fixture_rows(cid)
    assert len(rows) == n and all(ok for _, ok, _ in rows), rows


def test_nested_contract_indexed_with_parent(ad):
    m = ad.model_of_suite("tests/data/t1/contains")
    assert m.index["c-b"].parent == "c-root" and m.index["c-root"].parent is None
    assert [f.id for f in of_head(m, "contract")] == ["c-root", "c-b", "c-a"]
    assert m.files == ("s.tdg",) and m.index["c-b"].file == "s.tdg"


def test_options_terms_and_fixture_inputs_not_addressable(ad):
    m = model(ad, '(term x :cat form :text "a") (decision d1 :chose a :over ((option a :reason "r")) :why "w")'
                  ' (contract c :level function :maturity frozen :fixtures ((fixture "f" :input (why w9 :term t :text "x") :expected-output 1)))')
    assert set(m.index) == {"d1", "c"} and set(m.terms) == {"x"}
    assert m.terms["x"].id is None


def test_string_and_symbol_ids_are_one_id(ad):
    m = model(ad, '(why "a" :term t :text "x") (why a :term u :text "y")')
    assert list(m.index) == ["a"] and field(m.index["a"], "term") == "t"


def test_children_skips_unresolved(ad):
    m = model(ad, '(contract r :level module :maturity frozen :hierarchy (contains gone k)) (contract k :level function :maturity frozen)')
    assert [c.id for c in children(m, "r")] == ["k"]
    assert children(m, "k") == []
    with pytest.raises(KeyError):
        children(m, "gone")


def test_queries_do_not_mutate(ad):
    m = ad.model_of_suite("tests/data/t1/contains")
    before = (dict(m.index), m.forms)
    children(m, "c-root"), of_head(m, "why"), ids(Sym("a"))
    assert (dict(m.index), m.forms) == before


def test_ids_and_plist_edges():
    assert ids(None) == [] and ids(SList([])) == []
    with pytest.raises(TypeError):
        ids(Int(5))
    with pytest.raises(ValueError):
        plist(read_text("(a 1)")[0])
    with pytest.raises(TypeError):
        plist(Sym("a"))
    assert plist(SList([])) == {}


def test_forms_hash_by_identity(ad):
    m = model(ad, '(why w1 :term t :text "x")')
    assert isinstance(m.forms[0], Form) and {m.forms[0]: 1}[m.forms[0]] == 1


def test_bind_ports_not_indexed(ad):
    m = model(ad, '(contract c-m :level module :maturity provisional :references (refs (bind (from f-a :port x) (to f-b :port y)))) (contract f-a :level function :maturity provisional) (contract f-b :level function :maturity provisional)')
    assert m.index["f-a"].head == "contract" and m.index["f-b"].head == "contract"
    assert not any(f.head in ("from", "to") and f.id for f in m.forms)
