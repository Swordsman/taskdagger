"""i-t3-plan: derive, check, ready and seams on real suites (taskdagger's own design/ and a broken sample)."""
import pytest

from taskdagger.fixtures import run_contract
from taskdagger.expand import load_expanded
from taskdagger.plan import critical_path, derive_plan
from taskdagger.plan_check import check_plan
from taskdagger.readiness import ready_tasks
from taskdagger.seams import suggest_chunks
from tests.adapters.readiness import make_state

def rows_by_label(rows):
    return {label: (ok, detail) for label, ok, detail in rows}


def test_contract_fixtures(fixture_rows):
    rows = rows_by_label(fixture_rows("i-t3-plan"))
    assert len(rows) == 3 and all(ok for ok, _ in rows.values()), rows


def test_c_fixtures_runner_agrees(monkeypatch, root):
    monkeypatch.chdir(root)
    m, _ = load_expanded("design")
    ok = {e.label: e.ok for e in run_contract(m, "i-t3-plan")}
    assert ok == {"own design plan is clean": True, "broken sample": True, "missing root": True}


@pytest.fixture(scope="module")
def design(request):
    root = request.config.rootpath
    m, _ = load_expanded(str(root / "design"))
    return m, derive_plan(m)


def test_design_derives_and_checks_clean(design):
    m, (p, diags) = design
    assert diags == [] and len(p.tiers) == 10 and p.deferred == ()
    assert [d for d in check_plan(m, p) if d.severity in ("error", "warning")] == []
    assert p.chunks["c-t5-docs-run"].verification_task == "v-t5-docs-run"


def test_design_critical_path_runs_tier_to_tier(design):
    _, (p, _) = design
    path, length = critical_path(p)
    assert path[0] == "k-skeleton" and path[-1] == "i-t5-surface" and length == len(path)


def test_design_all_frozen_releases_every_non_integration_task(design):
    _, (p, _) = design
    ready = ready_tasks(p, make_state(p, frozen=tuple(p.tasks)))
    # c-t5-surface's one direct member is m-contracts-to-source (dc-redo-r5); all frozen releases it too.
    want = sorted(i for i, t in p.tasks.items() if t.kind not in ("integration", "verification"))
    assert p.chunks["c-t5-surface"].members == ("m-contracts-to-source",) and sorted(ready) == want


def test_design_needs_no_rechunking(design):
    _, (p, _) = design
    assert suggest_chunks(p) == []
