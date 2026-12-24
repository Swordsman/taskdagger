"""i-t3-exec: integration fixtures (both runners) plus store races and replay on real files."""

import pytest

from taskdagger.fixtures import run_contract
from taskdagger.expand import load_expanded
from taskdagger.state import replay_events, verify_state
from taskdagger.store import StaleStateError, append_checkpoint, load_state, save_state
from tests.adapters.t3_exec import Session, verify


def test_contract_fixtures(fixture_rows):
    rows = fixture_rows("i-t3-exec")
    assert len(rows) == 5 and all(ok for _, ok, _ in rows), rows


def test_c_fixtures_runner_agrees(monkeypatch, root):
    monkeypatch.chdir(root)
    m, _ = load_expanded("design")
    ev = run_contract(m, "i-t3-exec")
    assert len(ev) == 5 and all(e.ok for e in ev), [(e.label, e.detail) for e in ev]


@pytest.fixture
def session(monkeypatch, root, tmp_path):
    monkeypatch.chdir(root)
    return Session(str(tmp_path))


def test_lost_race_writes_nothing(session):
    a, b = load_state(session.root), load_state(session.root)
    save_state(session.root, dict(a, halted=True), a["revision"])
    with pytest.raises(StaleStateError):
        save_state(session.root, b, b["revision"])
    assert load_state(session.root)["halted"] is True and load_state(session.root)["revision"] == 2


def test_verified_state_is_consistent_and_replays(session):
    verify(session)
    s = load_state(session.root)
    assert verify_state(s, session.plan) == [] and s["revision"] == 1 + len(s["events"])
    again, d = replay_events(session.plan, session.model, s["events"], session.manifest, s["created-at"])
    assert d == [] and all(again[k] == s[k] for k in ("tasks", "chunks", "contracts", "evidence"))


def test_checkpoints_follow_revisions(session, tmp_path):
    for e in [{"kind": "start", "task": "a"}, {"kind": "report-done", "task": "a"}]:
        session.step(e)
        append_checkpoint(session.root, session.revision, e, "2026-01-01T00:00:00Z")
    from taskdagger.store import load_checkpoints
    assert (tmp_path / ".taskdagger" / "checkpoints.tdg").read_text().count("(checkpoint ") == 2
    assert [x["revision"] for x in load_checkpoints(session.root)] == [2, 3]
