"""c-lint-checks: the tree's check predicates and reachable citations run in lint (dc-fix6-A)."""
import hy  # noqa: F401
import pytest

from taskdagger.loader import load_texts
from taskdagger.lint import lint
from taskdagger.lint_checks import check, interface_checks

H = '(suite s :title "t" :version "1" :status draft) '


def model(text):
    m, diags = load_texts({"s.tdg": H + text})
    assert diags == [], diags
    return m


def codes(diags):
    return sorted((d.code, d.subject) for d in diags)


def match(text, quote):
    return "ok" if quote in text else "mismatch"


def test_interface_checks_reads_only_the_interface():
    m = model('(contract c-a :level function :interface (interface :description "d" '
              ':checks ((check one :of c-a true) (check two :of c-a false))))')
    assert [str(c[1]) for c in interface_checks(m.index["c-a"])] == ["one", "two"]
    assert interface_checks(model('(contract c-b :level function)').index["c-b"]) == []


def test_checks_run_in_the_lint_runner_after_rules():
    m = model('(contract c-a :level function :interface (interface :checks ((check never :of c-a false))))')
    from taskdagger.lint import RULE_SETS
    assert list(RULE_SETS).index("checks") == list(RULE_SETS).index("rules") + 1
    assert ("L541", "check never") in codes(lint(m, rules=("checks",))[1])


def test_file_cite_runs_with_effects(tmp_path):
    from taskdagger.loader import load_suite
    (tmp_path / "src.md").write_text("The quote is here.\n")
    text = ('(claim cl-a :text "x" :cites ((cite :file "src.md" :quote "quote is here")))'
            ' (claim cl-b :text "y" :cites ((cite :file "src.md" :quote "not there")))'
            ' (claim cl-c :text "z" :cites ((cite :file "gone.md" :quote "q")))')
    (tmp_path / "suite.tdg").write_text(H.replace("draft)", 'draft :contains ("c.tdg"))') + "\n")
    (tmp_path / "c.tdg").write_text(text + "\n")
    m, diags = load_suite(str(tmp_path))
    assert diags == [], diags

    def read(path):
        with open(path, encoding="utf-8") as f:
            return f.read()

    got = codes(check(m, {"read-file": read, "match-quote": match}))
    assert ("L542", "cl-b") in got and ("L543", "cl-c") in got and all(s != "cl-a" for _, s in got)


def test_cites_need_their_effects():
    m = model('(claim cl-a :text "x" :cites ((cite :url "https://example.invalid/" :quote "q")))')
    assert check(m) == []
    assert check(m, {"read-file": str, "match-quote": match}) == []


def test_type_error_for_non_model():
    with pytest.raises(TypeError):
        check(5)
