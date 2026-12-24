"""i-t2-contracts: freeze gate over real files (design/ and the planted defect sample), and the v2 hash record."""
import importlib
import re

import pytest

from taskdagger.fixtures import run_contract
from taskdagger.freeze import explain, freeze_check
from taskdagger.expand import expanded, load_expanded
from taskdagger.freeze_assembly import freeze_hash
from taskdagger.loader import load_suite

FREEZE = re.compile(r'\(freeze (\S+) :recipe 2 :hash "([0-9a-f]{64})"')


@pytest.fixture
def ad(monkeypatch, root):
    monkeypatch.chdir(root)
    return importlib.import_module("tests.adapters.t2_contracts")


def test_every_fixture_passes(fixture_rows):
    rows = fixture_rows("i-t2-contracts")
    assert len(rows) == 3 and all(ok for _, ok, _ in rows), rows


def test_c_fixtures_runner_agrees_with_bootstrap(monkeypatch, root, fixture_rows):
    boot = {label: ok for label, ok, _ in fixture_rows("i-t2-contracts")}
    monkeypatch.chdir(root)
    m, _ = load_expanded("design")
    assert {e.label: e.ok for e in run_contract(m, "i-t2-contracts")} == boot


def test_defect_sample_explained_and_unhashed(ad):
    m, _ = load_suite("tests/data/t2/freeze-defects")
    r = freeze_check(m, "c-docstore", registry=ad.registry_at("tests/data/t2/freeze-defects"))
    assert not r.ok and r.hash is None
    assert "c-docstore search: C221 abstract method missing from signature." in explain(r.diagnostics)


def test_sample_without_registry_skips_abc_with_notice(ad):
    m, _ = load_suite("tests/data/t2/freeze-defects")
    codes = {(d.code, d.severity) for d in freeze_check(m, "c-docstore").diagnostics}
    assert ("C220", "info") in codes and not any(c == "C221" for c, _ in codes)


def test_design_hash_record_is_current(ad, root):
    """design/records/freezes.tdg, the single freeze record (dc-redo-tree), covers every design contract and each
    hash equals the freeze hash of the expanded contract (c-freeze-assembly freeze-hash)."""
    recorded = dict(FREEZE.findall((root / "design" / "records" / "freezes.tdg").read_text()))
    m, _ = load_expanded("design")
    ids = ad.contract_ids(m)
    assert sorted(recorded) == sorted(ids)
    pair = expanded(m)
    stale = [cid for cid in ids if recorded[cid] != freeze_hash(m, cid, pair).full]
    assert stale == []
    # S2 (dc-fix6-A): each entry also holds the content digest of the whole expanded contract.
    from taskdagger.expand import content_digest
    contents = dict(re.findall(r'\(freeze (\S+) .*?:content "([0-9a-f]{64})"', (root / "design" / "records" / "freezes.tdg").read_text()))
    assert [cid for cid in ids if contents.get(cid) != content_digest(m.index[cid].node)] == []
