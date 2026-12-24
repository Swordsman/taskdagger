"""c-lint-rules: fixtures (both runners) plus single-source edge cases."""
import pytest

from taskdagger.fixtures import run_contract
from taskdagger.loader import load_texts
from taskdagger.expand import load_expanded
from taskdagger.lint_rules import check

HDR = '(suite s :title "t" :version "1" :status draft) '
RULE = '(rule r1 :text "Always read the whole file first." :roles (type1) :in t1 :section "A" :status native :by inferred) '


def codes(text):
    m, _ = load_texts({"s.tdg": HDR + text})
    return sorted((d.code, d.subject) for d in check(m))


def test_contract_fixtures(fixture_rows):
    rows = fixture_rows("f-rules-check")
    assert len(rows) == 7 and all(ok for _, ok, _ in rows), rows


def test_c_fixtures_runner_agrees(monkeypatch, root):
    monkeypatch.chdir(root)
    m, _ = load_expanded("design")
    ev = run_contract(m, "f-rules-check")
    assert len(ev) == 7 and all(e.ok for e in ev), [(e.label, e.detail) for e in ev]


def test_headings_labels_and_fences_are_not_prose():
    out = codes('(template t1 :path "d.md" (md "# Title") (section "A" (md "Steps:") (md "```\\nx\\n```") (rule r1))) ' + RULE)
    assert out == []


def test_rule_text_copied_into_md_of_other_template():
    out = codes('(template t1 :path "d.md" (section "A" (rule r1))) '
                '(template t2 :path "e.md" (md "Note: Always read the whole file first.")) ' + RULE)
    assert out == [("L535", "r1")]


def test_placed_twice_and_wrong_template():
    out = codes('(template t1 :path "d.md" (section "A" (rule r1) (rule r1))) '
                '(template t2 :path "e.md" (rule r1)) ' + RULE)
    assert out == [("L537", "r1"), ("L537", "r1")]


def test_top_section_and_kept_without_decision():
    out = codes('(template t1 :path "d.md" (rule r1)) '
                '(rule r1 :text "x" :roles (type1) :in t1 :section "top" :status kept :by inferred)')
    assert out == [("L534", "r1")]


def test_no_trace_no_coverage_codes():
    assert codes('(template t1 :path "d.md" (section "A" (rules)))') == []


def test_not_a_model():
    with pytest.raises(TypeError):
        check(None)
