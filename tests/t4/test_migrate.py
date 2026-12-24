"""c-migrate: fixtures (both runners), edge contracts, chunk splitting and purity."""
import copy
import json

import pytest

from taskdagger.fixtures import run_contract
from taskdagger.expand import load_expanded
from taskdagger.migrate import migrate_tdag, migrate_to_json

CIDS = {"f-migrate-to-json": 4, "f-migrate-tdag": 3}


@pytest.mark.parametrize("cid", sorted(CIDS))
def test_contract_fixtures(fixture_rows, cid):
    rows = fixture_rows(cid)
    assert len(rows) == CIDS[cid] and all(ok for _, ok, _ in rows), rows


def test_c_fixtures_runner_agrees(monkeypatch, root):
    monkeypatch.chdir(root)
    m, _ = load_expanded("design")
    for cid, n in CIDS.items():
        ev = run_contract(m, cid)
        assert len(ev) == n and all(e.ok for e in ev), [(e.label, e.detail) for e in ev]


@pytest.fixture
def sample(root):
    return json.loads((root / "tests/data/t4/tdag-sample.json").read_text(encoding="utf-8"))


def test_edge_contract_shape_and_links(sample):
    before = copy.deepcopy(sample)
    dag, _, diags = migrate_to_json(sample)
    assert sample == before and diags == []
    ab = dag["contracts"][0]
    assert ab == {"id": "edge:a:b", "type": "interface", "parties": {"provider": "a", "consumers": ["b"]},
                  "definition": {"description": "b consumes from a: a.py", "side_effects": ["none"]},
                  "scope": "internal", "contract_maturity": "frozen", "fixtures": [
                      {"label": "happy", "input": {"artifacts": ["a.py"]}, "expected_output": {"accepted": True},
                       "auto_generated": True},
                      {"label": "missing input", "input": {"artifacts": []}, "expected_error": "MissingArtifact",
                       "auto_generated": True}]}
    ac = dag["contracts"][1]
    assert (ac["scope"], ac["contract_maturity"], ac["definition"]["description"]) == (
        "boundary", "provisional", "c consumes from a: no shared artifacts")
    a = dag["tasks"][0]
    assert a["metadata"]["contracts"] == {"provides": ["edge:a:b", "edge:a:c"]}
    assert a["contract_ids"] == ["edge:a:b", "edge:a:c"]
    assert dag["tasks"][1]["contract_ids"] == ["edge:a:b"]
    q = dag["chunks"][0]
    assert (q["members"], q["quality_metric"]) == (["a", "b"], 0.5)


def test_queue_with_many_subsystems_splits():
    tasks = [{"id": f"t{i}", "queue_id": "q", "metadata": {"subsystem": f"s{i % 6}"}} for i in range(7)]
    dag, report, _ = migrate_to_json({"epic": {"id": "e"}, "queues": [{"id": "q"}], "tasks": tasks})
    assert [c["id"] for c in dag["chunks"]] == [f"chunk-q-s{i}" for i in range(6)]
    assert dag["chunks"][0]["members"] == ["t0", "t6"]
    assert dag["chunks"][1]["quality_metric"] == 1.0 and report["contracts"] == 0


def test_duplicate_id_stops_migration():
    forms, report, diags = migrate_tdag({"tasks": [{"id": "a"}, {"id": "a"}]})
    assert (forms, report) == ([], None)
    assert [(d.code, d.subject) for d in diags] == [("MG003", "a")]


def test_cycle_subject_is_smallest_id():
    t = {"tasks": [{"id": "z", "dependencies": ["m"]}, {"id": "m", "dependencies": ["z"]}, {"id": "a"}]}
    _, _, diags = migrate_to_json(t)
    assert [(d.code, d.subject) for d in diags] == [("MG001", "m")]


def test_deterministic(sample):
    assert migrate_tdag(sample)[0] == migrate_tdag(sample)[0]
