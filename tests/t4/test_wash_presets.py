"""c-wash-presets: fixtures (both runners) plus prompt guard and preset behaviour."""
import pytest

import hy  # noqa: F401
from taskdagger import wash_presets as p
from taskdagger.wash_presets import v2_wash as v2
from taskdagger.fixtures import run_contract
from taskdagger.expand import load_expanded

CIDS = [("f-load-preset", 3), ("f-v2-stop", 4), ("f-v2-parse-items", 4), ("f-check-preset", 3)]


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


@pytest.mark.parametrize("text,hit", [("dont stop just keep going", False), ("run 3 passes", True),
                                      ("until the well runs dry", True), ("a closure threshold", True),
                                      ("list every item", False)])
def test_check_text(text, hit):
    assert bool(p.check_text(text)) is hit


def test_v2_prompt_is_the_shipped_view():
    pr = p.load_preset("v2-wash")
    with open(pr.prompt_path, encoding="utf-8") as f:
        assert f.read().startswith("calm down breathe explore the context window")


def test_none_preset_sends_nothing():
    called = []
    rec, closed = p.load_preset("none").run("REC", called.append, {})
    assert rec == "REC" and closed and not called


def test_nothing_run_is_not_closed():
    assert v2.v2_closed(()) is False


def test_numbered_reply_counts_as_items_in_one_generation():
    """The verbatim v2 prompt asks for numbered items; its one generation records them and closes."""
    from taskdagger import wash as w
    r = w.start("worker", "parse", "t", w.Slot("preset", "v2-wash", None, {}))
    r2, closed = v2.run(r, lambda prompt: ("1 first item\n2 second item\noh wait theres still more", 10))
    assert [i.text for i in r2.items] == ["first item", "second item"] and closed


def test_pass_prompt_is_the_prompt_as_written():
    from taskdagger import wash as w
    r = w.start("worker", "notes", "t", w.Slot("preset", "v2-wash", None, {}))
    assert v2.pass_prompt(r) == v2.read_prompt()
    for k in range(25):
        r = w.append_pass(r, [], False, 0)
    assert v2.pass_prompt(r) == v2.read_prompt()
