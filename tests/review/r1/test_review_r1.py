"""Independent review r1 repros. Each test is expected to FAIL until fixed."""
import os
import stat
import pytest
import hy  # noqa: F401
from taskdagger.nodes import Sym, Kw, Str, Int, SList
from taskdagger.reader import read_text, ReadError
from taskdagger.writer import write_canonical, digest
from taskdagger.fixtures import canonical_pair, from_data
from taskdagger.fsutil import atomic_write
from taskdagger.loader import load_texts
from taskdagger.hashing import hash_input_from_form, hash_v2

HDR = '(suite s :title "t" :version "1" :status draft) '


def test_sym_and_int_have_distinct_identity():
    # c-writer: read-text(write-canonical(n)) == [n] for every node; Sym('12') breaks it
    # and collides with Int(12) in digest (canonical identity). Per dc-reneg-review the writer
    # refuses it (W002), so the collision cannot happen.
    from taskdagger.writer import WriteError
    with pytest.raises(WriteError) as e:
        digest(Sym("12"))
    assert e.value.code == "W002"
    assert digest(Sym("a12")) != digest(Int(12))


def test_unwritable_symbol_text_refused():
    # Sym/Kw text outside the grammar must not be written silently.
    for node in (Sym("a b"), Kw(""), Sym(""), Sym("x.y")):
        try:
            out = write_canonical(node)
        except Exception:
            continue
        assert False, f"{node!r} written as {out!r}"


def test_forbidden_char_after_digit_is_r006():
    # c-reader: any of [ ] { } ... outside strings is R006
    with pytest.raises(ReadError) as e:
        read_text("1[")
    assert e.value.code == "R006"


def _subset(text):
    model, _ = load_texts({"s.tdg": HDR + text})
    return hash_input_from_form(model, model.index["c-a"])


def test_v2_hash_sees_string_invariants():
    # an :invariants value that is a single string is dropped from the subset,
    # so editing it never changes the hash (silent identity loss).
    a = _subset('(contract c-a :level function :maturity provisional :interface (interface :signature "f" :invariants "x must hold"))')
    b = _subset('(contract c-a :level function :maturity provisional :interface (interface :signature "f" :invariants "y must hold"))')
    assert hash_v2(a).full != hash_v2(b).full


def test_v2_nested_invariant_not_python_repr():
    # nested list invariants are hashed via Python repr of node objects, not canonical text
    s = _subset('(contract c-a :level function :maturity provisional :interface (interface :signature "f" :invariants ((a b))))')
    assert all("Sym(" not in t for t in s.invariants)


def test_hash_and_model_agree_on_keyword_valued_field():
    # model.split-node drops ':expected-output :k' (value is a keyword) while hashing kw-fields keeps it:
    # the hash covers a fixture field the model/fixture-runner/freeze gate never see.
    text = '(contract c-a :level function :maturity provisional :interface (interface :signature "f") :fixtures ((fixture "l" :input () :expected-output :k)))'
    model, _ = load_texts({"s.tdg": HDR + text})
    fx = model.index["c-a"].fields["fixtures"][0]
    from taskdagger.model import split_node
    seen_by_model = "expected-output" in split_node(fx)[1]
    in_hash = "expected-output" in write_canonical(hash_input_from_form(model, model.index["c-a"]).fixtures[0])
    assert seen_by_model == in_hash


def test_keyword_only_list_order_matters():
    # map-normal treats a positional list of keywords as a plist and reorders it
    actual = SList([Kw("a"), Kw("b"), Kw("c"), Kw("d")])
    expected = read_text("(:c :d :a :b)")[0]
    got, want = canonical_pair(actual, expected)
    assert got != want


def test_duplicate_plist_key_not_silently_dropped():
    # from-data collapses (:a 1 :a 2) to {'a': 2}: silent data loss in fixture inputs
    with pytest.raises(ValueError):
        from_data(read_text("(:a 1 :a 2)")[0])


def test_atomic_write_keeps_mode(tmp_path):
    p = tmp_path / "f.txt"
    p.write_text("old")
    os.chmod(p, 0o644)
    atomic_write(str(p), "new")
    assert stat.S_IMODE(os.stat(p).st_mode) == 0o644
