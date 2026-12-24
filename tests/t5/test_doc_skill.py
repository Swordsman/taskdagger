"""d-skill: fixtures through both runners; the doc is the c-derive view of its template (regenerated
byte for byte, never hand-edited); every rule of the template lives in design/skill/skill.tdg and renders; hygiene;
the contract's invariant phrases."""
import re
from pathlib import Path

import pytest

import hy  # noqa: F401
from taskdagger.derive import render_view
from taskdagger.fixtures import run_contract
from taskdagger.lint_rules import check as rules_check
from taskdagger.expand import load_expanded
from taskdagger.model import field
from taskdagger.nodes import Kw, SList

ROOT = Path(__file__).resolve().parents[2]
CID = "d-skill"
TDG = "design/skill/skill.tdg"
VIEWS = {'skill/SKILL.md': 't-skill'}
DOC = "skill/SKILL.md"
HEADINGS = ['Pipeline', 'Phase router', 'Core rules', 'For users', 'References']
MUST = ['spec > fulfilled contracts > plan > implementations', 'Phase 1.5', 'planning or review only', 'ask type 0 one question', 'Harness placement', 'I have a spec', 'Never load the whole plan into a worker', "never does a worker's job", 'Batch tool calls', 'Formats are built for agents', 'Composability is structural', 'Fulfilled contracts are shareable', 'GitHub issues', 'Tools are run, never read', 'references/economics.md']
SHOWN = ("restored", "told", "type0")


@pytest.fixture(scope="module")
def model():
    return load_expanded(str(ROOT / "design"))[0]


def text(rel=DOC):
    return (ROOT / rel).read_text(encoding="utf-8")


def template_rules(model, tid):
    return [f for f in model.forms if f.head == "rule" and str(field(f, "in")) == tid]


def placed(node):
    out = set()
    for x in node:
        if isinstance(x, SList) and len(x) == 2 and str(x[0]) == "rule":
            out.add(str(x[1]))
        elif isinstance(x, SList):
            out |= placed(x)
    return out


def test_fixtures(fixture_rows):
    rows = fixture_rows(CID)
    assert rows and all(ok for _, ok, _ in rows), rows


def test_c_fixtures_runner_agrees(monkeypatch, model):
    monkeypatch.chdir(ROOT)
    ev = run_contract(model, CID)
    assert ev and all(e.ok for e in ev), [(e.label, e.detail) for e in ev]


@pytest.mark.parametrize("rel,tid", sorted(VIEWS.items()))
def test_file_is_the_regenerated_view(model, rel, tid):
    assert render_view(model, "template", template=tid) == text(rel)


@pytest.mark.parametrize("rel,tid", sorted(VIEWS.items()))
def test_template_and_rules_live_in_owned_tree_file(model, rel, tid):
    t = [f for f in model.forms if f.head == "template" and f.id == tid]
    assert len(t) == 1 and "design/" + t[0].file == TDG
    assert str(field(t[0], "path")) == "../" + rel
    assert [r.id for r in template_rules(model, tid) if "design/" + r.file != TDG] == []


@pytest.mark.parametrize("rel,tid", sorted(VIEWS.items()))
def test_every_rule_renders(model, rel, tid):
    t = next(f for f in model.forms if f.head == "template" and f.id == tid)
    pl, doc = placed(t.node), text(rel)
    rules = template_rules(model, tid)
    hidden = [r.id for r in rules if r.id not in pl and str(field(r, "status")) not in SHOWN]
    assert hidden == []
    assert [r.id for r in rules if str(field(r, "text")) not in doc] == []
    assert [r.id for r in rules if str(field(r, "by")) == "type0" and not field(r, "quote")] == []


def test_rule_lint_clean_for_this_unit(model):
    ids = {r.id for tid in VIEWS.values() for r in template_rules(model, tid)} | set(VIEWS.values())
    assert [(d.code, d.subject) for d in rules_check(model) if d.subject in ids] == []


def test_required_headings_in_order():
    found = re.findall(r"^## +(.+?) *$", text(), flags=re.M)
    assert [h for h in found if h in HEADINGS] == HEADINGS


def test_references_resolve():
    t = text()
    refs = re.findall(r"`((?:references|wash)/[^`\s]+\.md)`", t) + re.findall(r"\]\(([^)#]+)\)", t)
    assert [r for r in refs if not (ROOT / "skill" / r).exists()] == []


def test_hygiene():
    for rel in VIEWS:
        t = text(rel)
        assert t.endswith("\n") and not t.endswith("\n\n"), rel
        assert len(re.findall(r"^```", t, flags=re.M)) % 2 == 0, rel
        assert re.search(r"[^\x00-\x7f]", t) is None, rel + ": non-ASCII character (em dash?)"
        assert re.search(r"/home/|/root/|/Users/|C:\\Users", t) is None, rel
        lines = [l for l in t.splitlines() if l.strip()]
        assert [a for a, b in zip(lines, lines[1:]) if a == b] == [], rel


def test_invariant_phrases():
    low = re.sub(r"\s+", " ", text().lower())
    assert [m for m in MUST if m.lower() not in low] == []


REFS = ["aar", "brownfield", "decomposition", "design-phase", "economics", "executor", "handoff",
        "orchestrator", "tools", "verification", "wash", "workers"]


def test_frontmatter():
    m = re.match(r"---\nname: taskdagger\ndescription: \"([^\"]+)\"\n---\n", text())
    assert m and len(m.group(1)) < 60


def test_each_reference_named_once_under_references():
    section = text().split("## References", 1)[1]
    for r in REFS:
        assert section.count(f"`references/{r}.md`") == 1, r
    assert sorted(p.stem for p in (ROOT / "skill/references").glob("*.md")) == sorted(REFS)


def test_dag_json_route_goes_through_validation_and_freezing():
    line = next(l for l in text().splitlines() if "I have a dag.json" in l)
    a, b, c = line.find("to-sexpr"), line.find("Validating a suite"), line.find("Freezing")
    assert -1 < a < b < c, line


def test_router_names_who_runs_each_phase():
    section = text().split("## Phase router", 1)[1].split("## Core rules", 1)[0]
    rows = [l for l in section.splitlines() if l.startswith("| ") and not l.startswith("| Signal") and "---" not in l]
    assert rows and all(len([c for c in r.split("|") if c.strip()]) == 4 for r in rows)
