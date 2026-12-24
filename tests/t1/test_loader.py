"""c-loader: fixtures plus loading behaviour beyond them."""
import pytest

from taskdagger.loader import load_forms, load_suite, load_texts
from taskdagger.reader import read_text
from taskdagger.vocab import load_vocab

H = '(suite s :title "t" :version "1" :status draft)\n'


def codes(diags):
    return sorted((d.code, d.subject) for d in diags)


@pytest.mark.parametrize("cid,n", [("f-load-suite", 6), ("f-load-texts", 7), ("f-load-forms", 2)])
def test_contract_fixtures(fixture_rows, cid, n):
    rows = fixture_rows(cid)
    assert len(rows) == n and all(ok for _, ok, _ in rows), rows


def test_clean_suite_model(monkeypatch, root):
    monkeypatch.chdir(root)
    m, d = load_suite("tests/data/t1/clean")
    assert d == [] and m.files == ("suite.tdg", "why.tdg") and set(m.index) == {"s", "w1"} and m.root == "tests/data/t1/clean"


def test_dup_message_names_both_files(monkeypatch, root):
    monkeypatch.chdir(root)
    m, [d] = load_suite("tests/data/t1/dup-id")
    assert "a.tdg" in d.message and "b.tdg" in d.message and m.index["w1"].file == "a.tdg"


def test_read_error_keeps_other_files(monkeypatch, root):
    monkeypatch.chdir(root)
    m, [d] = load_suite("tests/data/t1/one-bad-file")
    assert m.files == ("suite.tdg", "bad.tdg") and "s" in m.index and d.code == "R001" and d.subject == "bad.tdg"


def test_invalid_forms_still_indexed_and_all_errors_reported():
    m, d = load_texts({"s.tdg": H + '(why w1 :term t) (whyy w2) (what t1 :term t :for (w1) :text "x" :colour red)'})
    assert set(m.index) >= {"w1", "t1"}
    assert codes(d) == [("V001", "whyy"), ("V006", "what t1 :colour"), ("V009", "why w1 :text")]


def test_two_headers_and_meta_placement():
    _, d = load_texts({"a.tdg": H, "b.tdg": '(suite s2 :title "t" :version "1" :status draft) (interface :description "d") (term x :cat form :text "a")'})
    assert codes(d) == [("M004", "s2"), ("M005", "interface")]


def test_string_and_symbol_ids_collide():
    _, d = load_texts({"s.tdg": H + '(why "w1" :term t :text "x") (why w1 :term t :text "y")'})
    assert codes(d) == [("M001", "w1")]


def test_nested_contract_duplicates_top_level():
    _, d = load_texts({"s.tdg": H + '(contract r :level module :maturity frozen :hierarchy (contains (contract k :level function :maturity frozen))) (contract k :level function :maturity frozen)'})
    assert codes(d) == [("M001", "k")]


def test_load_forms_matches_load_texts_and_takes_vocab():
    texts = {"s.tdg": H + '(term x :cat form :text "a") (term x :cat form :text "b")'}
    voc = load_vocab()
    a = codes(load_texts(texts, voc)[1])
    b = codes(load_forms({n: read_text(t, n) for n, t in texts.items()}, ".", voc)[1])
    assert a == b == [("M002", "x")]


def test_load_texts_requires_dict():
    with pytest.raises(TypeError):
        load_texts(["s.tdg"])


def test_load_order_follows_contains_and_orphans_appended(tmp_path):
    (tmp_path / "suite.tdg").write_text(H.replace(")\n", ' :contains ("z.tdg" "a.tdg"))\n'))
    (tmp_path / "z.tdg").write_text('(why w1 :term t :text "x")')
    (tmp_path / "a.tdg").write_text('(why w2 :term u :text "y")')
    (tmp_path / "loose.tdg").write_text('(why w3 :term v :text "z")')
    m, d = load_suite(str(tmp_path))
    assert m.files == ("suite.tdg", "z.tdg", "a.tdg") and "w3" not in m.index
    assert codes(d) == [("M010", "loose.tdg")]


def test_hy_source_reads_brackets_canonical_refuses_them(tmp_path):
    body = '(why w1 :term t :text "x" :notes [1 2])'
    _, d = load_texts({"suite.tdg": H.replace(")\n", ' :contains ("a.tdg"))'), "a.tdg": body})
    assert "M011" not in [x.code for x in d]
    _, d = load_texts({"suite.tdg": H.replace(")\n", ' :reader canonical :contains ("a.tdg"))'), "a.tdg": body})
    assert any(x.code.startswith("R") for x in d)


def test_in_memory_listed_but_absent_is_m008():
    _, d = load_texts({"suite.tdg": H.replace(")\n", ' :contains ("gone.tdg"))')})
    assert codes(d) == [("M008", "gone.tdg")]


def test_project_macro_call_not_indexed():
    m, d = load_texts({"s.tdg": H + '(macro leaf (id) :doc "d" (form-of "contract" id)) (leaf f-a) (nosuch x)'})
    assert [x.code for x in d] == ["V001"] and "f-a" not in m.index
    assert [f.head for f in m.forms if f.parent is None] == ["suite", "macro", "leaf", "nosuch"]
