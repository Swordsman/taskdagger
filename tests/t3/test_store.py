"""c-store: fixtures (both runners) plus layout, persistence and checkpoint edge cases."""

import pytest

from taskdagger.fixtures import run_contract
from taskdagger.loader import load_suite
from taskdagger.expand import load_expanded
from taskdagger.plan import derive_plan
from taskdagger.state import apply_event, new_state, replay_events
from taskdagger.store import (StaleStateError, StateError, append_checkpoint, init_layout, load_state,
                              save_state)

CIDS = [("f-init-layout", 2), ("f-save-state", 3), ("f-load-state", 4), ("f-append-checkpoint", 2)]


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
    m, _ = load_suite(str(root / "tests/data/t3/exec/abc"))
    return derive_plan(m)[0], m



def test_init_layout_paths(tmp_path):
    lay = init_layout(str(tmp_path))
    assert lay["state"] == ".taskdagger/state.tdg" and (tmp_path / lay["stubs"]).is_dir()
    assert all(not v.startswith("/") for v in lay.values())


def test_save_does_not_mutate_and_stale_writes_nothing(tmp_path, abc):
    plan, m = abc
    s = new_state(plan, m, None, "2026-01-01T00:00:00Z")
    assert save_state(str(tmp_path), s, None) == 1 and s["revision"] == 0
    before = (tmp_path / ".taskdagger/state.tdg").read_text()
    with pytest.raises(StaleStateError) as e:
        save_state(str(tmp_path), dict(s, halted=True), 0)
    assert e.value.code == "T001" and (tmp_path / ".taskdagger/state.tdg").read_text() == before


def test_load_non_object_is_t003(tmp_path):
    (tmp_path / ".taskdagger").mkdir()
    (tmp_path / ".taskdagger/state.tdg").write_text("(1 2)")
    with pytest.raises(StateError) as e:
        load_state(str(tmp_path))
    assert e.value.code == "T003"


def test_checkpoints_rebuild_state(tmp_path, abc):
    plan, m = abc
    r = str(tmp_path)
    s = new_state(plan, m, None, "2026-01-01T00:00:00Z")
    rev = save_state(r, s, None)
    for i, e in enumerate([{"kind": "start", "task": "a"}, {"kind": "report-done", "task": "a"}], 1):
        at = f"2026-01-01T00:00:0{i}Z"
        s, _ = apply_event(s, e, plan, m, at)
        rev = save_state(r, s, rev)
        append_checkpoint(r, rev, e, at)
    from taskdagger.store import load_checkpoints
    text = (tmp_path / ".taskdagger/checkpoints.tdg").read_text()
    assert text.startswith("(checkpoint :at ") and "{" not in text
    lines = load_checkpoints(r)
    events = [dict(x["event"], at=x["at"]) for x in lines]
    again, _ = replay_events(plan, m, events, None, "2026-01-01T00:00:00Z")
    assert [x["revision"] for x in lines] == [2, 3] and again["tasks"] == load_state(r)["tasks"]


# ---- dc-reneg-review: freeze ledger

def test_ledger_absent_save_load_and_untouched_by_state(tmp_path):
    from taskdagger.store import load_ledger, save_ledger, record_freeze, save_state, StateError
    root = str(tmp_path)
    assert load_ledger(root) == {}
    led = record_freeze(root, "c-x", "a" * 64, "type 1", "2026-01-01T00:00:00Z")
    assert led == {"c-x": {"recipe": 2, "hash": "a" * 64, "at": "2026-01-01T00:00:00Z", "by": "type 1"}}
    assert (tmp_path / ".taskdagger" / "freezes.tdg").read_text().startswith("(freeze c-x :at ")
    save_state(root, {"schema": 3, "tasks": {}}, None)
    assert load_ledger(root) == led
    record_freeze(root, "c-y", "b" * 64, now="2026-01-01T00:00:01Z")
    assert sorted(load_ledger(root)) == ["c-x", "c-y"]
    with pytest.raises(TypeError):
        save_ledger(root, {"c-z": {"at": "t"}})
    (tmp_path / ".taskdagger" / "freezes.tdg").write_text('(freeze c :at "1")')
    with pytest.raises(StateError):
        load_ledger(root)


def test_state_round_trips_empty_dicts_and_records_dir(tmp_path):
    from taskdagger.store import save_state, load_state, init_layout
    (tmp_path / "suite.tdg").write_text('(suite s :title "t" :version "1" :status draft :records (records :dir "rec"))')
    s = {"schema": 3, "tasks": {}, "chunks": {}, "metrics": {"by-status": {}}, "events": [], "halted": False,
         "x": None, "name": "true"}
    save_state(str(tmp_path), s, None)
    assert init_layout(str(tmp_path))["state"] == "rec/state.tdg"
    got = load_state(str(tmp_path))
    assert got == dict(s, revision=1) and type(got["name"]) is str


def test_ids_a_keyword_cannot_hold_round_trip(tmp_path):
    # dc-fix6-D, r6d-3: the bridge's project:NAME and edge:a:b ids are state keys and freeze ids
    from taskdagger.store import encode_key, decode_key, record_freeze, load_ledger
    for k in ("project:legacy-p", "edge:a:b", "a%b", "plain-id", "x y"):
        assert decode_key(encode_key(k)) == k
    assert encode_key("plain-id") == "plain-id"
    st = new_state_like = {"schema": 3, "tasks": {"project:p": {"status": "pending"}}, "chunks": {}, "contracts": {}}
    save_state(str(tmp_path), st, None)
    assert load_state(str(tmp_path))["tasks"] == {"project:p": {"status": "pending"}}
    record_freeze(str(tmp_path), "edge:a:b", "ab", now="2026-12-24T00:00:00Z")
    assert list(load_ledger(str(tmp_path))) == ["edge:a:b"]


def test_program_log_sink_gets_event_form(tmp_path, monkeypatch):
    import sys, types
    seen = []
    mod = types.ModuleType("td_sink_probe")
    mod.sink = seen.append
    monkeypatch.setitem(sys.modules, "td_sink_probe", mod)
    from taskdagger.store import append_checkpoint
    from taskdagger.manifest import defaults
    man = defaults()
    man["log"]["sink"] = ["program", "td_sink_probe:sink"]
    assert append_checkpoint(str(tmp_path), 1, {"kind": "note"}, "2026-01-01T00:00:00Z", man) == 1
    assert len(seen) == 1 and str(seen[0][1]) == "note"
