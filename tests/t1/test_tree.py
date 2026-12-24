"""c-tree: fixtures plus root reading edge cases."""
import pytest

import hy  # noqa: F401
from taskdagger.tree import Root, orphans, read_root, reached_files, records_dir


@pytest.mark.parametrize("cid,n", [("f-read-root", 8), ("f-reached-files", 2), ("f-orphans", 5), ("f-records-dir", 3), ("f-freeze-record", 4)])
def test_contract_fixtures(fixture_rows, cid, n):
    rows = fixture_rows(cid)
    assert len(rows) == n and all(ok for _, ok, _ in rows), rows


def write(tmp_path, files):
    for rel, text in files.items():
        p = tmp_path / rel
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(text, encoding="utf-8")
    return str(tmp_path)


HEAD = '(suite s :title "t" :version "1" :status draft'


def test_views_in_source_order_and_bad_view_dropped(tmp_path):
    root = write(tmp_path, {"suite.tdg": HEAD + ' :views ((view "b.md" :render errata) (view "/abs.md" :render docs) (view "a.md" :render features)))'})
    info, diags = read_root(root)
    assert info.views == (("b.md", "errata"), ("a.md", "features"))
    assert [(d.code, d.subject) for d in diags] == [("M009", "/abs.md")]


def test_extra_form_and_root_self_reference(tmp_path):
    root = write(tmp_path, {"suite.tdg": HEAD + ' :contains ("suite.tdg"))\n(why w1 :term a :text "x")'})
    info, diags = read_root(root)
    assert info.contains == () and sorted(d.code for d in diags) == ["M007", "M009"]


def test_read_error_gives_one_diagnostic(tmp_path):
    root = write(tmp_path, {"suite.tdg": HEAD})
    info, diags = read_root(root)
    assert info is None and len(diags) == 1 and diags[0].code.startswith("R")
    assert records_dir(root) == ".taskdagger"


def test_vocab_diagnostics_pass_through(tmp_path):
    root = write(tmp_path, {"suite.tdg": '(suite s :title "t" :version "1")'})
    info, diags = read_root(root)
    assert info is not None and "V009" in [d.code for d in diags]


def test_orphans_skip_records_and_nested_paths(tmp_path):
    root = write(tmp_path, {"suite.tdg": HEAD + ' :contains ("d/a.tdg") :records (records :dir "r"))',
                            "d/a.tdg": "", "r/x/y.tdg": "", "rx.tdg": ""})
    info, _ = read_root(root)
    assert reached_files(info) == ["suite.tdg", "d/a.tdg"]
    assert [d.subject for d in orphans(root, info)] == ["rx.tdg"]


def test_root_is_frozen():
    r = Root("s", (), ".taskdagger", ())
    with pytest.raises(Exception):
        r.id = "x"


def test_expansion_dir_read_and_defaulted(tmp_path):
    declared = write(tmp_path / "a", {"suite.tdg": HEAD + ' :expansion (expansion :dir "out/exp"))'})
    plain = write(tmp_path / "b", {"suite.tdg": HEAD + ")"})
    assert read_root(declared)[0].expansion_dir == "out/exp"
    assert read_root(plain)[0].expansion_dir == "expanded"
    assert Root("s", (), ".taskdagger", ()).expansion_dir == "expanded"


def test_orphans_skip_expansion_but_not_its_prefix_sibling(tmp_path):
    root = write(tmp_path, {"suite.tdg": HEAD + ' :expansion (expansion :dir "gen"))',
                            "gen/x/y.tdg": "", "generated.tdg": "", "expanded/z.tdg": ""})
    info, _ = read_root(root)
    assert [d.subject for d in orphans(root, info)] == ["expanded/z.tdg", "generated.tdg"]


def test_reader_comes_from_the_parsed_suite_form(root):
    from taskdagger.tree import read_root
    info, _ = read_root(str(root / "tests/data/t1/tree/frozen"))
    assert info.reader == "canonical"
    info, _ = read_root(str(root / "tests/data/t1/tree/ok"))
    assert info.reader == "hy"


@pytest.mark.parametrize("decl", ['(expansion :dir "../x")', '(expansion :dir "/tmp/x")', '(expansion :dir ".")',
                                  '(records :dir "..")'])
def test_generated_dirs_stay_inside_the_root(tmp_path, decl):
    from taskdagger.tree import read_root
    field = decl.split()[0][1:]
    (tmp_path / "suite.tdg").write_text(f'(suite s :title "t" :version "1" :status draft :{field} {decl})\n')
    info, diags = read_root(str(tmp_path))
    assert [d.code for d in diags] == ["M012"]
    assert info.expansion_dir == "expanded" and info.records_dir == ".taskdagger"
