"""i-t4-docs: integration over taskdagger's own design/ suite (temp copies only).

Every fixture, the c-bridge schema-dag step and the c-derive views-check included, must pass.
"""
import pytest
import hy  # noqa: F401

from taskdagger.fixtures import run_contract
from taskdagger.expand import load_expanded


_ROWS = {}


@pytest.fixture
def rows(fixture_rows):
    """i-t4-docs fixture rows, run once per test module."""
    if "r" not in _ROWS:
        _ROWS["r"] = fixture_rows("i-t4-docs")
    return _ROWS["r"]


def label_status(rows):
    return {label: ok for label, ok, _ in rows}


def test_fixture_count(rows):
    assert len(rows) == 8


@pytest.mark.parametrize("label", [
    "own docs fresh", "own docs deterministic", "tamper detected", "core schema validates own forms",
    "own suite as dag.json validates", "spec local cites hold", "own glosses pass STE", "own views fresh"])
def test_fixture(rows, label):
    got = {lab: (ok, det) for lab, ok, det in rows}
    assert got[label][0], got[label][1]


def test_labels_match_contract(rows):
    assert "own views fresh" in label_status(rows)


def test_c_fixtures_runner_agrees(monkeypatch, root):
    monkeypatch.chdir(root)
    m, _ = load_expanded("design")
    ev = {e.label: e.ok for e in run_contract(m, "i-t4-docs")}
    assert len(ev) == 8 and all(ev.values()), ev


def test_prose_check_finds_planted_unknown_id(root, tmp_path):
    import shutil
    from tests.adapters.t4_docs import prose_check
    s = tmp_path / "suite"
    shutil.copytree(root / "design", s)
    (s / "prose" / "extra.md").write_text("## New (w-parallel, w-gone)\n\n| x-missing | y |\n")
    found = [x for x in prose_check(str(s)) if x.startswith("extra.md")]
    assert found == ["extra.md: cites unknown id w-gone", "extra.md: cites unknown id x-missing"]


def test_ste_own_flags_planted_ambiguity():
    from taskdagger.gloss import ste_check
    d = ste_check(["Readiness gates chunk."], {"chunk": ["module contract", "byte range"]})
    assert [(x.code, x.severity) for x in d] == [("GL013", "error")]
