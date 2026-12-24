"""c-scaffold: fixtures (both runners) plus file content and error paths."""
import pytest

from taskdagger.fixtures import run_contract
from taskdagger.lint_layers import check
from taskdagger.loader import load_suite
from taskdagger.expand import load_expanded
from taskdagger.scaffold import ScaffoldError, scaffold_suite

BRIEF = {"thesis": "x" * 100, "problem": "p", "solution-shape": "s",
         "success-criteria": ["fast", "safe"], "non-goals": ["gui", "cloud"], "open-questions": ["q"]}


@pytest.mark.parametrize("cid,n", [("f-scaffold-suite", 4)])
def test_contract_fixtures(fixture_rows, cid, n):
    rows = fixture_rows(cid)
    assert len(rows) == n and all(ok for _, ok, _ in rows), rows


def test_c_fixtures_runner_agrees(monkeypatch, root):
    monkeypatch.chdir(root)
    m, _ = load_expanded("design")
    ev = run_contract(m, "f-scaffold-suite")
    assert len(ev) == 4 and all(e.ok for e in ev), [(e.label, e.detail) for e in ev]


def test_dict_brief_full_content(tmp_path):
    root = tmp_path / "new"
    assert scaffold_suite(BRIEF, str(root)) == ["design/suite.tdg", "design/mission.tdg",
                                                "design/spec.tdg", "design/scenarios.tdg"]
    root = root / "design"
    m, diags = load_suite(str(root))
    assert diags == []
    assert sorted((d.code, d.subject) for d in check(m)) == [("L206", "w-1"), ("L206", "w-2")]
    from taskdagger.lint import lint
    full = lint(m)[1]
    # dc-fix6-A: no convention stub (a convention needs a traced why), so L512 warns until one is written.
    assert sorted((d.code, d.subject) for d in full if d.severity != "info") == [("L206", "w-1"), ("L206", "w-2"),
                                                                              ("L512", "convention")]
    assert sorted(str(f.fields["kind"]) for f in m.forms if f.head == "scenario") == sorted(
        ["common", "failure", "novel", "performance", "self-modification", "unanticipated"])
    oq = [f for f in m.forms if f.head == "open-question"]
    assert [f.id for f in oq] == ["oq-1", "oq-drafts"] and str(oq[0].fields["owner"]) == "type 0"
    assert "w-1, w-2" in str(oq[1].fields["text"]) and "sc-6" in str(oq[1].fields["text"])
    suite = m.index[[f.id for f in m.forms if f.head == "suite"][0]]
    assert suite.fields["title"] == "x" * 80
    mission = (root / "mission.tdg").read_text()
    assert ";" not in "".join(line.split('"')[0] for t in root.glob("*.tdg") for line in t.read_text().splitlines())
    st = (root / "suite.tdg").read_text()
    assert ':views ((view "docs" :render docs' in st and ":outputs ((output views :path \":views\" :generator c-derive" in st
    assert "(why-not wn-2 :term non-goal-2 :reason \"cloud\" :revisit-when never :by type0 :source \"intent brief " in mission
    assert [f.id for f in m.forms if f.head == "phase"] == ["design", "build", "verify"]


def test_missing_field_and_bad_text():
    with pytest.raises(ScaffoldError) as e:
        scaffold_suite({"thesis": "t"}, "unused")
    assert e.value.code == "Z002"
    for text in ['(intent-brief a :thesis "t") (intent-brief b :thesis "t")', "(intent-brief", ""]:
        with pytest.raises(ScaffoldError) as e:
            scaffold_suite(text, "unused")
        assert e.value.code == "Z003"


def test_root_is_a_file(tmp_path):
    f = tmp_path / "f"
    f.write_text("x")
    with pytest.raises(ScaffoldError) as e:
        scaffold_suite(BRIEF, str(f))
    assert e.value.code == "Z001"
