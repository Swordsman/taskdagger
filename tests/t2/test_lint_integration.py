"""i-t2-lint: lint over real files (design/ and the planted broken suite).

The design defects found in redo build round 2 (L303 wash-slot, L504 wt-base, L504 wt-expand) were fixed by
dc-reneg-build2, so design/ lints clean.
"""
import importlib

import hy
import pytest

from taskdagger.fixtures import run_contract
from taskdagger.expand import load_expanded

@pytest.fixture
def ad(monkeypatch, root):
    monkeypatch.chdir(root)
    return importlib.import_module("tests.adapters.t2_lint")


def rows(fixture_rows):
    return {label: (ok, detail) for label, ok, detail in fixture_rows("i-t2-lint")}


DESIGN_DEFECTS = set()


def test_fixtures_without_design_dependency_pass(fixture_rows):
    r = rows(fixture_rows)
    assert len(r) == 4 and r["planted defects found"][0] and r["missing root"][0], r


def test_every_fixture_passes(fixture_rows):
    r = rows(fixture_rows)
    assert len(r) == 4 and all(ok for ok, _ in r.values()), r


def test_design_lint_reports_exactly_the_known_defects(ad):
    assert {(d.code, d.subject) for d in ad.lint_root("design")} == DESIGN_DEFECTS


def test_every_check_tdg_case_flagged(ad):
    cases = ad.case_texts("tools/test_check_tdg.py")
    assert len(cases) == 8 and all(map(getattr(ad, hy.mangle("case-flagged?")), cases))


def test_c_fixtures_runner_agrees_with_bootstrap(monkeypatch, root, fixture_rows):
    boot = {label: ok for label, (ok, _) in rows(fixture_rows).items()}
    monkeypatch.chdir(root)
    m, _ = load_expanded("design")
    assert {e.label: e.ok for e in run_contract(m, "i-t2-lint")} == boot


def test_broken_suite_planted_defects_exact(ad):
    got = {(d.code, d.subject) for d in ad.lint_root("tests/data/t2/broken-suite")}
    assert {("L101", "what t-bad :for"), ("L206", "w-alone"), ("L405", "f-bad")} <= got


def test_design_lints_clean(ad):
    assert ad.lint_root("design") == []


def test_own_suite_case_used_alone(ad):
    assert ad.case_suite('(suite s0 :title "t" :version "1" :status draft)').startswith("(suite s0")
    assert ad.case_suite("(bogus x)").startswith(ad.HEADER)
