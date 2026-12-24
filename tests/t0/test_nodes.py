"""c-nodes: fixtures plus every interface invariant."""
import copy

import pytest

from taskdagger.nodes import Int, Kw, Pos, SList, Str, Sym, node_kind


def test_contract_fixtures(fixture_rows):
    rows = fixture_rows("c-nodes")
    assert len(rows) == 2 and all(ok for _, ok, _ in rows), rows


@pytest.mark.parametrize("cls", [Sym, Kw, Str])
def test_text_nodes_equal_plain_str_and_own_type(cls):
    assert cls("a") == "a" and "a" == cls("a")
    assert cls("a") == cls("a")
    assert hash(cls("a")) == hash(cls("a")) == hash("a")


def test_sibling_text_types_never_equal():
    for a, b in [(Sym, Str), (Sym, Kw), (Kw, Str)]:
        assert a("x") != b("x") and not (a("x") == b("x"))
    assert len({Sym("x"), Str("x"), Kw("x")}) == 3


def test_positions_ignored_in_equality():
    p = Pos("f.tdg", 3, 7)
    assert Sym("a", p) == Sym("a") and Int(1, p) == Int(1)
    assert SList([Sym("a")], p) == SList([Sym("a")])
    assert Sym("a", p).pos == p


def test_int_rejects_bool_and_float():
    with pytest.raises(TypeError):
        Int(True)
    with pytest.raises(TypeError):
        Int(1.0)


@pytest.mark.parametrize("v", [True, 1.5, "a", 3, ["a"], None])
def test_node_kind_rejects_non_nodes(v):
    with pytest.raises(TypeError):
        node_kind(v)


def test_node_kind_all():
    assert [node_kind(x) for x in (SList(), Sym("a"), Kw("k"), Str("s"), Int(2))] == \
        ["list", "sym", "kw", "str", "int"]


@pytest.mark.parametrize("args", [(1, 1, 1), ("f", 0, 1), ("f", 1, 0), ("f", True, 1), ("f", 1.0, 1)])
def test_pos_validation(args):
    with pytest.raises(ValueError):
        Pos(*args)


def test_pos_frozen():
    with pytest.raises(Exception):
        Pos("f", 1, 1).line = 2


def test_reprs():
    assert repr(Int(5)) == "5" and repr(Str("s")) == "'s'"
    assert repr(Sym("s")) == "Sym('s')" and repr(Kw("s")) == "Kw('s')"


def test_deepcopy_keeps_type_and_pos():
    n = SList([Sym("a", Pos("f", 1, 2)), Int(3)], Pos("f", 1, 1))
    c = copy.deepcopy(n)
    assert c == n and type(c[0]) is Sym and c[0].pos == Pos("f", 1, 2) and c.pos == n.pos


def test_code_node():
    from taskdagger.nodes import Code, node_kind, Pos
    a, b = Code(None, "[1 2]"), Code(object(), "[1 2]", Pos("o", 1, 1))
    assert node_kind(a) == "code" and a == b and hash(a) == hash(b)
    assert a != Code(None, "[1]") and repr(a) == "Code('[1 2]')"
    with pytest.raises(TypeError):
        Code(None, 5)
