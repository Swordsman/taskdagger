"""c-hashing: fixtures (both runners) plus edge cases."""
import hashlib
import pathlib

import pytest

from taskdagger.fixtures import run_contract
from taskdagger.hashing import HashError, HashSubset, hash_input_from_form, hash_v2, short_hash, signature_hash, subset_node
from taskdagger.writer import write_canonical
from taskdagger.loader import load_texts
from taskdagger.expand import load_expanded

CIDS = [("f-hash-input-from-form", 4), ("f-hash-input-from-json", 3),
        ("f-hash-v2", 5), ("f-signature-hash", 4), ("f-short-hash", 2)]
HDR = '(suite s :title "t" :version "1" :status draft) '


def subset(text, cid="c-a", files=None, root="."):
    texts = {"s.tdg": HDR + text}
    m = load_texts(texts)[0]
    return hash_input_from_form(m, m.index[cid])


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


def test_v2_is_sha256_of_canonical_sexpr_text():
    s = subset('(contract c-a :level function :maturity provisional :interface (interface :signature "s" :invariants ("x" (k 1))))')
    text = write_canonical(subset_node(s))
    assert text.startswith("(hash-subset ") and hash_v2(s).full == hashlib.sha256(text.encode("utf-8")).hexdigest()


def test_hashing_module_has_no_json():
    import taskdagger.hashing as h
    src = pathlib.Path(h.__file__).read_text()
    assert "import json" not in src and "json." not in src and not hasattr(h, "hash_v1")


def test_v2_ignores_meta_review_and_maturity():
    a = subset('(contract c-a :level function :maturity provisional :interface (interface :signature "f"))')
    b = subset('(contract c-a :level function :maturity frozen :review (review :by "x" :at "y") '
               ':meta (meta :name "n") :interface (interface :signature "f"))')
    assert hash_v2(a) == hash_v2(b)


def test_v2_absent_signature_is_nil_and_error_symbol_normalised():
    s = subset('(contract c-a :level function :maturity provisional :fixtures ((fixture "e" :input () :expected-error E)))')
    assert str(s.signature) == "nil"
    assert hash_v2(s).recipe == 2


def test_fixture_file_entries_hashed_by_content(tmp_path):
    (tmp_path / "fx.tdg").write_text('(fixture "l" :input (:x 1) :expected-output 2)')
    m = load_texts({"s.tdg": HDR + '(contract c-a :level function :maturity provisional :fixtures ((fixture-file "fx.tdg")))'})[0]
    from dataclasses import replace
    m = replace(m, root=str(tmp_path))
    inline = subset('(contract c-a :level function :maturity provisional :fixtures ((fixture "z" :input (:x 1) :expected-output 2)))')
    assert hash_v2(hash_input_from_form(m, m.index["c-a"])) == hash_v2(inline)


def test_short_hash_rejects_uppercase():
    with pytest.raises(ValueError):
        short_hash("A" * 64)


def test_signature_hash_recipe1_retired():
    with pytest.raises(HashError) as e:
        signature_hash(HashSubset(None, (), (), ()), 1)
    assert e.value.code == "H004"


def test_texts_lone_atom_and_bad_value():
    from taskdagger.hashing import texts, HashError
    from taskdagger.nodes import Str, Sym, Int, SList
    assert texts(Str("x")) == ("x",)
    assert texts(Sym("y")) == ("y",)
    assert texts(None) == ()
    assert texts(SList([Sym("b"), SList([Sym("a")])])) == ("(a)", "b")
    with pytest.raises(HashError) as e:
        texts(Int(3))
    assert e.value.code == "H002"
