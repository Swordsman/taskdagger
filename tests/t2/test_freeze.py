"""c-freeze: fixtures (both runners) plus edge cases."""
import re

import pytest

from taskdagger.diag import Diagnostic
from taskdagger.fixtures import run_contract
from taskdagger.freeze import EXPLAIN, apply_mode, explain, freeze_check
from taskdagger.loader import load_texts
from taskdagger.expand import load_expanded

CIDS = [("f-apply-mode", 4), ("f-freeze-check", 4), ("f-explain", 3)]
HDR = '(suite s :title "t" :version "1" :status draft) '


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


def test_every_documented_code_has_an_explanation(root):
    text = (root / "design" / "contracts" / "modules" / "t2-contracts.tdg").read_text()
    documented = set(re.findall(r"\bC[12]\d\d\b", text))
    assert documented <= set(EXPLAIN), documented - set(EXPLAIN)


def test_spec_only_still_refuses_illegal_move_and_enforced_blocks_unpinned():
    m = load_texts({"s.tdg": HDR + '(contract c-a :level function :maturity frozen :interface (interface :invariants ("external x")))'})[0]
    r = freeze_check(m, "c-a", mode="spec-only")
    assert not r.ok and r.hash is None and "C206" in {d.code for d in r.diagnostics}
    assert [d.severity for d in apply_mode([Diagnostic("C291", "info", "m")], "enforced")] == ["info"]


def test_single_c209_and_maturity_untouched():
    m = load_texts({"s.tdg": HDR + '(contract t :level function :maturity frozen :interface (interface :signature (bundle :a Str))) '
                    '(contract c :level function :maturity provisional :interface (interface :signature "s" '
                    ':invariants ("identical to t" "requires field a" "passes filter t")))'})[0]
    r = freeze_check(m, "c")
    assert [d.code for d in r.diagnostics].count("C209") == 1
    assert str(m.index["c"].fields["maturity"]) == "provisional"


def test_explain_substitutes_field_and_joins_lines():
    out = explain([Diagnostic("C221", "error", "m", subject="c-s search"), Diagnostic("C251", "error", "m", subject="c :x")])
    assert out.splitlines()[1].endswith("Fix: add x to the filter's accepts set or stop producing it.")


def test_field_placeholder_only_where_subject_has_a_field():
    for code, (_, fix) in EXPLAIN.items():
        if "{field}" in fix:
            assert code not in ("C120", "C221"), code
