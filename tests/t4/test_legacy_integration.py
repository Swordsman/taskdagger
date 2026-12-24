"""i-t4-legacy: integration over real legacy files (sift, a migrated tdag, Dragonglass)."""
import json

import hy  # noqa: F401
import pytest

from taskdagger.aliases import schema_check
from taskdagger.fixtures import run_contract
from taskdagger.expand import load_expanded



def test_contract_fixtures(fixture_rows):
    rows = fixture_rows("i-t4-legacy")
    assert len(rows) == 6
    assert all(ok for label, ok, _ in rows), rows


def test_dragonglass_regression(fixture_rows):
    rows = dict((label, ok) for label, ok, _ in fixture_rows("i-t4-legacy"))
    assert rows["dragonglass frozen 29 not falsely rejected"]


def test_c_fixtures_runner_agrees(monkeypatch, root, fixture_rows):
    monkeypatch.chdir(root)
    m, _ = load_expanded("design")
    ev = {e.label: e.ok for e in run_contract(m, "i-t4-legacy")}
    assert ev == {label: ok for label, ok, _ in fixture_rows("i-t4-legacy")}


def test_dragonglass_no_codes(root, monkeypatch):
    from tests.adapters.t4_legacy import integration
    monkeypatch.chdir(root)
    assert list(integration("freeze-no-false-reject", "tests/data/t4/dragonglass/frozen-contracts.json")) == []


def test_sift_hx013_counts(root):
    dag = json.loads((root / "tests/data/t4/sift-dag.json").read_text(encoding="utf-8"))
    r = schema_check(dag)
    assert (r.tasks, r.with_contract_ids, r.contract_ready, r.conflicts) == (41, (0, 41), (0, 32), 0)
