"""c-plan: fixtures (both runners) plus derivation edge cases."""
import pytest

from taskdagger.fixtures import run_contract
from taskdagger.loader import load_texts
from taskdagger.expand import load_expanded
from taskdagger.plan import Plan, critical_path, derive_plan, plan_to_data

CIDS = [("f-derive-plan", 7), ("f-plan-critical-path", 2), ("f-plan-to-data", 2)]
H = '(suite s :title "t" :version "1" :status draft) '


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


def task(cid, extra="", t="", kind="build", mat="frozen", level="function"):
    return (f'(contract {cid} :level {level} :maturity {mat}{extra} '
            f':task (task :kind {kind} :test-path "t_{cid}.py" :artifacts ("src/{cid}.hy"){t})) ')


def derive(text, **kw):
    m, _ = load_texts({"s.tdg": H + text})
    return derive_plan(m, **kw)


PROJ = '(contract c-p :level project :maturity frozen :hierarchy (contains c-m1) :ordering (sequence c-m1)) '


def test_gate_true_orders_body_and_records_gate():
    p, d = derive(PROJ + '(contract c-m1 :level module :maturity frozen :hierarchy (contains f-a f-b) '
                  ':ordering (sequence f-a (gate (maturity f-a frozen) f-b))) ' + task("f-a") + task("f-b"))
    assert [(e.src, e.dst, e.kind) for e in p.edges] == [("f-a", "f-b", "order")]
    assert p.gates[0].at == "c-m1" and p.gates[0].branch and "maturity f-a frozen" in p.gates[0].condition
    assert d == [] and p.deferred == ()


def test_manifest_gate_and_malformed_gate():
    body = (PROJ + '(contract c-m1 :level module :maturity frozen :hierarchy (contains f-a f-b) '
            ':ordering (sequence f-a (gate (manifest stubs enabled) f-b))) ' + task("f-a") + task("f-b"))
    p, _ = derive(body, manifest={"stubs": {"enabled": True}})
    assert "f-b" in p.tasks and p.deferred == ()
    p, d = derive(body)
    assert p.deferred == ("f-b",) and [x.code for x in d] == ["P107"]
    p, d = derive(body.replace("(manifest stubs enabled)", "(bogus 1)"))
    assert p.deferred == ("f-b",) and sorted(x.code for x in d) == ["P105", "P107"]


def test_task_fields_copied_and_chunk_pool():
    p, _ = derive(PROJ + '(phase p1 :order 1 :text "x") '
                  '(contract c-m1 :level module :maturity frozen :hierarchy (contains f-a f-b)) '
                  + task("f-a", extra=" :phase p1", t=' :effort 3 :readiness hybrid :pool ui :shared-resources ("db") :human-gate true :drone true')
                  + task("f-b", t=" :pool ui"))
    a = p.tasks["f-a"]
    assert (a.effort, a.readiness, a.pool, a.phase, a.shared_resources, a.human_gate, a.drone, a.wash) == \
        (3, "hybrid", "ui", "p1", ("db",), True, True, False)
    assert a.chunk == "c-m1" and a.tier == "c-m1" and p.chunks["c-m1"].pool == "ui"


def test_binds_observed_unknown_and_quality():
    p, d = derive(PROJ + '(contract c-m1 :level module :maturity frozen :hierarchy (contains f-a f-b)) '
                  '(contract x-ext :level module :maturity observed) '
                  + task("f-a") + task("f-b", extra=' :references (refs (bind (from f-a :port o) (to f-b :port i)) '
                                     '(bind (from x-ext :port o) (to f-b :port i)) (bind (from f-q :port o) (to f-b :port i)))'))
    b = p.tasks["f-b"]
    assert b.deps == ("f-a", "f-q") and b.requires == ("f-a", "x-ext")
    assert [x.code for x in d] == ["P103"]
    c = p.chunks["c-m1"]
    assert c.quality_metric == 100 and c.internal_contracts == ("f-a",) and c.boundary_contracts == ()


def test_several_projects_and_project_id():
    two = PROJ + PROJ.replace("c-p ", "c-q ") + '(contract c-m1 :level module :maturity frozen :hierarchy (contains f-a)) ' + task("f-a")
    p, d = derive(two)
    assert p == Plan(None, {}, (), {}, (), (), ()) and [x.code for x in d] == ["P102"]
    p, d = derive(two, project_id="c-q")
    assert p.project == "c-q" and list(p.tasks) == ["f-a"] and d == []


def test_legacy_empty_test_path_and_effort_weights():
    p, _ = derive(PROJ + '(contract c-m1 :level module :maturity frozen :hierarchy (contains f-a f-b) :ordering (sequence f-a f-b)) '
                  + task("f-a", t=" :effort 4").replace('"t_f-a.py"', '""') + task("f-b"))
    assert p.tasks["f-a"].test_path is None
    assert critical_path(p) == (["f-a", "f-b"], 5)
    assert plan_to_data(p)[0] == "Plan"


def test_build_module_is_a_task_not_an_empty_chunk(monkeypatch, root):
    """dc-fix6-b: a module contract with its own :task is a member task of its chunk, never an empty sub-chunk."""
    monkeypatch.chdir(root)
    m, _ = load_expanded("tests/data/t3/plan-build-module")
    p, _ = derive_plan(m)
    assert sorted(p.chunks) == ["c-m1"]
    assert p.chunks["c-m1"].members == ("c-b",) and p.tasks["c-b"].chunk == "c-m1"
    m2, _ = load_expanded("design")
    p2, _ = derive_plan(m2)
    assert all(c.members or c.children for c in p2.chunks.values())
