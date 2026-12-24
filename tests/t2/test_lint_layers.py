"""c-lint-layers: fixtures (both runners) plus rule edge cases."""
import pytest

from taskdagger.fixtures import run_contract
from taskdagger.loader import load_texts
from taskdagger.expand import load_expanded
from taskdagger.lint_layers import check, phase_of

HDR = '(suite s :title "t" :version "1" :status draft) '
CIDS = [("f-layers-check", 8), ("f-unmet-whys", 2), ("f-phase-of", 3)]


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


def test_layers_clean_on_own_design(monkeypatch, root):
    monkeypatch.chdir(root)
    m, _ = load_expanded("design")
    assert [d for d in check(m) if d.severity != "info"] == []


def test_contract_for_why_and_unresolved_left_alone():
    out = codes('(why w1 :term a :text "x" :aspirational true) '
                '(contract f-x :level function :maturity provisional :for (w1 w9))')
    assert out == [("L205", "contract f-x :for")]


def test_empty_reason_and_never_is_valid():
    out = codes('(what-not n1 :term q :reason "  " :revisit-when never)')
    assert out == [("L207", "n1")]


def test_closed_not_term_as_contract_id():
    assert codes('(how-not n1 :term f-x :reason "r" :revisit-when never) '
                 '(contract f-x :level function :maturity provisional)', only={"L209"}) == [("L209", "f-x")]


def test_sequence_step_inversion_and_inherited_phase():
    out = codes('(phase p0 :order 0 :text "a") (phase p1 :order 1 :text "b") '
                '(contract c-m :level module :maturity provisional :phase p0 :hierarchy (contains f-a f-b) '
                ':ordering (sequence f-a f-b)) (contract f-a :level function :maturity provisional :phase p1) '
                '(contract f-b :level function :maturity provisional)', only={"L210"})
    assert ("L210", "f-b") in out and ("L210", "c-m") in out


def test_phase_of_own_phase_wins():
    m, _ = load_texts({"s.tdg": HDR + '(phase p0 :order 0 :text "a") (phase p3 :order 3 :text "b") '
                       '(contract c-a :level module :maturity provisional :phase p0 :hierarchy (contains f-b)) '
                       '(contract f-b :level function :maturity provisional :phase p3)'})
    assert phase_of(m, "f-b") == 3 and phase_of(m, "c-a") == 0
