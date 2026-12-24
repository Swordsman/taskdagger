"""c-vocab: fixtures plus vocabulary loading and checking edge cases."""
import pytest

from taskdagger.reader import read_text
from taskdagger.vocab import VocabError, check_form, check_value, load_vocab, parse_type


@pytest.fixture(scope="module")
def voc():
    return load_vocab()


def codes(diags):
    return sorted((d.code, d.subject) for d in diags)


def form(text):
    return read_text(text)[0]


@pytest.mark.parametrize("cid,n", [("f-load-vocab", 2), ("f-check-form", 10), ("f-check-value", 3)])
def test_contract_fixtures(fixture_rows, cid, n):
    rows = fixture_rows(cid)
    assert len(rows) == n and all(ok for _, ok, _ in rows), rows


def test_registry_shape(voc):
    why = voc.forms["why"]
    assert voc.version == "3.0.0" and why.layer == "why" and why.args == (("id",),)
    assert why.fields["term"].required and not why.fields["phase"].required
    assert why.fields["qual"].type == ("list", ("form", ("when", "where", "who")))
    assert "via" in voc.gloss_qualifiers and "manifest" in voc.forms and "checks" in voc.gloss_verbs


@pytest.mark.parametrize("text", ["(vocab x) (vocab y)", "(form a :layer meta) (form a :layer meta)",
                                  "(form a)", "(form a :layer meta :args ((nope)))", "(frob)",
                                  "(form a :layer meta :colour red)", "(form a :layer meta :fields ((field b)))"])
def test_malformed_vocab_raises(tmp_path, text):
    p = tmp_path / "v.tdg"
    p.write_text(text)
    if text.startswith("(vocab"):
        assert load_vocab([str(p)]).forms == {}
        return
    with pytest.raises(VocabError):
        load_vocab([str(p)])


def test_unreadable_vocab_raises(tmp_path):
    p = tmp_path / "v.tdg"
    p.write_text("(form a")
    with pytest.raises(VocabError):
        load_vocab([str(p)])


@pytest.mark.parametrize("text,want", [
    ("()", [("V002", None)]),
    ("(\"s\" a)", [("V002", "s")]),
    ("(why)", [("V003", "why"), ("V009", "why :term"), ("V009", "why :text")]),
    ("(why w1 w2 :term t :text \"x\")", [("V004", "why w1")]),
    ("(why w1 :term t :text \"x\" :aspirational t)", [("V005", "why w1 :aspirational")]),
    ("(why w1 :term t :text \"x\" :qual ((who r) (cite :quote \"q\")))", [("V013", "why w1 :qual")]),
    ("(what t1 :term t :for (w1) :text \"x\" :gloss (checks a :via b :colour c))", [("V011", "what t1 :gloss")]),
    ("(what t1 :term t :for (w1 5) :text \"x\")", [("V005", "what t1 :for")]),
    ("(claim c1 :text \"x\" :cites ((cite :url \"u\")))", [("V009", "claim c1 :cites (cite) :quote")]),
])
def test_check_form_cases(voc, text, want):
    assert codes(check_form(voc, form(text))) == want


def test_allowed_restricts_head(voc):
    assert codes(check_form(voc, form("(why w1 :term t :text \"x\")"), frozenset({"what"}), "p")) == [("V013", "p")]


def test_diagnostic_has_position(voc):
    [d] = check_form(voc, read_text("\n  (whyy w1)", "f.tdg")[0])
    assert (d.pos.origin, d.pos.line, d.pos.col, d.severity) == ("f.tdg", 2, 3, "error")


def test_or_type_accepts_id_or_form(voc):
    t = parse_type(form("(or id (form contract))"), "x")
    assert check_value(voc, t, form("c-a"), "v") == []
    assert check_value(voc, t, form("(contract c-b :level function :maturity frozen)"), "v") == []
    assert codes(check_value(voc, t, form("(why w :term t :text \"x\")"), "v")) == [("V013", "v")]
    assert codes(check_value(voc, t, form("5"), "v")) == [("V005", "v")]


@pytest.mark.parametrize("ty,text,ok", [("int", "5", True), ("int", "true", False), ("id", "\"a.b\"", True),
                                        ("id", "5", False), ("kw", ":k", True), ("sexpr", "(1 (2))", True),
                                        ("(ref why)", "w1", True), ("(ref why)", "(w1)", False),
                                        ("(enum a b)", "c", False), ("str", "s", False)])
def test_atom_types(voc, ty, text, ok):
    assert (check_value(voc, parse_type(form(ty), "x"), form(text), "v") == []) == ok
