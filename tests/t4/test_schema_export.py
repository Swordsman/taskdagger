"""c-schema-export: fixtures (both runners) plus export determinism and validator edge cases."""
import pytest
import hy  # noqa: F401

from taskdagger.fixtures import run_contract
from taskdagger.expand import load_expanded
from taskdagger.reader import read_file, read_text
from taskdagger.vocab import load_vocab
from taskdagger.writer import write_canonical
from taskdagger.schema_export import export_schema, schema_text, validate_form, validate_legacy

CIDS = [("f-export-schema", 3), ("f-validate-form", 4)]
MINI = ["tests/data/t4/mini-vocab.tdg"]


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


def test_export_is_deterministic_sorted_and_readable():
    v = load_vocab()
    text = schema_text(v)
    assert text == schema_text(load_vocab())
    assert "{" not in text  # s-expression only, no JSON
    node = read_text(text)[0]
    assert write_canonical(node) == text
    heads = [str(n[1]) for n in node if isinstance(n, list) and n and n[0] == "form-schema"]
    assert heads == sorted(v.forms) and str(node[-1][0]) == "legacy-shape"


def test_core_export_accepts_every_design_form(root):
    schema = export_schema(load_vocab())
    bad = []
    paths = sorted((root / "design").rglob("*.tdg"))
    # project macro calls are checked after expansion (c-loader, dc-reneg-build1); their expansion is under design/contracts
    macros = {str(n[1]) for p in paths for n in read_file(str(p)) if type(n).__name__ == "SList" and str(n[0]) == "macro"}
    for path in paths:
        for node in read_file(str(path)):
            if type(node).__name__ != "SList" or str(node[0]) in macros:
                continue
            errs = validate_form(schema, node)
            if errs:
                bad.append((path.name, str(node[0]), errs[:3]))
    assert bad == []


@pytest.mark.parametrize("text,want", [
    ('(option 5 :reason "r")', ["option/1: expected sym"]),
    ('(option x :reason "r" :extra 1)', ["option: unknown field extra"]),
    ('(option :reason "r")', ["option: missing positional item 1"]),
    ('(option x y :reason "r")', ["option: extra positional item 2"]),
    ("x", [": not a non-empty list with a symbol head"])])
def test_validate_reasons(text, want):
    assert validate_form(export_schema(load_vocab(MINI)), read_text(text)[0]) == want


def test_validate_legacy():
    s = export_schema(load_vocab(MINI))
    assert validate_legacy(s, {"tasks": [{"id": "a", "x": 1}]}) == []
    assert validate_legacy(s, {"epic": {}}) == [": missing required key tasks"]
    assert validate_legacy(s, {"tasks": [{"name": 3}]}) == sorted([
        "/tasks/0: missing required key id", "/tasks/0/name: expected str"])
    assert validate_legacy(s, {"tasks": "no"}) == ["/tasks: expected (list dag-task)"]
