"""c-base: fixtures plus base-language behaviour beyond them."""
import pathlib

import pytest

import hy  # noqa: F401
from taskdagger.base import BaseError, Record, Verdict, base_env, eval_form, run_check
from taskdagger.loader import load_texts
from taskdagger.reader import read_text
from taskdagger.hyreader import read_hy_source


@pytest.mark.parametrize("cid,n", [("f-base-env", 2), ("f-eval-form", 5), ("f-run-check", 3)])
def test_contract_fixtures(fixture_rows, cid, n):
    rows = fixture_rows(cid)
    assert len(rows) == n and all(ok for _, ok, _ in rows), rows


def ev(text, env):
    return eval_form(read_hy_source(text)[0], env)


def fake(files=None, fail=False):
    def read_file(p):
        if fail:
            raise OSError("gone")
        return (files or {})[p]
    return {"read-file": read_file, "fetch": lambda u: "page text here",
            "match-quote": lambda t, q: ("ok", "found") if q in t else ("mismatch", "absent")}


def test_base_form_evaluates_to_its_record():
    r = ev('(why w1 :term t :text "x")', base_env())
    assert isinstance(r, Record) and r.head == "why" and [str(x) for x in r.node[:2]] == ["why", "w1"]


def test_claim_is_list_of_cite_verdicts():
    env = base_env(effects=fake({"a.md": "alpha"}))
    v = ev('(claim c1 :text "t" :cites ((cite :file "a.md" :quote "alp") (cite :url "http://x" :quote "nope")))', env)
    assert v == [Verdict("ok", "found"), Verdict("mismatch", "absent")]


def test_unreadable_source_is_unreachable():
    v = ev('(cite :file "a.md" :quote "q")', base_env(effects=fake(fail=True)))
    assert v.verdict == "unreachable"


def test_missing_fetch_is_x021():
    with pytest.raises(BaseError) as e:
        ev('(cite :url "http://x" :quote "q")', base_env(effects={"match-quote": lambda t, q: "ok"}))
    assert e.value.code == "X021" and e.value.subject == "fetch"


def test_macro_body_is_ordinary_hy_with_helpers():
    env = base_env()
    ev('(macro mk-why (i) :doc "Makes a why." (form-of "why" i (kw "term") (sym "t") (kw "text") "x"))', env)
    assert ev("(mk-why w7)", env).node[1] == "w7"
    ev('(macro twice-list (x) :doc "List." `[~x ~x])', env)
    assert ev("(twice-list 4)", env) == [4, 4]


def test_macro_table_in_base_env():
    env = base_env({"three": read_text('(macro three () :doc "3" 3)')[0]})
    assert "three" in env.names() and ev("(three)", env) == 3


def test_project_macro_defined_later_cannot_take_base_head():
    with pytest.raises(BaseError) as e:
        ev('(macro why () :doc "x" 1)', base_env())
    assert e.value.code == "X003"


def test_effects_are_names_and_unknown_effect_refused():
    env = base_env(effects={"clock": lambda: "2026-12-23T00:00:00Z"})
    assert "clock" in env.names() and "fetch" not in env.names()
    with pytest.raises(TypeError):
        base_env(effects={"shell": print})


def test_check_reads_model():
    model, _ = load_texts({"s.tdg": "(contract f-a :level function :maturity frozen) (contract f-b :level function :maturity frozen)"})
    r = run_check(read_hy_source('(check two :of f-a (= (len (. model index)) 2))')[0], model, base_env())
    assert r == {"name": "two", "of": "f-a", "held": True}


def test_no_import_above_t1():
    src = pathlib.Path(__file__).resolve().parents[2] / "src/taskdagger/base.hy"
    text = src.read_text()
    for mod in ("cite", "gloss", "cli", "views", "render", "lint", "freeze", "plan", "state"):
        assert f"taskdagger.{mod}" not in text


def test_form_of_keyword_arguments_become_fields():
    env = base_env()
    ev('(macro mk (i) :doc "d" (form-of "why" i :term (sym "t") :expected-output "x"))', env)
    assert [str(x) for x in ev("(mk w1)", env).node] == ["why", "w1", "term", "t", "expected-output", "x"]
