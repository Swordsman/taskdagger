"""i-t1: the real design suite loads clean, and c-fixtures agrees with the bootstrap runner on every t0/t1 fixture."""
import importlib

import pytest

from taskdagger.expand import load_expanded
from taskdagger.fixtures import run_contract
from taskdagger.loader import load_suite

@pytest.fixture
def ad(monkeypatch, root):
    monkeypatch.chdir(root)
    return importlib.import_module("tests.adapters.t1")


def test_contract_fixtures(fixture_rows):
    rows = dict((label, ok) for label, ok, _ in fixture_rows("i-t1"))
    assert rows == {"own suite loads": True, "own t0 and t1 fixtures pass": True,
                    "own suite packs and unpacks": True, "defects reported": True}


def test_no_t0_t1_fixture_fails(ad):
    assert list(ad.integration("design", ["c-t0", "c-t1"])) == []


def test_design_model_shape(ad):
    m, d = load_expanded("design")  # contracts exist only as macro calls in source (m-contracts-to-source)
    assert d == [] and len(m.index) > 300 and "c-t1" in m.index and "contract" in m.vocab.forms
    leaves = [l.id for l in ad.tier_leaves(m, ["c-t0", "c-t1"])]
    assert "f-load-vocab" in leaves and "f-read-text" in leaves and "i-t1" not in leaves


def test_bootstrap_runner_and_c_fixtures_agree(ad, fixture_rows):
    m, _ = load_expanded("design")
    leaves = ad.tier_leaves(m, ["c-t0", "c-t1"])
    total = 0
    for leaf in leaves:
        ours = [(e.label, e.ok) for e in run_contract(m, leaf.id)]
        boot = [(label, ok) for label, ok, _ in fixture_rows(leaf.id)]
        assert ours == boot, leaf.id
        total += len(ours)
    assert total >= 100


def test_design_expands_without_errors(ad):
    from taskdagger.expand import collect_macros, expand_tree, load_expanded
    m, _ = load_expanded("design")
    table, diags = collect_macros(m)
    e = expand_tree(m, table)
    assert diags == [] and e.diagnostics == [] and any(p.startswith("expanded/") or p.endswith(".tdg") for p in e.outputs)


def test_design_pack_roundtrip(ad):
    assert ad.pack_roundtrip("design") == []
