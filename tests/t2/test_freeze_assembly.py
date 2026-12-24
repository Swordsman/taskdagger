"""c-freeze-assembly: fixtures (both runners) plus edge cases."""
import pytest

from taskdagger.expand import load_expanded
from taskdagger.fixtures import run_contract
from taskdagger.freeze_assembly import check_assembly, governing, mock_table
from taskdagger.loader import load_texts

CIDS = [("f-check-assembly", 3), ("f-governing", 4), ("f-mock-table", 2)]
HDR = '(suite s :title "t" :version "1" :status draft) '
SIG = '(contract {} :level function :maturity provisional :interface (interface :signature (-> (bundle :i Int) (bundle {})){}))'


def model(text):
    return load_texts({"s.tdg": HDR + text})[0]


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


def test_field_kept_along_chain_is_clean_and_cycle_safe():
    text = (SIG.format("a", ":raw Str", "") + SIG.format("b", ":raw Str", "") +
            SIG.format("c", ":z Int", ' :invariants ("requires field raw")') +
            '(contract p :level project :maturity provisional :references (refs (bind (from a :port raw) (to b :port i)) '
            '(bind (from b :port raw) (to c :port i)) (bind (from b :port raw) (to a :port i))))')
    assert check_assembly(model(text)) == []


def test_governing_same_value_agrees_and_labels_only():
    r, d = governing([{"kind": "convention", "source": "cv", "key": "k", "value": "v"},
                      {"kind": "frozen-contract", "source": "c", "key": "k", "value": "v"}], "t")
    assert r["kind"] == "frozen-contract" and d == []
    assert governing([{"kind": "label", "source": "l", "key": "k", "value": "v"}], "t") == (None, [])


def test_mock_table_rows_in_order():
    m = model('(contract c-a :level function :maturity frozen :fixtures ((fixture "1" :input (:a 1) :expected-output 1) '
              '(fixture "2" :input (:a 2) :expected-output 4)))')
    assert [str(r["output"]) for r in mock_table(m, "c-a")] == ["1", "4"]


MACRO = ('(macro leaf (id sig) :doc "A provisional function contract."\n'
         '  `(contract ~id :level function :maturity provisional :interface (interface :signature ~sig :side-effects (none))))\n'
         '(leaf f-a "f(x) -> int")')
PLAIN = '(contract f-a :level function :maturity provisional :interface (interface :signature "f(x) -> int" :side-effects (none)))'


def test_freeze_hash_is_over_expanded_output():
    """A macro call and its hand-written expansion freeze to the same hash (the hash sees expanded output)."""
    from taskdagger.expand import expanded, load_expanded
    from taskdagger.freeze_assembly import freeze_hash
    via_macro, plain = model(MACRO), model(PLAIN)
    assert expanded(plain)[1] is None and expanded(via_macro)[1] is not None
    h1, h2 = freeze_hash(via_macro, "f-a"), freeze_hash(plain, "f-a")
    assert h1.full == h2.full and h1.recipe == 2 and h1.short == h1.full[:16]


def test_freeze_hash_unknown_contract():
    from taskdagger.freeze_assembly import freeze_hash
    with pytest.raises(KeyError):
        freeze_hash(model(PLAIN), "f-z")


def test_freeze_check_hashes_expanded_contract():
    from taskdagger.freeze import freeze_check
    from taskdagger.freeze_assembly import freeze_hash
    text = MACRO.replace(':maturity provisional :interface (interface :signature ~sig :side-effects (none))',
                         ':maturity provisional :interface (interface :description "d" :signature ~sig :side-effects (none)) '
                         ':fixtures ((fixture "h" :input (:x 1) :expected-output 1) (fixture "e" :input (:x 0) :expected-error ValueError))')
    m = model(text)
    r = freeze_check(m, "f-a", mode="spec-only")
    assert r.ok and r.hash == freeze_hash(m, "f-a")
