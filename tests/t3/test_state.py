"""c-state: fixtures (both runners) plus cascade, roll-up and consistency edge cases."""
import copy

import pytest

from taskdagger.fixtures import run_contract
from taskdagger.loader import load_suite, load_texts
from taskdagger.expand import load_expanded
from taskdagger.manifest import defaults
from taskdagger.plan import derive_plan
from taskdagger.state import (apply_event, new_state, preflight, reconcile, replay_events, resume,
                              verify_state, visible_outputs)

CIDS = [("f-new-state", 2), ("f-apply-event", 20), ("f-chunk-events", 11), ("f-newly-ready", 2),
        ("f-visible-outputs", 2), ("f-verify-state", 7), ("f-resume", 2), ("f-reconcile", 4),
        ("f-preflight", 4), ("f-replay-events", 2)]
T = "2026-01-01T00:00:%02dZ"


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


@pytest.fixture
def abc(root):
    m, _ = load_expanded(str(root / "tests/data/t3/exec/abc"))
    return derive_plan(m)[0], m


def run(plan, model, events, manifest=None):
    s = new_state(plan, model, manifest, T % 0)
    codes = []
    for i, e in enumerate(events, 1):
        s, d = apply_event(s, e, plan, model, T % i)
        codes += [x.code for x in d]
    return s, codes


def done(t):
    return [{"kind": "start", "task": t}, {"kind": "report-done", "task": t}, {"kind": "complete", "task": t}]


def status(s, t):
    return s["tasks"][t]["status"]


def test_input_state_never_mutated(abc):
    plan, m = abc
    s0 = new_state(plan, m, None, T % 0)
    snap = copy.deepcopy(s0)
    s1, _ = apply_event(s0, {"kind": "start", "task": "a"}, plan, m, T % 1)
    assert s0 == snap and status(s1, "a") == "in_progress" and s1["events"][0]["seq"] == 1


def test_fail_backoff_and_retry_releases_dependents(abc):
    plan, m = abc
    man = defaults()
    man["retry"]["max"] = 1
    s, codes = run(plan, m, [{"kind": "start", "task": "a"}, {"kind": "fail", "task": "a", "error": "x"}], man)
    assert s["tasks"]["a"]["eligible-at"] == "2026-01-01T00:00:32Z"
    assert s["tasks"]["c"]["blocked-by"] == ["a"] and s["chunks"]["ch1"]["status"] == "failed"
    s, _ = apply_event(s, {"kind": "retry", "task": "a"}, plan, m, T % 3)
    assert [status(s, t) for t in "abc"] == ["ready", "pending", "pending"]
    assert verify_state(s, plan) == []


def test_dispatch_cleared_on_complete_and_visible_after_verify(abc):
    plan, m = abc
    ev = [{"kind": "dispatch", "task": "a", "worker": "w", "window-seconds": 5}] + done("a") + done("b")
    ev += [{"kind": "freeze-contract", "contract": "b", "hash": "h"}]
    ev += [{"kind": "record-evidence", "chunk": "ch1", "check": n, "ok": True} for n in range(1, 8)]
    s, codes = run(plan, m, ev)
    assert s["tasks"]["a"]["dispatch"] is None and visible_outputs(s) == []
    s, d = apply_event(s, {"kind": "verify-chunk", "chunk": "ch1"}, plan, m, T % 30)
    assert d == [] and visible_outputs(s) == ["a", "b"] and status(s, "c") == "ready"
    assert len(s["chunks"]["ch1"]["evidence"]) == 7 and verify_state(s, plan) == []


def test_restart_hold_released_by_evidence(abc):
    plan, m = abc
    ev = done("a") + done("b") + [{"kind": "fail-chunk", "chunk": "ch1"}, {"kind": "restart-chunk", "chunk": "ch1"},
                                  {"kind": "note", "text": "hi"}]
    s, codes = run(plan, m, ev)
    assert s["chunks"]["ch1"]["status"] == "building" and codes == []
    s, _ = apply_event(s, {"kind": "record-evidence", "chunk": "ch1", "check": 1, "ok": True}, plan, m, T % 20)
    assert s["chunks"]["ch1"]["status"] == "verifying"


def test_drift_halt_and_skip_releases(abc):
    plan, m = abc
    man = defaults()
    man["enforcement"]["drift-policy"] = "halt"
    s, codes = run(plan, m, done("a") + [{"kind": "break-contract", "contract": "a", "reason": "r"},
                                          {"kind": "skip", "task": "b"}], man)
    assert s["halted"] and status(s, "b") == "skipped" and status(s, "c") == "pending"


def test_ui_pool_needs_screenshot():
    text = ('(suite s :title "t" :version "1" :status draft) '
            '(contract p :level project :maturity frozen :hierarchy (contains m1) :ordering (sequence m1)) '
            '(contract m1 :level module :maturity frozen :hierarchy (contains f) :ordering (sequence f)) '
            '(contract f :level function :maturity frozen '
            ':task (task :kind build :test-path "t.py" :artifacts ("f.hy") :pool ui))')
    m, _ = load_texts({"s.tdg": text})
    plan = derive_plan(m)[0]
    ev = done("f") + [{"kind": "record-evidence", "chunk": "m1", "check": n, "ok": True} for n in range(1, 8)]
    s, _ = run(plan, m, ev + [{"kind": "verify-chunk", "chunk": "m1"}])
    assert s["chunks"]["m1"]["status"] == "verifying"
    s, codes = run(plan, m, ev + [{"kind": "record-evidence", "chunk": "m1", "ok": True, "evidence-kind": "screenshot"},
                                  {"kind": "verify-chunk", "chunk": "m1"}])
    assert codes == [] and s["chunks"]["m1"]["status"] == "verified" and s["metrics"]["verified-pools"] == ["ui"]


def test_verify_state_schema_missing_task_and_provenance(abc):
    plan, m = abc
    s, _ = run(plan, m, done("a"))
    assert [d.code for d in verify_state(dict(s, schema=2), plan)] == ["S025"]
    t = copy.deepcopy(s)
    del t["tasks"]["c"]
    t["chunks"]["ch2"]["members"] = []
    t["tasks"]["a"]["provenance"] = None
    assert sorted(d.code for d in verify_state(t, plan)) == ["S024", "S026"]


def test_preflight_stubs_and_evidence(abc):
    plan, m = abc
    man = defaults()
    man["stubs"]["enabled"] = True
    s, _ = run(plan, m, [{"kind": "record-evidence", "contract": "a", "ok": True}])
    got = [(d.code, d.subject, d.severity) for d in preflight(plan, s, man, ".")]
    assert got == [("S042", "ch1 b", "warning"), ("S044", "b", "warning")]


def test_replay_with_resume_and_reconcile_live(abc):
    plan, m = abc
    s, _ = run(plan, m, [{"kind": "dispatch", "task": "a", "worker": "w", "window-seconds": 1},
                         {"kind": "start", "task": "a"}])
    assert reconcile(s, ["w"], T % 50) == []
    r = resume(s, T % 9)
    again, d = replay_events(plan, m, r["events"], None, r["created-at"])
    assert d == [] and again["tasks"] == r["tasks"] and status(r, "a") == "ready"


# ---- dc-reneg-review: manual block, S017, S014 types, report-done evidence, sync, S028

def test_block_needs_reason_and_unblock_clears_marker(abc):
    plan, m = abc
    _, codes = run(plan, m, [{"kind": "block", "task": "b"}])
    assert codes == ["S014"]
    s, codes = run(plan, m, [{"kind": "block", "task": "b", "reason": "r"}])
    assert codes == [] and s["tasks"]["b"]["blocked-by"] == ["manual"] and s["tasks"]["b"]["error"] == "r"
    assert verify_state(s, plan) == []
    s, codes = run(plan, m, [{"kind": "block", "task": "b", "reason": "r"}, {"kind": "unblock", "task": "b"}])
    assert codes == [] and status(s, "b") == "pending" and s["tasks"]["b"]["blocked-by"] == []


def test_cascade_skips_active_task_with_s017(abc):
    plan, m = abc
    s, codes = run(plan, m, done("a") + [{"kind": "start", "task": "b"},
                                         {"kind": "break-contract", "contract": "a", "reason": "x"}])
    assert codes == ["S017"] and status(s, "b") == "in_progress" and s["tasks"]["b"]["blocked-by"] == []


@pytest.mark.parametrize("event", [
    {"kind": "dispatch", "task": "a", "worker": "w", "window-seconds": "60"},
    {"kind": "dispatch", "task": "a", "worker": "w", "window-seconds": True},
    {"kind": "record-evidence", "task": "a", "ok": True, "check": 8},
    {"kind": "record-evidence", "task": "a", "ok": True, "check": "1"},
    {"kind": "record-evidence", "task": "a", "ok": True, "evidence-kind": 3},
    {"kind": "start", "task": 7},
    {"kind": "sync", "contracts": ["a"]},
])
def test_event_field_types_are_s014(abc, event):
    plan, m = abc
    s0 = new_state(plan, m, None, T % 0)
    s1, d = apply_event(s0, event, plan, m, T % 1)
    assert [x.code for x in d] == ["S014"] and s1 is s0


def test_unhashable_kind_is_s010(abc):
    plan, m = abc
    s0 = new_state(plan, m, None, T % 0)
    assert [x.code for x in apply_event(s0, {"kind": ["start"]}, plan, m, T % 1)[1]] == ["S010"]


def test_report_done_stores_evidence_and_refuses_failure(abc):
    plan, m = abc
    ok = {"ok": True, "detail": "3/3 passed", "kind": "fixture"}
    s, codes = run(plan, m, [{"kind": "start", "task": "a"}, {"kind": "report-done", "task": "a", "evidence": ok}])
    assert codes == [] and s["tasks"]["a"]["reported"]
    assert [(e["task"], e["ok"], e["detail"], e["kind"]) for e in s["evidence"]] == [("a", True, "3/3 passed", "fixture")]
    s, codes = run(plan, m, [{"kind": "start", "task": "a"},
                             {"kind": "report-done", "task": "a", "evidence": {"ok": False, "detail": "FAILED"}}])
    assert codes == ["S018"] and not s["tasks"]["a"]["reported"] and s["evidence"] == []
    _, codes = run(plan, m, [{"kind": "start", "task": "a"}, {"kind": "report-done", "task": "a", "evidence": "x"}])
    assert codes == ["S014"]


def test_sync_drops_idle_and_releases_and_refreezes(root, abc):
    plan, m = abc
    ab, _ = load_suite(str(root / "tests/data/t3/exec/ab"))
    plan_ab = derive_plan(ab)[0]
    s, _ = run(plan, m, [])
    s2, d = apply_event(s, {"kind": "sync", "contracts": {}}, plan_ab, ab, T % 1)
    assert d == [] and sorted(s2["tasks"]) == ["a", "b"] and sorted(s2["chunks"]) == ["ch1"]
    assert s2["events"][-1]["kind"] == "sync" and verify_state(s2, plan_ab) == []
    edited = {"a": {"maturity": "frozen", "hash": "h", "current": "h2"}}
    s3, _ = apply_event(s, {"kind": "sync", "contracts": edited}, plan, m, T % 2)
    assert s3["contracts"]["a"]["maturity"] == "broken" and s3["contracts"]["a"]["broken-reason"] == "edited after freeze"
    s4, d = apply_event(s3, {"kind": "sync", "contracts": edited}, plan, m, T % 3)
    assert d == [] and status(s4, "a") == "blocked"
    s5, _ = apply_event(s4, {"kind": "sync", "contracts": {"a": {"maturity": "frozen", "hash": "h2"}}}, plan, m, T % 4)
    assert s5["contracts"]["a"]["maturity"] == "frozen" and status(s5, "a") == "ready"


def test_sync_edit_after_completion_blocks_requirers(abc):
    plan, m = abc
    s, _ = run(plan, m, done("a"))
    s2, d = apply_event(s, {"kind": "sync", "contracts": {"a": {"maturity": "frozen", "hash": "h", "current": "x"}}},
                        plan, m, T % 9)
    assert d == [] and status(s2, "a") == "completed" and status(s2, "b") == "blocked"


def test_verify_state_s028_against_view(abc):
    plan, m = abc
    s, _ = run(plan, m, [])
    assert [d.code for d in verify_state(s, plan, {"b": {"maturity": "frozen", "hash": "h"}})] == ["S028"]
    assert verify_state(s, plan, {"a": {"maturity": "frozen", "hash": None}}) == []
