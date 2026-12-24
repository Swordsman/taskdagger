"""c-lint-terms: fixtures (both runners) plus rule edge cases."""
import pytest

from taskdagger.fixtures import run_contract
from taskdagger.loader import load_texts
from taskdagger.expand import load_expanded
import hy
from taskdagger.lint_terms import check, reserved_hits
from taskdagger import lint_terms

contains_term = getattr(lint_terms, hy.mangle("contains-term?"))

HDR = '(suite s :title "t" :version "1" :status draft) '
CIDS = [("f-terms-check", 6), ("f-term-parts", 2), ("f-contains-term", 3), ("f-reserved-hits", 3)]


def codes(text, only=None, reserved=("chl",)):
    m, _ = load_texts({"s.tdg": HDR + text})
    return sorted((d.code, d.subject) for d in check(m, reserved) if only is None or d.code in only)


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


def test_equal_terms_do_not_contain_each_other():
    assert not contains_term("a-b", "a-b") and contains_term("a-b-c", "b")


def test_reserved_order_and_case():
    assert reserved_hits("x-FOO bar", ("bar", "foo", "baz")) == ["bar", "foo"]


def test_not_and_its_reintroduction_left_to_l209():
    out = codes('(term a :cat thesis :text "d") (what-not n1 :term a :reason "r" :revisit-when never) '
                '(why w1 :term a :text "x" :aspirational true)', only={"L302"})
    assert out == []


def test_same_category_compound_is_fine():
    assert codes('(term ledger :cat record :text "d") (term ledger-row :cat record :text "e")', only={"L303"}) == []


def test_reserved_in_string_field_once_per_subject_and_custom_list():
    out = codes('(why w1 :term a :text "uses Foo and foo")', only={"L304"}, reserved=("foo",))
    assert out == [("L304", "w1")]


def test_unquoted_nested_use_is_found():
    out = codes('(contract f-x :level function :maturity provisional :interface (interface :invariants ("uses chl")))', only={"L304"})
    assert out == [("L304", "f-x")]


def test_quoted_mention_in_nested_string_is_skipped():
    out = codes('(contract f-x :level function :maturity provisional :interface (interface :description "the word \'chl\' is reserved"))',
                only={"L304"})
    assert out == []
