"""c-aliases: fixtures (both runners) plus alias-table edges."""
import copy

import pytest

from taskdagger.aliases import check_contract_json, normalise, schema_check
from taskdagger.fixtures import run_contract
from taskdagger.expand import load_expanded

CIDS = {"f-normalise": 6, "f-schema-check": 3, "f-check-contract-json": 4}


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


def codes(diags):
    return [(d.code, d.severity, d.subject) for d in diags]


def test_input_never_mutated_and_aliases_removed():
    dag = {"contracts": [{"id": "c", "from": ["p", "z"], "to": "q", "maturity": "violated",
                          "invariants": ["i"], "side_effects": ["none"]}]}
    before = copy.deepcopy(dag)
    out, diags = normalise(dag)
    assert dag == before
    assert out["contracts"][0] == {"id": "c", "contract_maturity": "broken",
                                   "parties": {"provider": "p", "consumers": ["q"]},
                                   "definition": {"invariants": ["i"], "side_effects": ["none"]}}
    assert ("U003", "warning", "contract c contract_maturity") in codes(diags)
    assert not any(d.code == "U002" and d.subject.endswith("contract_maturity") for d in diags)


def test_union_keeps_metadata_contracts_and_order():
    dag = {"tasks": [{"id": "t", "contract_ids": ["a"],
                      "metadata": {"contracts": {"provides": ["b", "a"], "requires": ["c"]}}}]}
    out, diags = normalise(dag)
    t = out["tasks"][0]
    assert t["contract_ids"] == ["a", "b", "c"]
    assert t["metadata"]["contracts"] == {"provides": ["b", "a"], "requires": ["c"]}
    assert codes(diags) == [("U002", "info", "task t contract_ids")]


def test_empty_values_never_conflict_nor_supply():
    out, diags = normalise({"chunks": [{"id": "k", "members": ["a"], "task_ids": [], "member_task_ids": None}]})
    assert diags == [] and out["chunks"][0] == {"id": "k", "members": ["a"]}


def test_equal_spellings_do_not_conflict():
    out, diags = normalise({"chunks": [{"id": "k", "members": ["a"], "task_ids": ["a"]}]})
    assert diags == [] and out["chunks"][0] == {"id": "k", "members": ["a"]}


def test_wrong_type_is_u005_and_left_unchanged():
    out, diags = normalise({"chunks": [{"id": "k", "task_ids": "a"}]})
    assert codes(diags) == [("U005", "error", "chunk k members")]
    assert out["chunks"][0] == {"id": "k", "task_ids": "a"}


def test_canonical_violated_maps_to_broken():
    out, diags = normalise({"contracts": [{"id": "c", "contract_maturity": "renegotiating"}]})
    assert out["contracts"][0]["contract_maturity"] == "broken"
    assert codes(diags) == [("U003", "warning", "contract c contract_maturity")]


def test_schema_ready_needs_frozen_requires():
    dag = {"tasks": [{"id": "t", "metadata": {"contracts": {"provides": ["x"], "requires": ["y"]}}}],
           "contracts": [{"id": "y", "maturity": "frozen"}]}
    r = schema_check(dag)
    assert (r.with_contract_ids, r.contract_ready, r.mapped) == (
        (0, 1), (0, 1), {"task/contract_ids": 1, "contract/contract_maturity": 1})
    dag["contracts"][0]["maturity"] = "provisional"
    assert schema_check(dag).contract_ready == (0, 0)


def test_conflict_count():
    r = schema_check({"chunks": [{"id": "k", "members": ["a"], "task_ids": ["b"]}]}, True)
    assert r.conflicts == 1 and r.diagnostics[0].severity == "warning"


def test_check_contract_json_missing_parent_reports_parent_only():
    ds = check_contract_json({"id": "c", "name": "n", "type": "schema", "contract_maturity": "frozen",
                              "scope": "global", "fixtures": [{"label": "x"}]})
    assert codes(ds) == [("U010", "error", "contract c definition"), ("U010", "error", "contract c parties"),
                         ("U012", "error", "contract c fixtures[0]"), ("U014", "error", "contract c scope")]
