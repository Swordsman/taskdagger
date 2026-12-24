"""c-lint-provenance: fixtures (both runners) plus safeguard edge cases."""
import pytest

from taskdagger.fixtures import run_contract
from taskdagger.loader import load_texts
from taskdagger.expand import load_expanded
from taskdagger.lint_provenance import check

HDR = '(suite s :title "t" :version "1" :status draft) '


def codes(text):
    m, _ = load_texts({"s.tdg": HDR + text})
    return sorted((d.code, d.subject) for d in check(m))


def test_contract_fixtures(fixture_rows):
    rows = fixture_rows("f-provenance-check")
    assert len(rows) == 11 and all(ok for _, ok, _ in rows), rows


def test_c_fixtures_runner_agrees(monkeypatch, root):
    monkeypatch.chdir(root)
    m, _ = load_expanded("design")
    ev = run_contract(m, "f-provenance-check")
    assert len(ev) == 11 and all(e.ok for e in ev), [(e.label, e.detail) for e in ev]


def test_frozen_contract_on_maybe_feature():
    out = codes('(feature "F-a-03" :status maybe :text "x" :by inferred :decide-when "later") '
                '(contract c-x :level module :maturity frozen :covers ("F-a-03"))')
    assert out == [("L522", "F-a-03")]


def test_provisional_contract_may_cover_maybe():
    assert codes('(feature "F-a-03" :status maybe :text "x" :by inferred :decide-when "later") '
                 '(contract c-x :level module :maturity provisional :covers ("F-a-03"))') == []


def test_rests_on_from_type0_and_unknown():
    out = codes('(why w1 :term a :text "x" :by type0 :source "s" :quote "q" :rests-on (w1)) '
                '(decision d1 :chose a :over ((option b :reason "r")) :why "w" :by inferred :rests-on (nope))')
    assert out == [("L525", "d1"), ("L525", "w1")]


def test_blank_quote_counts_as_missing():
    assert codes('(why w1 :term a :text "x" :by type0 :source "s" :quote "  ")') == [("L520", "w1")]


def test_not_a_model():
    with pytest.raises(TypeError):
        check(5)
