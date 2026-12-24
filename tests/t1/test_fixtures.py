"""c-fixtures: fixtures plus conversion, comparison and runner edge cases."""
import importlib

import pytest

from taskdagger.diag import Diagnostic
from taskdagger.fixtures import Evidence, from_data, run_contract, run_fixture, to_data
from taskdagger.loader import load_texts
from taskdagger.nodes import Kw, SList, Str, Sym
from taskdagger.reader import read_text
from taskdagger.writer import write_canonical

H = '(suite s :title "t" :version "1" :status draft) '
NOW = lambda: "2026-01-01T00:00:00Z"  # noqa: E731


def rows_for(fixture_rows, cid):
    return [(cid, label, ok, detail) for label, ok, detail in fixture_rows(cid)]


@pytest.mark.parametrize("cid,n", [("f-to-data", 3), ("f-from-data", 3), ("f-run-fixture", 8), ("f-run-contract", 2)])
def test_contract_fixtures(fixture_rows, cid, n):
    rows = rows_for(fixture_rows, cid)
    assert len(rows) == n
    assert all(ok for _, _, ok, _ in rows), rows


def model_with(body, entry="tests.adapters.fixtures:raise-z"):
    text = H + f'(contract f :level function :maturity frozen :interface (interface :entry "{entry}") :fixtures ({body}))'
    m, d = load_texts({"s.tdg": text})
    return m


def test_to_data_records_and_diagnostics():
    d = Diagnostic("V001", "error", "m", subject="x")
    assert write_canonical(to_data(d)) == '(Diagnostic :code "V001" :severity error :subject "x")'
    assert write_canonical(to_data(Diagnostic("M003", "error", "m"))) == '(Diagnostic :code "M003" :severity error)'
    e = Evidence("c", "l", True, "", None, "t")
    assert write_canonical(to_data(e)) == '(Evidence :contract "c" :label "l" :ok true :detail "" :actual nil :at "t")'
    assert write_canonical(to_data({"a_b": (Sym("s"), Kw("k"))})) == "(:a_b (s :k))"  # keys verbatim


def test_kwargs_mangle_top_level_only():
    from taskdagger.fixtures import kwargs_of
    from taskdagger.reader import read_text
    kw = kwargs_of(read_text("(:test-path (:a-b 1))")[0])
    assert kw == {"test_path": {"a-b": 1}}


def test_plist_compare_as_maps_nested():
    from taskdagger.fixtures import canonical_pair
    from taskdagger.reader import read_text
    got, want = canonical_pair(read_text("(:b (:y 1 :x 2) :a 3)")[0], read_text("(:a 3 :b (:x 2 :y 1))")[0])
    assert got == want
    got, want = canonical_pair(read_text("(:a 1)")[0], read_text("(:a 2)")[0])
    assert got != want


def test_from_data_atoms_and_empty():
    assert from_data(read_text("()")[0]) == [] and from_data(read_text('"s"')[0]) == "s"
    assert type(from_data(read_text("x")[0])) is Sym
    with pytest.raises(TypeError):
        from_data("plain")


def test_diagnostic_multiset_and_error_code_mismatch(monkeypatch, root):
    monkeypatch.chdir(root)
    m = model_with('(fixture "a" :input (:a 1) :expected-error (ZErr "Z2")) (fixture "b" :input () :expected-error ZErr)'
                   ' (fixture "c" :input (:a 1) :expected-output 1)')
    ev = run_contract(m, "f", now=NOW)
    assert [(e.label, e.ok, e.actual) for e in ev] == [("a", False, '(ZErr "Z1")'), ("b", True, '(ZErr "Z1")'),
                                                       ("c", False, '(ZErr "Z1")')]
    assert all(e.at == "2026-01-01T00:00:00Z" and e.contract == "f" for e in ev)


def test_multiset_comparison(monkeypatch, root):
    monkeypatch.chdir(root)
    m = model_with('(fixture "m" :input (:text "(whyy a) (why b)") :expected-output ((Diagnostic :code "V009" :severity error :subject "why b :text") '
                   '(Diagnostic :code "V009" :severity error :subject "why b :term") (Diagnostic :code "V001" :severity error :subject "whyy")))',
                   "tests.adapters.fixtures:check-all")
    [e] = run_contract(m, "f", resolve=lambda _: _check_all, now=NOW)
    assert e.ok, e.detail


def _check_all(text):
    from taskdagger.vocab import check_form, load_vocab
    v = load_vocab()
    return [d for n in read_text(text) for d in check_form(v, n)]


def test_no_entry_and_custom_resolve(monkeypatch, root):
    monkeypatch.chdir(root)
    m, _ = load_texts({"s.tdg": H + '(contract g :level function :maturity frozen :fixtures ((fixture "x" :input () :expected-output 1)))'})
    [e] = run_contract(m, "g", now=NOW)
    assert (e.label, e.ok, e.detail) == ("no entry", False, "no entry")
    m = model_with('(fixture "k" :input (:a 1 :b 2) :expected-output 3)', "x:add")
    [e] = run_contract(m, "f", resolve=lambda _: (lambda a, b: a + b), now=NOW)
    assert e.ok and e.actual == "3"


def test_fixture_file_expanded(tmp_path):
    (tmp_path / "fx.tdg").write_text('(fixture "from file" :input (:a 1) :expected-error ZErr)')
    text = H + '(contract f :level function :maturity frozen :interface (interface :entry "tests.adapters.fixtures:raise-z") :fixtures ((fixture-file "fx.tdg")))'
    from taskdagger.loader import load_forms
    m, _ = load_forms({"s.tdg": read_text(text)}, str(tmp_path))
    [e] = run_contract(m, "f", now=NOW)
    assert (e.label, e.ok) == ("from file", True)


def test_unconvertible_result_fails(monkeypatch, root):
    monkeypatch.chdir(root)
    m = model_with('(fixture "f" :input () :expected-output 1)', "x:y")
    [e] = run_contract(m, "f", resolve=lambda _: (lambda: 1.5), now=NOW)
    assert not e.ok and "unsupported" in e.detail


def test_keyword_only_list_is_positional_and_duplicates_refused():
    import pytest
    from taskdagger.nodes import SList, Kw
    from taskdagger.reader import read_text
    from taskdagger.fixtures import map_normal
    assert from_data(SList([Kw("a"), Kw("b")])) == [Kw("a"), Kw("b")]
    with pytest.raises(ValueError):
        map_normal(read_text("(:a 1 :a 2)")[0])
