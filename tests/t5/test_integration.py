"""i-t5-surface: integration fixtures (both runners) plus checks that the run leaves design/ untouched and that each
blocked fixture fails for its reported reason only (build/reports/i-t5-surface.md)."""
import hashlib
import os
from pathlib import Path

import hy
import pytest

import tests.adapters.t5_surface as S
from taskdagger.expand import load_expanded
from taskdagger.fixtures import run_contract

CID = "i-t5-surface"
clean = getattr(S, hy.mangle("clean?"))
LABELS = {"documented lifecycle", "own suite end to end", "legacy dag", "bundle check", "multiedit suite",
          "tools table in sync", "expansion drift caught", "unknown case"}
# None blocked: the work-orders :outputs row lost :interim (dc-reneg-build7), so an edited order is L601.
BLOCKED = set()


def tree_hash(d):
    h = hashlib.sha256()
    for p in sorted(Path(d).rglob("*")):
        if p.is_file():
            h.update(p.as_posix().encode() + p.read_bytes())
    return h.hexdigest()


def test_contract_fixtures(fixture_rows):
    rows = fixture_rows(CID)
    assert {label for label, _, _ in rows} == LABELS
    assert {label for label, ok, _ in rows if ok} == LABELS - BLOCKED, rows


def test_c_fixtures_runner_agrees_and_design_untouched(monkeypatch, root):
    monkeypatch.chdir(root)
    before = tree_hash("design")
    m, _ = load_expanded("design")
    ev = run_contract(m, CID)
    assert {e.label for e in ev if e.ok} == LABELS - BLOCKED, [(e.label, e.detail) for e in ev]
    assert tree_hash("design") == before


def test_unknown_case_is_key_error():
    with pytest.raises(KeyError):
        S.integration("nope")


def test_parse_result_reads_the_sexp_form():
    r = S.parse_result('(result :data ("a" "b") :diagnostics ((:code "X1" :message "m" :severity "error")) :exit 1)\n')
    assert r["data"] == ["a", "b"] and S.codes(r) == ["X1"] and S.errors(r) == ["X1"]
    assert r["exit"] == 1 and not clean(r)


def test_table_commands_reads_only_commands_section():
    text = "# T\n\n## Commands\n\n| Command | A |\n|---|---|\n| `x` | |\n| `y` | |\n\n## Other\n\n| `z` | |\n"
    assert S.table_commands(text) == {"x", "y"}
    assert S.table_commands("no table\n") == set()


def test_legacy_case_clean(monkeypatch, root):
    monkeypatch.chdir(root)
    assert S.integration("legacy") == {"failed": []}


def test_lifecycle_author_writes_the_expansion_with_the_cli(monkeypatch, root, tmp_path):
    """The documented expand step writes the core expansion, so lint has no L602 and expand --check is clean."""
    monkeypatch.chdir(root)
    w = {"tmp": str(tmp_path), "p": str(tmp_path / "proj")}
    assert S.s_scaffold(w) and S.s_author(w)
    assert os.path.isfile(os.path.join(w["p"], "design", "expanded", "contracts", "calc.tdg"))
    S.edit(w["p"], "design/expanded/contracts/calc.tdg", "c-add", "c-add2")
    r = S.td(w["p"], "expand", "--check")
    assert r["exit"] == 1 and S.codes(r) == ["L601"]
    assert clean(S.td(w["p"], "expand")) and clean(S.td(w["p"], "expand", "--check"))
