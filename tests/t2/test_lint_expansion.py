"""c-lint-expansion: fixtures (both runners) plus interim rows, L604 and the design suite."""
import os
import shutil

import pytest

from taskdagger.expand import load_expanded
from taskdagger.fixtures import run_contract
from taskdagger.loader import load_suite
from taskdagger.lint_expansion import check, check_expansion


def test_contract_fixtures(fixture_rows):
    rows = fixture_rows("f-check-expansion")
    assert len(rows) == 9 and all(ok for _, ok, _ in rows), rows


def test_c_fixtures_runner_agrees(monkeypatch, root):
    monkeypatch.chdir(root)
    m, _ = load_expanded("design")
    ev = run_contract(m, "f-check-expansion")
    assert len(ev) == 9 and all(e.ok for e in ev), [(e.label, e.detail) for e in ev]


def make_suite(tmp_path, suite_extra, members):
    contains = " ".join(f'"{n}"' for n in members)
    (tmp_path / "suite.tdg").write_text(f'(suite s :title "t" :version "1" :status draft :contains ({contains}) {suite_extra})\n')
    for n, text in members.items():
        p = tmp_path / n
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(text)
    return str(tmp_path)


C = '(contract c-a :level module :maturity provisional)\n'


def test_unexpanded_base_suite_reports_missing_core_output(tmp_path):
    root = make_suite(tmp_path, "", {"c.tdg": C})
    assert [(d.code, d.subject) for d in check_expansion(root)] == [("L602", "expanded/c.tdg")]


def test_interim_core_row_skips_core_output(tmp_path):
    rows = ':outputs ((output contracts :path "contracts" :generator c-expand :check "x" :interim "tool" :until c-a))'
    root = make_suite(tmp_path, rows, {"contracts/c.tdg": C})
    assert check_expansion(root) == []


def test_source_under_expansion_dir(tmp_path):
    # dc-fix6-A: a declared expansion dir that holds a reached file is c-tree M012 (the dir falls back to its
    # default, so output never lands on source); a reached file under the default dir is still L604.
    (tmp_path / "declared").mkdir()
    (tmp_path / "default").mkdir()
    root = make_suite(tmp_path / "declared", ':expansion (expansion :dir "gen")', {"gen/c.tdg": C})
    assert "M012" in [d.code for d in check_expansion(root)]
    root = make_suite(tmp_path / "default", '', {"expanded/c.tdg": C})
    assert "L604" in [d.code for d in check_expansion(root)]


def test_check_without_root_reads_nothing(root):
    m, _ = load_suite(os.path.join(root, "tests/data/t2/expand"))
    assert check(m) == []


def test_design_suite_clean(monkeypatch, root):
    monkeypatch.chdir(root)
    assert check_expansion("design") == []


def test_missing_root():
    with pytest.raises(FileNotFoundError):
        check_expansion("tests/data/t2/absent")


def test_row_dirs_scanned_only_with_generators(tmp_path):
    rows = ':outputs ((output stubs :path "st" :generator c-stubs :check "L603"))'
    root = make_suite(tmp_path, rows, {"c.tdg": C})
    (tmp_path / "st").mkdir()
    (tmp_path / "st" / "x.py").write_text("x\n")
    from taskdagger.expand import collect_macros, expand_tree, load_expanded
    model, _ = load_suite(root)
    for p, t in expand_tree(model, collect_macros(model)[0], ()).outputs.items():
        (tmp_path / p).parent.mkdir(parents=True, exist_ok=True)
        (tmp_path / p).write_text(t)
    assert check_expansion(root) == []
    assert [(d.code, d.subject) for d in check_expansion(root, (lambda m: {},))] == [("L603", "st/x.py")]


def test_record_row_is_neither_compared_nor_scanned(tmp_path, root):
    """A :record true row (the freeze record) is not expansion output: no L601-L603 for its file, even when changed."""
    import shutil
    dst = tmp_path / "s"
    shutil.copytree(root / "tests/data/t2/expand-record", dst)
    (dst / "rec.txt").write_text("changed by a command\n")
    assert [d for d in check_expansion(str(dst)) if d.subject == "rec.txt"] == []
