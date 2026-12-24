"""i-t4-work: integration over real files, plus parity of the committed work orders with the expanded contracts."""
import re

import pytest

from taskdagger.aar import compile_findings, validate_aar
from taskdagger.fixtures import run_contract
from taskdagger.expand import load_expanded
from taskdagger.manifest import defaults
from taskdagger.plan import derive_plan
from taskdagger.reader import read_text
from taskdagger.workorder import generate_work_order, split_sections
from taskdagger.writer import write_canonical

PARITY_UNITS = ["c-reader", "c-plan", "c-aar", "c-wash", "c-workorder", "i-t4-work"]


def test_contract_fixtures(fixture_rows):
    rows = fixture_rows("i-t4-work")
    assert len(rows) == 5 and all(ok for _, ok, _ in rows), rows


def test_c_fixtures_runner_agrees(monkeypatch, root):
    monkeypatch.chdir(root)
    m, _ = load_expanded("design")
    ev = run_contract(m, "i-t4-work")
    assert len(ev) == 5 and all(e.ok for e in ev), [(e.label, e.detail) for e in ev]


def test_sample_aar_is_valid_and_targets_tdg(root):
    text = (root / "tests/data/t4/sample-aar.tdg").read_text()
    assert validate_aar({"sample-aar.tdg": text}) == []
    assert [c.files for c in compile_findings({"s": text})] == [("*.tdg",)]


def expanded_blocks(model, plan, unit):
    """{contract id: canonical text} of the unit's own contracts in the expanded model."""
    from taskdagger.workorder import own_contracts
    return {f.id: write_canonical(f.node) for f in own_contracts(model, plan, unit)}


def built_blocks(text):
    sec = dict(split_sections(text)[1])["Contract"]
    a = sec.index("```lisp")
    b = sec.index("```", a + 1)
    return {str(n[1]): write_canonical(n) for n in read_text("\n".join(sec[a + 1:b]))}


@pytest.fixture
def design(root):
    m, _ = load_expanded(str(root / "design"))
    return m, derive_plan(m)[0]


@pytest.mark.parametrize("unit", PARITY_UNITS)
def test_committed_order_carries_the_expanded_contracts(root, design, unit):
    """The committed order (one format, dc-reneg-build7) quotes exactly the unit's expanded contracts."""
    m, p = design
    [path] = list((root / "build/workorders").glob(f"*/{unit}.md"))
    assert built_blocks(path.read_text()) == expanded_blocks(m, p, unit)
