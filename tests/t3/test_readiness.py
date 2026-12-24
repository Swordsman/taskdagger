"""c-readiness: fixtures (both runners) plus mode and gate edge cases."""
import pytest

from taskdagger.fixtures import run_contract
from taskdagger.loader import load_suite, load_texts
from taskdagger.expand import load_expanded
from taskdagger.plan import derive_plan
from taskdagger.readiness import ReadinessError, ready_tasks
from tests.adapters.readiness import make_state

H = '(suite s :title "t" :version "1" :status draft) '


def test_contract_fixtures(fixture_rows):
    rows = fixture_rows("f-ready-tasks")
    assert len(rows) == 13 and all(ok for _, ok, _ in rows), rows


def test_c_fixtures_runner_agrees(monkeypatch, root):
    monkeypatch.chdir(root)
    m, _ = load_expanded("design")
    ev = run_contract(m, "f-ready-tasks")
    assert len(ev) == 13 and all(e.ok for e in ev), [(e.label, e.detail) for e in ev]


def basic(root):
    return derive_plan(load_suite(str(root / "tests/data/t3/plan-basic"))[0])[0]


def test_hybrid_same_chunk_sequential_other_chunk_parallel():
    m, _ = load_texts({"s.tdg": H + '(contract c-p :level project :maturity frozen :hierarchy (contains c-m1 c-m2) '
                       ':ordering (sequence c-m1 c-m2)) (contract c-m1 :level module :maturity frozen :hierarchy (contains f-a)) '
                       '(contract c-m2 :level module :maturity frozen :hierarchy (contains f-b f-c) :ordering (sequence f-b f-c)) '
                       + "".join(f'(contract {i} :level function :maturity frozen :task (task :kind build :test-path "t" '
                                 f':artifacts ("{i}"){r})) ' for i, r in [("f-a", ""), ("f-b", ""), ("f-c", " :readiness hybrid")])})
    p = derive_plan(m)[0]
    # f-c: f-a (other chunk) needs frozen, f-b (same chunk) needs completed
    assert ready_tasks(p, make_state(p, frozen=("f-a", "f-b"))) == ["f-a", "f-b"]
    assert ready_tasks(p, make_state(p, frozen=("f-a",), completed=("f-b",))) == ["f-a", "f-c"]
    assert ready_tasks(p, make_state(p, completed=("f-b",))) == ["f-a"]


def test_verified_chunk_satisfies_stub_gate(root):
    p = basic(root)
    s = make_state(p, frozen=("f-a", "f-b", "i-m1"), completed=("f-a", "f-b", "i-m1"),
                   chunks=(("c-m1", "verified"),), policy={"chunk-gate": "stub"})
    assert ready_tasks(p, s) == ["f-c"]


def test_broken_never_and_other_statuses_skipped(root):
    p = basic(root)
    s = make_state(p, policy={"mode": "spec-only"})
    s["contracts"]["i-m1"]["maturity"] = "broken"
    s["tasks"]["f-b"]["status"] = "in-progress"
    assert ready_tasks(p, s) == ["f-a"]


@pytest.mark.parametrize("policy", [{"readiness": "eager"}, {"mode": "loose"}])
def test_unknown_policy_values(root, policy):
    p = basic(root)
    with pytest.raises(ReadinessError) as e:
        ready_tasks(p, make_state(p, policy=policy))
    assert e.value.code == "P402"


def test_plan_type_checked():
    with pytest.raises(TypeError):
        ready_tasks("x", {})


def test_chunk_members_transitive(root):
    import hy  # noqa: F401
    from taskdagger.loader import load_suite
    from taskdagger.plan import derive_plan
    from taskdagger.readiness import chunk_members
    plan = derive_plan(load_suite(str(root / "tests/data/t3/plan-nested"))[0])[0]
    assert sorted(chunk_members(plan, "c-m1")) == ["f-a", "f-b"]
    assert chunk_members(plan, "nope") == []
