"""c-plan-check: fixtures (both runners) plus rule edge cases."""
import pytest

from taskdagger.fixtures import run_contract
from taskdagger.loader import load_texts
from taskdagger.expand import load_expanded
from taskdagger.plan import derive_plan
from taskdagger.plan_check import check_plan

H = '(suite s :title "t" :version "1" :status draft) '
PROJ = ('(contract c-p :level project :maturity frozen :hierarchy (contains c-m1) :ordering (sequence c-m1)) '
        '(contract c-m1 :level module :maturity frozen :hierarchy (contains {members} i-m1) :ordering {ordering}) ')


def test_contract_fixtures(fixture_rows):
    rows = fixture_rows("f-check-plan")
    assert len(rows) == 8 and all(ok for _, ok, _ in rows), rows


def test_c_fixtures_runner_agrees(monkeypatch, root):
    monkeypatch.chdir(root)
    m, _ = load_expanded("design")
    ev = run_contract(m, "f-check-plan")
    assert len(ev) == 8 and all(e.ok for e in ev), [(e.label, e.detail) for e in ev]


def task(cid, t=' :effort 2', kind="build", tp='"t.py"', mat="frozen"):
    return (f'(contract {cid} :level function :maturity {mat} '
            f':task (task :kind {kind} :test-path {tp} :artifacts ("src/{cid}.hy"){t})) ')


def check(members, ordering, tasks, manifest=None):
    m, _ = load_texts({"s.tdg": H + PROJ.format(members=members, ordering=ordering) + tasks
                       + task("i-m1", kind="integration")})
    p, _ = derive_plan(m)
    return [(d.code, d.severity, d.subject) for d in check_plan(m, p, manifest)]


def test_effort_band_and_test_path():
    got = check("f-a f-b f-c", "(sequence f-a f-b f-c)",
                task("f-a", t="", tp='""') + task("f-b", t=" :effort 5") + task("f-c", t=" :effort 0"))
    assert sorted(got) == [("P204", "error", "f-a"), ("P211", "info", "f-a"),
                           ("P217", "warning", "f-b"), ("P218", "error", "f-c")]


def test_threshold_from_manifest_and_ordered_shared_pair_is_fine():
    tasks = (task("f-a", t=' :effort 2 :shared-resources ("db")') + task("f-b", t=' :effort 2 :shared-resources ("db")')
             + '(contract k-s :level function :maturity frozen :task (task :kind scaffold :test-path "t.py" :artifacts ("pyproject.toml") :effort 1)) ')
    assert check("k-s f-a f-b", "(sequence k-s f-a f-b)", tasks) == []
    assert check("k-s f-a f-b", "(sequence k-s f-a f-b)", tasks, {"quality": {"threshold": 101}}) == \
        [("P210", "warning", "c-m1")]


@pytest.mark.parametrize("ordering,code", [("(sequence c-m1)", ("P208", "c-g")), ("(sequence c-m1 c-m1)", ("P203", "c-m1"))])
def test_disconnected_chunk_and_placed_twice(ordering, code):
    m, _ = load_texts({"s.tdg": H + '(contract c-p :level project :maturity frozen :hierarchy (contains c-m1) '
                       ':ordering ' + ordering + ') (contract c-m1 :level module :maturity frozen '
                       ':hierarchy (contains c-g i-m1)) (contract c-g :level module :maturity frozen :hierarchy (contains f-a f-b)) '
                       + task("f-a") + task("f-b") + task("i-m1", kind="integration")})
    p, _ = derive_plan(m)
    got = [(d.code, d.subject) for d in check_plan(m, p)]
    assert code in got


def test_boundary_contract_not_frozen_warns():
    m, _ = load_texts({"s.tdg": H + '(contract c-p :level project :maturity frozen :hierarchy (contains c-m1 c-m2) '
                       ':ordering (sequence c-m1 c-m2)) (contract c-m1 :level module :maturity frozen :hierarchy (contains f-a i-m1)) '
                       '(contract c-m2 :level module :maturity frozen :hierarchy (contains f-c i-m2)) '
                       + task("f-a", mat="provisional") + task("i-m1", kind="integration") + task("i-m2", kind="integration")
                       + '(contract f-c :level function :maturity frozen :references (refs (bind (from f-a :port o) (to f-c :port i))) '
                       ':task (task :kind build :test-path "t.py" :artifacts ("src/f-c.hy") :effort 2))'})
    p, _ = derive_plan(m)
    assert [(d.code, d.subject) for d in check_plan(m, p)] == [("P210", "c-m1"), ("P216", "f-a f-c")]
    assert [d.code for d in check_plan(m, p, {"readiness": "sequential"})] == ["P210"]


def test_model_type_checked():
    m, _ = load_texts({"s.tdg": H})
    with pytest.raises(TypeError):
        check_plan("x", derive_plan(m)[0])
