"""c-writer: fixtures plus round trips, pretty layout and identity."""
import hashlib

import pytest

from taskdagger.nodes import Int, Kw, Pos, SList, Str, Sym
from taskdagger.reader import read_text
from taskdagger.writer import WriteError, digest, digest_forms, write_canonical, write_pretty

CONTRACTS = ["f-write-canonical", "f-write-source", "f-digest", "f-digest-forms", "f-write-pretty"]

SAMPLE = ('(contract c-x :level module :maturity frozen :for (wt-a wt-b)\n'
          '  :interface (interface :description "A long description that will not fit on one line at all, '
          'surely not in forty columns" :invariants ("one" "two\\tthree" "caf\u00e9"))\n'
          '  :fixtures ((fixture "f" :input (:n -3) :expected-output ())))\n'
          '(note :text "x\\ny")')


@pytest.mark.parametrize("cid", CONTRACTS)
def test_contract_fixtures(fixture_rows, cid):
    rows = fixture_rows(cid)
    assert rows and all(ok for _, ok, _ in rows), rows


def test_canonical_round_trip():
    for n in read_text(SAMPLE):
        assert read_text(write_canonical(n)) == [n]


def test_canonical_ignores_positions():
    a = SList([Sym("a", Pos("x", 9, 9)), Kw("k"), Str("s"), Int(-2)], Pos("x", 1, 1))
    b = SList([Sym("a"), Kw("k"), Str("s"), Int(-2)])
    assert write_canonical(a) == write_canonical(b) == '(a :k "s" -2)'


@pytest.mark.parametrize("cp", [0, 0x1f, 0x7f, 0x0d])
def test_control_characters_refused(cp):
    with pytest.raises(WriteError) as e:
        write_canonical(Str(chr(cp)))
    assert e.value.code == "W001"


def test_unicode_kept_verbatim():
    assert write_canonical(Str("\u00e9\u4e2d")) == '"\u00e9\u4e2d"'


def test_plain_python_values_refused():
    for v in ["a", 1, True, ["a"]]:
        with pytest.raises(TypeError):
            write_canonical(v)


def test_digest_is_sha256_of_canonical():
    [n] = read_text('(a "b")')
    assert digest(n) == hashlib.sha256(b'(a "b")').hexdigest()
    assert digest_forms(read_text("(a) (b)")) == hashlib.sha256(b"(a)\n(b)").hexdigest()
    assert digest_forms(()) == hashlib.sha256(b"").hexdigest()


@pytest.mark.parametrize("width", [1, 20, 40, 100, 1000])
def test_pretty_round_trip_and_deterministic(width):
    nodes = read_text(SAMPLE)
    out = write_pretty(nodes, width)
    assert read_text(out) == nodes
    assert out == write_pretty(read_text(out), width)
    assert out.endswith(")\n") and not out.endswith("\n\n")


def test_pretty_layout():
    nodes = read_text('(why w1 :term t :text "a long text here") (b)')
    assert write_pretty(nodes, 100) == '(why w1 :term t :text "a long text here")\n\n(b)\n'
    assert write_pretty(nodes, 20) == '(why w1\n  :term t\n  :text "a long text here")\n\n(b)\n'


def test_pretty_empty_and_bad_args():
    assert write_pretty([]) == "\n"
    with pytest.raises(ValueError):
        write_pretty([], True)
    with pytest.raises(TypeError):
        write_pretty("(a)")


def test_code_refused():
    from taskdagger.nodes import Code, SList, Sym
    from taskdagger.writer import WriteError, write_canonical
    with pytest.raises(WriteError) as e:
        write_canonical(SList([Sym("a"), Code(None, "[1]")]))
    assert e.value.code == "W003"


@pytest.mark.parametrize("text", ["+1", "+0", "NaN", "-Inf", "Inf", "Infinity", "1e5", ".5", "1_0", "0x1F"])
def test_symbols_hy_reads_as_numbers_are_refused(text):
    with pytest.raises(WriteError) as e:
        write_canonical(Sym(text))
    assert e.value.code == "W002"


@pytest.mark.parametrize("text", ["+", "-", "-x", "inf", "nan", "e5", "a1"])
def test_symbols_hy_reads_as_symbols_are_written(text):
    assert write_canonical(Sym(text)) == text
