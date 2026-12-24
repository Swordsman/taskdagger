"""c-reader: fixtures plus positions, edge cases and error positions."""
import sys

import pytest

from taskdagger.nodes import Int, Kw, Pos, SList, Str, Sym
from taskdagger.reader import ReadError, read_file, read_text

CONTRACTS = ["f-read-text", "f-read-file"]


@pytest.mark.parametrize("cid", CONTRACTS)
def test_contract_fixtures(fixture_rows, cid):
    rows = fixture_rows(cid)
    assert rows and all(ok for _, ok, _ in rows), rows


def test_types_and_positions():
    [lst, kw] = read_text('(a\n  "s\nt" -0 -)\n:k-1', "o.tdg")
    assert type(lst) is SList and lst.pos == Pos("o.tdg", 1, 1)
    a, s, z, minus = lst
    assert type(a) is Sym and a.pos == Pos("o.tdg", 1, 2)
    assert type(s) is Str and s == "s\nt" and s.pos == Pos("o.tdg", 2, 3)
    assert type(z) is Int and z == 0 and z.pos == Pos("o.tdg", 3, 4)
    assert type(minus) is Sym and minus == "-"
    assert type(kw) is Kw and kw == "k-1" and kw.pos == Pos("o.tdg", 4, 1)


def test_unicode_in_strings_and_comments_only():
    assert read_text('; caf\u00e9\n"\u00e9\u4e2d"') == ["\u00e9\u4e2d"]
    with pytest.raises(ReadError) as e:
        read_text("ab\u00e9")
    assert e.value.code == "R006" and e.value.pos == Pos("<text>", 1, 3)


@pytest.mark.parametrize("text,code", [
    ("1e5", "R005"), ("-01", "R005"), ("1a", "R005"),
    ("[a]", "R006"), ("a#b", "R006"), ("`a", "R006"), ("a:b", "R006"), ("@", "R006"),
    (":", "R007"), ("::a", "R007"), ('"\\', "R003"), ('"a\\"', "R003"),
])
def test_error_codes(text, code):
    with pytest.raises(ReadError) as e:
        read_text(text)
    assert e.value.code == code


def test_error_positions():
    with pytest.raises(ReadError) as e:
        read_text("x\n  (a (b)")
    assert e.value.pos == Pos("<text>", 2, 3)
    with pytest.raises(ReadError) as e:
        read_text('"ok\\x"')
    assert e.value.pos == Pos("<text>", 1, 4)


def test_symbol_charset_and_not_integers():
    syms = read_text("a-b_c+*/<>=!?|%&$^ +1 -x")
    assert [type(x) for x in syms] == [Sym, Sym, Sym]


def test_empty_and_blank():
    assert read_text("") == [] and read_text("  ; only\n\t") == []


def test_read_file_origin_and_decode(tmp_path):
    p = tmp_path / "f.tdg"
    p.write_text("(x)")
    [n] = read_file(str(p))
    assert n.pos.origin == str(p)
    bad = tmp_path / "bad.tdg"
    bad.write_bytes(b"\xff\xfe(")
    with pytest.raises(UnicodeDecodeError):
        read_file(str(bad))


def test_reader_does_not_import_hy_reader():
    import taskdagger.reader as r
    src = open(r.__file__, encoding="utf-8").read()
    assert "hy.read" not in src and "(import hy" not in src
