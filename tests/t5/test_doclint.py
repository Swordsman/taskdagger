"""c-doclint: fixtures (both runners) plus fences, references, headings and terms edge cases."""
import pytest

from taskdagger.doclint import doc_lint
from taskdagger.fixtures import run_contract
from taskdagger.expand import load_expanded


def test_contract_fixtures(fixture_rows):
    rows = fixture_rows("f-doc-lint")
    assert len(rows) == 9 and all(ok for _, ok, _ in rows), rows


def test_c_fixtures_runner_agrees(monkeypatch, root):
    monkeypatch.chdir(root)
    m, _ = load_expanded("design")
    ev = run_contract(m, "f-doc-lint")
    assert len(ev) == 9 and all(e.ok for e in ev), [(e.label, e.detail) for e in ev]


def lint(tmp_path, text, **kw):
    p = tmp_path / "doc.md"
    p.write_text(text)
    kw.setdefault("headings", [])
    kw.setdefault("budget", None)
    return doc_lint(str(p), skill_root=str(tmp_path), **kw)


def codes(diags):
    return sorted((d.code, d.subject) for d in diags)


def test_fenced_content_is_not_prose(tmp_path):
    text = "# A\n\n```\n# Exit gate\nx\nx\nmany words here\n```\n"
    ds = lint(tmp_path, text, headings=["Exit gate"], budget=2)
    assert codes(ds) == [("DL001", "Exit gate")]


def test_references_resolve_against_skill_root(tmp_path):
    (tmp_path / "references").mkdir()
    (tmp_path / "references" / "here.md").write_text("x\n")
    text = "# A\n\n[ok](references/here.md#part) and `scripts/run.py` and [web](https://x.y)\n"
    assert codes(lint(tmp_path, text)) == [("DL002", "scripts/run.py")]


def test_heading_any_level_exact_text(tmp_path):
    ds = lint(tmp_path, "### Exit gate ##\n\nbody\n", headings=["Exit gate", "exit gate"])
    assert codes(ds) == [("DL001", "exit gate")]


def test_custom_terms_and_token_match(tmp_path):
    ds = lint(tmp_path, "# A\n\nchlorine and Foo.\n", terms={"foo": "x", "chl": "y"})
    assert codes(ds) == [("DL003", "foo")]


def test_repeat_skips_blank_lines_and_rules(tmp_path):
    ds = lint(tmp_path, "# A\n\nsame\n\nsame\n---\n---\n")
    assert codes(ds) == [("DL005", str(tmp_path / "doc.md") + ":5")]


def test_no_trailing_newline_truncated(tmp_path):
    assert [d.code for d in lint(tmp_path, "# A\nbody")] == ["DL006"]


def test_type_errors(tmp_path):
    p = tmp_path / "doc.md"
    p.write_text("# A\n")
    with pytest.raises(TypeError):
        doc_lint(5, [], None)
    with pytest.raises(TypeError):
        doc_lint(str(p), "Intro", None)
    with pytest.raises(TypeError):
        doc_lint(str(p), [], True)
