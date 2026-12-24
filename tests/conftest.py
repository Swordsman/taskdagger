"""Shared test setup: taskdagger root and src on sys.path, hy imported, fixture runner exposed."""
import sys
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent.parent
for p in (str(ROOT / "tools"), str(ROOT / "src"), str(ROOT)):
    if p not in sys.path:
        sys.path.insert(0, p)

import hy  # noqa: E402,F401  (must precede any .hy import)


def contract_fixture_rows(cid):
    """[(label, ok, detail)] for every fixture of contract CID, via the bootstrap runner."""
    import run_fixtures
    from tdg_units import load_design
    design = load_design(ROOT)
    return [run_fixtures.run_fixture(fx, entry, hy)
            for _, entry, fx in run_fixtures.fixtures_of(design, cid, ROOT)]


@pytest.fixture
def fixture_rows(monkeypatch):
    """Call fixture_rows(cid) inside a test; runs with cwd at the taskdagger root."""
    monkeypatch.chdir(ROOT)
    return contract_fixture_rows


@pytest.fixture
def root():
    return ROOT
