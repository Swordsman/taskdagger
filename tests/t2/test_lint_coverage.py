"""c-lint-coverage: fixtures (both runners) plus rule edge cases."""
import pytest

from taskdagger.fixtures import run_contract
from taskdagger.loader import load_texts
from taskdagger.expand import load_expanded
from taskdagger.lint_coverage import check, missing_kinds

HDR = '(suite s :title "t" :version "1" :status draft) '
CIDS = [("f-coverage-check", 7), ("f-missing-kinds", 2)]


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


def test_all_kinds_missing_on_empty_suite():
    m, _ = load_texts({"s.tdg": HDR})
    assert len(missing_kinds(m)) == 6
    assert ("L501", "common") in codes("", only={"L501"})


def test_duplicate_walk_step_names_second():
    out = codes('(why w1 :term a :text "x") (what t1 :term b :for (w1) :text "y") '
                '(walk k1 :step 1 :text "z" :validates (t1)) (walk k2 :step 1 :text "z" :validates (t1))', only={"L505"})
    assert out == [("L505", "k2")]


def test_decision_faults():
    out = codes('(decision d1 :chose a :over ((option a :reason "r")) :why "w") (decision d2 :chose b :over () :why "w")',
                only={"L508", "L509"})
    assert out == [("L508", "d2"), ("L509", "d1")]


def test_features_skipped_when_none_declared():
    assert codes('(contract f-x :level function :maturity provisional :covers ("F-z"))', only={"L507"}) == []


def test_phase_inherited_from_container_and_signature_satisfies():
    base = ('(phase p0 :order 0 :text "a") (contract c-t :level project :maturity provisional :phase p0 '
            ':hierarchy (contains c-m c-n)) ')
    out = codes(base + '(contract c-m :level module :maturity provisional) '
                '(contract c-n :level module :maturity provisional :interface (interface :signature "f() -> x"))',
                only={"L511"})
    assert out == [("L511", "c-m")]


def test_carry_list_warnings():
    out = codes('(term a :cat thesis :text "d") (how-not n1 :term q :reason "r" :revisit-when never)', only={"L512"})
    assert [s for _, s in out] == ["convention", "decision", "phase", "prior-art"]


def test_walk_may_validate_a_not():
    t = '(what-not wn1 :term q :reason "r" :revisit-when never) (walk wk1 :step 1 :text "x" :validates (wn1))'
    assert [c for c in codes(t) if c[0] in ("L502", "L504")] == []
