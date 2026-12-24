"""c-wash: fixtures (both runners) plus slot resolution, gates, append-only passes and the store."""
import dataclasses

import pytest

import hy  # noqa: F401
from taskdagger import wash as w
from taskdagger.fixtures import run_contract
from taskdagger.expand import load_expanded
from taskdagger.manifest import defaults

CIDS = [("f-resolve-slot", 5), ("f-wash-start", 4), ("f-wash-allowed", 5), ("f-run-pass", 5),
        ("f-save-record", 5), ("f-load-record", 2), ("f-worker-counts", 2)]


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


def manifest(slot):
    m = defaults()
    m["wash"]["slot"] = slot
    return m


@pytest.mark.parametrize("slot", [["program", "nocolon"], ["preset", "machine"], ["prompt", "../x.md"],
                                  ["program", "a:b", "stop", "c:d"], ["skill"], []])
def test_bad_slots_raise_y007(slot):
    with pytest.raises(w.WashError) as e:
        w.resolve_slot(manifest(slot))
    assert e.value.code == "Y007"


def test_prompt_slot_with_stop_and_options():
    m = manifest(["prompt", "tests/data/t4/wash/user-prompt.md", ":stop", "pkg.m:done"])
    m["wash"]["options"] = [":parse", "pkg.m:parse"]
    s = w.resolve_slot(m)
    assert (s.kind, s.target, s.stop, s.options) == ("prompt", "tests/data/t4/wash/user-prompt.md", "pkg.m:done", {"parse": "pkg.m:parse"})


def test_preset_none_disables_every_gate():
    m = manifest(["preset", "none"])
    assert not w.allowed("design", "phase-end", m, True)


def test_env_washer_and_bad_slot_type():
    s = w.resolve_slot()
    assert w.start("design", "x", "", s, env={"TASKDAGGER_WASH_ID": "e1"}).id == "e1-design-1"
    with pytest.raises(w.WashError) as e:
        w.start("design", "x", "", s, env={})
    assert e.value.code == "Y005"
    with pytest.raises(TypeError):
        w.start("design", "x", "w", "preset")


def stop_after_one(record):
    return len(record.passes) >= 1


def test_prompt_stop_entry_closes(monkeypatch, root):
    monkeypatch.chdir(root)
    import sys
    sys.modules[__name__].stop_after_one = stop_after_one
    s = w.Slot("prompt", "tests/data/t4/wash/user-prompt.md", f"{__name__}:stop_after_one", {})
    r = w.run_pass(w.start("design", "x", "w1", s), lambda p: ("A: one\nnoise", 7))
    assert r.closed and r.tokens == 7 and [(i.tag, i.text) for i in r.items] == [("A", "one")]


def test_none_slot_closes_without_calling(monkeypatch):
    r = w.start("design", "x", "w1", w.Slot("none", None, None, {}))
    called = []
    r2 = w.run_pass(r, called.append)
    assert r2.closed and not called and r2.passes == ()


def rewriting_program(record, call_model, options):
    return dataclasses.replace(record, items=()), False


def test_program_that_rewrites_history_is_refused(monkeypatch):
    import sys
    sys.modules[__name__].rewriting_program = rewriting_program
    r = w.append_pass(w.start("design", "x", "w1", w.Slot("program", f"{__name__}:rewriting_program", None, {})),
                      [("A", "kept")], False, 0)
    with pytest.raises(ValueError):
        w.run_pass(r, lambda p: "")


def test_v2_preset_is_one_generation_sent_verbatim(monkeypatch, root):
    monkeypatch.chdir(root)
    sent = []

    def model(p):
        sent.append(p)
        return "A: one\nB: two"

    r = w.run_pass(w.start("worker", "parser", "w1", w.resolve_slot()), model)
    assert r.closed and [p.new_items for p in r.passes] == [2]
    assert sent[0].startswith("calm down") and "Scope:" not in sent[0]
    with pytest.raises(w.WashError):
        w.run_pass(r, model)


def test_negative_tokens_refused():
    with pytest.raises(ValueError):
        w.append_pass(w.start("design", "x", "w1", w.resolve_slot()), [], False, -1)
