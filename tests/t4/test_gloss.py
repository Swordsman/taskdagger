"""c-gloss: fixtures (both runners) plus rendering and STE edge cases."""
import pytest
import hy  # noqa: F401

from taskdagger.fixtures import run_contract
from taskdagger.expand import load_expanded
from taskdagger.gloss import GlossError, check_table, render_gloss, ste_check
from taskdagger.reader import read_text
from taskdagger.vocab import load_vocab

CIDS = [("f-render-gloss", 6), ("f-check-table", 3), ("f-ste-check", 6)]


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


def g(text):
    return read_text(text)[0]


def test_every_qualifier_phrase():
    s = render_gloss(g("(checks a :for b :unless c :from d :to e :at f)"), "lint")
    assert s == "Lint checks a for b unless c holds from d to e at f."


def test_terms_apply_to_subject_and_object():
    s = render_gloss(g("(stores plan-db)"), "the-store", {"plan-db": "the plan database", "the-store": "a store"})
    assert s == "A store stores the plan database."


@pytest.mark.parametrize("text", ["sym", "(maps a :to)", "(maps a b)", "(maps a :to \"s\")", "(\"maps\" a)"])
def test_malformed_is_x003(text):
    with pytest.raises(GlossError) as e:
        render_gloss(g(text), "x")
    assert e.value.code == "GL003"


def test_extra_generator_flagged():
    from taskdagger.gloss import shipped_table
    t = shipped_table()
    t["frobs"] = lambda o: o
    assert [(d.code, d.subject) for d in check_table(load_vocab(), t)] == [("GL004", "frobs")]


def test_no_generator_emits_be():
    from taskdagger.gloss import shipped_table
    for verb, gen in shipped_table().items():
        words = gen("thing").split()
        assert not {"is", "are", "was", "were", "be", "been", "being"} & set(words), verb


def test_one_diag_per_rule_and_punctuation_stripped():
    d = ste_check(["Some things, etc., were broken (sadly)."])
    assert sorted(x.code for x in d) == ["GL011", "GL012"]


def test_meanings_single_meaning_is_fine():
    assert ste_check(["Store the chunk."], {"chunk": ["a", "a"]}) == []


def test_twenty_words_is_not_too_long():
    assert ste_check([" ".join("w" * 20)]) == []
