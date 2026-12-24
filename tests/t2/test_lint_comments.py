"""c-lint-expansion, comments rule set: fixtures (both runners) plus the file walk."""
import pytest

import hy  # noqa: F401
from taskdagger.fixtures import run_contract
from taskdagger.expand import load_expanded
from taskdagger.loader import load_suite
from taskdagger.lint import lint
from taskdagger import lint_comments as lc

CIDS = [("f-comments-of", 3), ("f-comments-text", 4)]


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


def test_escaped_quote_inside_string_keeps_the_string_open():
    assert lc.comments_of('(a "x \\" ; y")\n') == []


def test_suite_files_are_checked_only_with_a_root(tmp_path):
    (tmp_path / "suite.tdg").write_text('(suite s :title "t" :version "1" :status draft :contains ("m.tdg"))\n')
    (tmp_path / "m.tdg").write_text(';; ---- whys\n;; the why layer outranks the spec\n(why w1 :term a :text "x" :by inferred)\n')
    m, _ = load_suite(str(tmp_path))
    assert [d.subject for d in lc.check(m)] == ["m.tdg:2"]
    assert "L550" not in [d.code for d in lint(m)[1]]
    assert "L550" in [d.code for d in lint(m, root=str(tmp_path))[1]]


def test_check_needs_a_model():
    with pytest.raises(TypeError):
        lc.check("design")
