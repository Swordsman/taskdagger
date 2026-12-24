"""c-hyreader: fixtures plus conversion, refusal and disagreement reporting."""
import pytest

from taskdagger.hyreader import dual_check, first_difference, read_hy, read_hy_source
from taskdagger.nodes import Code, Int, Kw, Pos, SList, Str, Sym
from taskdagger.reader import ReadError, read_text

CONTRACTS = ["f-read-hy", "f-read-hy-source", "f-dual-check"]


@pytest.mark.parametrize("cid", CONTRACTS)
def test_contract_fixtures(fixture_rows, cid):
    rows = fixture_rows(cid)
    assert rows and all(ok for _, ok, _ in rows), rows


def test_types_and_positions():
    [n] = read_hy('(a\n :k "s" 3)', "o.tdg")
    assert type(n) is SList and n.pos == Pos("o.tdg", 1, 1)
    assert [type(x) for x in n] == [Sym, Kw, Str, Int]
    assert n[1].pos == Pos("o.tdg", 2, 2)


@pytest.mark.parametrize("text", ["1.5", "{1 2}", "b\"x\"", "f\"x{1}\"", "1j", "(a [b])"])
def test_other_models_refused(text):
    with pytest.raises(ReadError) as e:
        read_hy(text)
    assert e.value.code == "R100"


def test_does_not_evaluate():
    # a form that would have side effects if evaluated is only read
    assert read_hy('(setv x (print "boom"))') == read_text('(setv x (print "boom"))')


def test_agree_on_design_like_text():
    text = '; comment\n(contract c-x :level module :for (a b) :fixtures ((fixture "f" :input (:n -3))))'
    assert dual_check(text, "c.tdg") == []


@pytest.mark.parametrize("text", ["007", "1_000", "caf\u00e9", "a.b"])
def test_only_in_house_refuses(text):
    [d] = dual_check(text, "o.tdg")
    assert d.code == "R201" and d.subject == "o.tdg" and "in-house" in d.message


def test_both_refuse_is_silent():
    assert dual_check("(a") == []


def test_first_difference_paths():
    a = read_text("(a (b c)) (d)")
    assert first_difference(a, read_text("(a (b c)) (d)")) is None
    assert first_difference(a, read_text("(a (b x)) (d)")) == (0, 1, 1)
    assert first_difference(a, read_text("(a (b c))")) == (1,)
    assert first_difference(read_text('(a)'), read_text('("a")')) == (0, 0)


def test_r200_when_readers_disagree(monkeypatch):
    import taskdagger.hyreader as h
    monkeypatch.setattr(h, "read_hy", lambda text, origin: read_text("(a (b x))", origin))
    [d] = h.dual_check("(a (b c))")
    assert (d.code, d.severity, d.subject) == ("R200", "error", "0/1/1")


def test_source_code_text_and_pos():
    [f] = read_hy_source('(m\n  {:a 1.5}\n  [x\n   y])', "s.hy")
    assert f[1] == Code(None, "{:a 1.5}") and f[1].pos == Pos("s.hy", 2, 3)
    assert f[2].text == "[x\n   y]"


def test_source_quasiquote_shapes():
    [f] = read_hy_source("`(a ~b ~@c)")
    assert f == [Sym("quasiquote"), [Sym("a"), [Sym("unquote"), Sym("b")], [Sym("unquote-splice"), Sym("c")]]]


def test_source_never_r100():
    for t in ["1.5", "{1 2}", "f\"x{1}\"", "1j", "b\"x\""]:
        assert type(read_hy_source(t)[0]) is Code


def test_source_equals_read_hy_on_canonical():
    t = '(suite s :title "t" (a -3))'
    assert read_hy_source(t) == read_hy(t) == read_text(t)
