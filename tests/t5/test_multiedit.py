"""c-multiedit: fixtures (both runners) plus near misses, rollback, work orders, sessions and CLI edge cases."""
import io
import os
import subprocess
import sys
from contextlib import redirect_stderr, redirect_stdout

import pytest

from taskdagger import multiedit as me
from taskdagger.fixtures import run_contract
from taskdagger.expand import load_expanded

CIDS = [("f-me-edit", 4), ("f-me-dry-run", 2), ("f-me-work-order", 5), ("f-me-transact", 2),
        ("f-me-session", 3), ("f-me-pipe", 3), ("f-me-legacy-tests", 2)]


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


def run(argv, stdin=""):
    out, err = io.StringIO(), io.StringIO()
    old = sys.stdin
    sys.stdin = io.StringIO(stdin)
    try:
        with redirect_stdout(out), redirect_stderr(err):
            code = me.main(argv)
    finally:
        sys.stdin = old
    return code, out.getvalue(), err.getvalue()


def test_near_miss_best_first(tmp_path):
    f = tmp_path / "f.txt"
    f.write_text("alpha\nbeta\n")
    m = me.MultiEdit()
    m.read(str(f))
    with pytest.raises(me.MultiEditError) as ei:
        m.edit(0, 0, "betta", "x")
    assert ei.value.code == "ME001"
    assert ei.value.near_misses[0].best == "beta"
    assert ei.value.near_misses[0].ratio > ei.value.near_misses[-1].ratio


def test_failed_batch_writes_nothing(tmp_path):
    a, b = tmp_path / "a.txt", tmp_path / "b.txt"
    a.write_text("one\n")
    b.write_text("x\nx\n")
    m = me.MultiEdit()
    m.read(str(a), str(b))
    m.edit(0, 0, "one", "ONE")
    with pytest.raises(me.MultiEditError) as ei:
        m.edit(1, 0, "x", "y")
    assert ei.value.code == "ME002"
    assert a.read_text() == "one\n"


def test_span_edit_and_dry_run_diff(tmp_path):
    f = tmp_path / "f.txt"
    f.write_text("a\nb\nc\nd\n")
    m = me.MultiEdit()
    m.read(str(f))
    m.edit(0, 0, "b", "X", end="c")
    rep = m.apply(dry_run=True)
    assert f.read_text() == "a\nb\nc\nd\n"
    assert rep.changed == {str(f): 1} and "-b\n" in rep.diff and "+X\n" in rep.diff
    m.apply()
    assert f.read_text() == "a\nX\nd\n"


def test_if_contains_skips_quietly(tmp_path):
    f = tmp_path / "f.txt"
    f.write_text("a\n")
    m = me.MultiEdit()
    m.read(str(f))
    m.edit(0, 0, "a", "A", if_contains="zzz")
    assert m.apply().changed == {}


def test_transact_rollback_restores_tree(tmp_path, monkeypatch):
    monkeypatch.chdir(tmp_path)
    (tmp_path / "a.txt").write_text("a\n")
    with pytest.raises(me.MultiEditError) as ei:
        me.transact([me.Op("edit", "a.txt", start="a", text="A"), me.Op("mv", "a.txt", "b.txt"),
                     me.Op("rm", "missing.txt")])
    assert ei.value.code == "ME006"
    assert (tmp_path / "a.txt").read_text() == "a\n" and not (tmp_path / "b.txt").exists()


def test_transact_dry_run_leaves_tree(tmp_path, monkeypatch):
    monkeypatch.chdir(tmp_path)
    (tmp_path / "a.txt").write_text("a\n")
    rep = me.transact([me.Op("edit", "a.txt", start="a", text="A"), me.Op("mkdir", "d")], dry_run=True)
    assert "+A" in rep.diff and (tmp_path / "a.txt").read_text() == "a\n" and not (tmp_path / "d").exists()


def test_work_order_short_hash_prefix_and_all_drifted(tmp_path, monkeypatch):
    monkeypatch.chdir(tmp_path)
    for n in ("a.txt", "b.txt"):
        (tmp_path / n).write_text(n + "\n")
    rows = [f"| {n} | 1-1 | start | {me.sha256_file(n)[:16]} | x | t |" for n in ("a.txt", "b.txt")]
    (tmp_path / "wo.md").write_text("## Files\n| path | lines | anchor | sha256 | short | modified |\n|---|---|---|---|---|---|\n"
                                    + "\n".join(rows) + "\n## Next\n| path | sha256 |\n|---|---|\n| c.txt | 00 |\n")
    order = me.parse_work_order_files("wo.md")
    assert sorted(order) == ["a.txt", "b.txt"]
    me.check_work_order(order, ["a.txt", "b.txt"])
    (tmp_path / "a.txt").write_text("changed\n")
    (tmp_path / "b.txt").write_text("changed\n")
    with pytest.raises(me.MultiEditError) as ei:
        me.check_work_order(order, ["a.txt", "b.txt"])
    assert ei.value.code == "ME004" and "a.txt" in ei.value.message and "b.txt" in ei.value.message


def test_read_check_and_stale_cli(tmp_path, monkeypatch):
    monkeypatch.chdir(tmp_path)
    (tmp_path / "a.txt").write_text("a\n")
    assert run(["read", "--session", "s", "a.txt"])[0] == 0
    assert run(["read", "--session", "s", "--check", "a.txt"])[1] == ""
    (tmp_path / "a.txt").write_text("b\n")
    assert run(["read", "--session", "s", "--check", "a.txt"])[1] == "a.txt\n"
    code, _, err = run(["edit", "--session", "s", "a.txt"], '(edits (edit :block 0 :start "b" :text "c"))')
    assert code == 1 and err.startswith("ME007:")


def test_malformed_edits_is_me008():
    code, _, err = run(["edit", "x.txt"], "(edits (edit :block 0")
    assert code == 1 and err.startswith("ME008:")


def test_hash_is_16_hex(tmp_path):
    f = tmp_path / "a.txt"
    f.write_text("a\n")
    code, out, _ = run(["hash", str(f)])
    assert code == 0 and out.split()[0] == me.sha256_file(str(f))[:16]


def test_cli_dry_run_prints_diff_only(tmp_path):
    f = tmp_path / "a.txt"
    f.write_text("a\n")
    code, out, _ = run(["edit", "--dry-run", str(f)], '(edits (edit :block 0 :start "a" :text "Z"))')
    assert code == 0 and "+Z" in out and f.read_text() == "a\n"


def test_runs_as_script(tmp_path):
    f = tmp_path / "a.txt"
    f.write_text("hello\n")
    r = subprocess.run([sys.executable, me.__file__, "wc", str(f)], capture_output=True, text=True)
    assert r.returncode == 0 and r.stdout.split()[:3] == ["1", "1", "6"]


def test_cli_edit_keys_idx_block_and_entry_index_in_errors(tmp_path, monkeypatch, capsys):
    import io as _io
    import taskdagger.multiedit as me
    a, b = tmp_path / "a.txt", tmp_path / "b.txt"
    a.write_text("x\n")
    b.write_text("p\nq\n")
    monkeypatch.setattr("sys.stdin", _io.StringIO('(edits (edit :idx 1 :block 0 :start "q" :text "Q"))'))
    assert me.main(["edit", str(a), str(b)]) == 0 and b.read_text() == "p\nQ\n"
    monkeypatch.setattr("sys.stdin", _io.StringIO(
        '(edits (edit :idx 1 :block 0 :start "p" :text "P") (edit :idx 1 :block 0 :start "zz" :text "Z"))'))
    assert me.main(["edit", str(a), str(b)]) == 1
    assert "ME001: entry 1:" in capsys.readouterr().err and b.read_text() == "p\nQ\n"


def test_paths_key_addresses_files_by_path(tmp_path, monkeypatch):
    import io as _io
    a, b = tmp_path / "a.txt", tmp_path / "b.txt"
    a.write_text("v1\n")
    b.write_text("v1\n")
    req = f'(edits (edit :paths ("{a}" "{b}") :block 0 :start "v1" :text "v2"))'
    monkeypatch.setattr("sys.stdin", _io.StringIO(req))
    assert me.main(["edit", str(a), str(b)]) == 0
    assert a.read_text() == b.read_text() == "v2\n"


def test_paths_key_unknown_path_is_me003_with_entry_index(tmp_path, monkeypatch, capsys):
    import io as _io
    a = tmp_path / "a.txt"
    a.write_text("x\n")
    monkeypatch.setattr("sys.stdin", _io.StringIO('(edits (edit :paths ("nope.txt") :block 0 :start "x" :text "y"))'))
    assert me.main(["edit", str(a)]) == 1
    assert "ME003: entry 0:" in capsys.readouterr().err and a.read_text() == "x\n"


@pytest.mark.parametrize("text", ["", "(edits", "(other)", "(edits (edit :block 0))", "(edits (edit :block 0 :start))",
                                  "(edits (edit :block 0 :start \"a\" :bogus 1))", "(edits) (edits)", "(edits \"x\")"])
def test_malformed_requests(text):
    with pytest.raises(me.MultiEditError) as ei:
        me.parse_edits(text)
    assert ei.value.code == "ME008"


def test_reader_round_trips_strings_with_escapes():
    value = 'quote " back \\ newline \n tab\t'
    assert me.read_sexps(me.write_atom(value)) == [value]
    assert me.read_sexps("; comment\n(a :k 1 nil true false)") == [["a", "k", 1, None, True, False]]


def test_session_record_is_tdg_s_expression(tmp_path, monkeypatch):
    monkeypatch.chdir(tmp_path)
    (tmp_path / "a.txt").write_text("a\n")
    me.MultiEdit(session="s1").read("a.txt")
    rec = tmp_path / ".multiedit" / "sessions" / "s1.tdg"
    form = me.read_sexps(rec.read_text())
    assert form[0][:3] == ["session", "id", "s1"]
    assert me.load_session("s1") == {"a.txt": me.sha256_file("a.txt")}
