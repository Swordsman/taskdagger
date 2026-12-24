"""c-lint: fixtures (both runners) plus dispatch and report cases."""
import pytest

from taskdagger.diag import Diagnostic
from taskdagger.fixtures import run_contract
from taskdagger.loader import load_suite, load_texts
from taskdagger.expand import load_expanded
from taskdagger.lint import LintError, integrity, lint

HDR = '(suite s :title "t" :version "1" :status draft) '
CIDS = [("f-lint", 2), ("f-integrity", 2)]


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


def test_all_rule_sets_run_and_output_is_sorted_and_stable():
    m, load = load_texts({"s.tdg": HDR + '(why w1 :term a :text "x")'})
    r1, d1 = lint(m, load_diagnostics=load)
    r2, d2 = lint(m, load_diagnostics=load)
    assert d1 == d2 and r1 == r2
    assert {"L206", "L301", "L510", "L524"} <= {d.code for d in d1}
    assert set(r1.by_rule) == {"layers", "terms", "coverage", "provenance"}


def test_unknown_rule_raised_before_running():
    m, _ = load_texts({"s.tdg": HDR})
    with pytest.raises(LintError) as e:
        lint(m, rules=("bogus",))
    assert e.value.code == "L001"


def test_grammar_violations_count_r_v_m_only():
    m, _ = load_texts({"s.tdg": HDR})
    load = [Diagnostic("M001", "error", "x"), Diagnostic("V002", "error", "y"), Diagnostic("L101", "error", "z")]
    rep = integrity([], m, load)
    assert rep.grammar_violations == 2 and rep.by_rule == {} and rep.cycles == 0


def test_terms_rule_set_gets_reserved():
    m, _ = load_texts({"s.tdg": HDR + '(term foo-x :cat form :text "d")'})
    _, d = lint(m, rules=("terms",), reserved=("foo",))
    assert [x.code for x in d] == ["L304"]


def test_rule_sets_order_and_expansion_needs_root(tmp_path):
    from taskdagger.lint import RULE_SETS, lint
    assert list(RULE_SETS) == ["refs", "layers", "terms", "contract", "coverage", "provenance", "rules", "checks", "comments", "expansion"]
    (tmp_path / "suite.tdg").write_text('(suite s :title "t" :version "1" :status draft :contains ("c.tdg"))\n')
    (tmp_path / "c.tdg").write_text('(contract c-a :level module :maturity provisional)\n')
    from taskdagger.loader import load_suite
    m, _ = load_suite(str(tmp_path))
    assert [d.code for d in lint(m, rules=("expansion",))[1]] == []
    assert [d.code for d in lint(m, rules=("expansion",), root=str(tmp_path))[1]] == ["L602"]


def test_by_rule_separates_provenance_rules_and_expansion():
    from taskdagger.lint import rule_set_of
    assert [rule_set_of(c) for c in ("L504", "L520", "L531", "L601", "L599", "X1")] == \
        ["coverage", "provenance", "rules", "expansion", "coverage", "other"]
