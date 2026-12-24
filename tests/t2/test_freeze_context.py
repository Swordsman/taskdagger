"""c-freeze-context: fixtures (both runners) plus edge cases."""
import pytest

from taskdagger.fixtures import Evidence, run_contract
from taskdagger.freeze_context import (check_abc, check_conventions, check_libraries, check_review,
                                       check_satisfiable)
from taskdagger.loader import load_texts
from taskdagger.expand import load_expanded

CIDS = [("f-check-abc", 4), ("f-check-libraries", 3), ("f-check-conventions", 3),
        ("f-check-review", 4), ("f-check-satisfiable", 4)]


def model(text):
    return load_texts({"s.tdg": text})[0]


def codes(diags):
    return sorted((d.code, d.subject) for d in diags)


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


def test_abc_string_signature_and_all_present():
    m = model('(contract c-s :level class :maturity provisional :interface (interface '
              ':signature "get(k) -> V; put(k, v)" :invariants ("attests Store" "attests Store extra")))')
    assert codes(check_abc(m, "c-s", {"Store": ["get", "put", "search"]})) == [("C221", "c-s search")]


def test_abc_no_attests_no_findings_even_without_registry():
    m = model("(contract c-s :level class :maturity provisional)")
    assert check_abc(m, "c-s", None) == []


def test_libraries_needs_both_pins():
    m = model('(contract c-m :level module :maturity provisional :interface (interface :invariants ("external a" "external b")) '
              ':libraries ((library "a" :version "1")))')
    diags = check_libraries(m, "c-m")
    assert codes(diags) == [("C260", "c-m a"), ("C260", "c-m b")]
    assert all("stuck" in d.message and "shim" in d.message for d in diags)


def test_conventions_clean_applies_info_only():
    m = model('(contract c-a :level function :maturity provisional) (contract c-b :level function :maturity provisional) '
              '(convention cv :kind units :rule "m" :applies-to (c-a c-b))')
    assert codes(check_conventions(m, "c-b")) == [("C291", "c-b cv")]


def test_review_without_parties_passes_and_non_contract_raises():
    m = model('(contract c-a :level function :maturity provisional :review (review :by "x" :at "2026-01-01")) (why w :term t :text "x")')
    assert check_review(m, "c-a") == []
    with pytest.raises(TypeError):
        check_review(m, "w")


def test_satisfiable_ignores_other_contracts():
    m = model("(contract c-a :level function :maturity provisional)")
    ev = [Evidence("c-b", "x", False, "", None, "t"), Evidence("c-a", "y", False, "", None, "t")]
    assert codes(check_satisfiable(m, "c-a", ev)) == [("C270", "c-a fixture y")]
