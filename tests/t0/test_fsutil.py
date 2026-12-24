"""c-fsutil: fixtures plus edge cases."""
import os
import re

import pytest

from taskdagger import fsutil as fs

CONTRACTS = ["f-find-suite-files", "f-resolve-in-root", "f-atomic-write", "f-locked", "f-utc-now"]


@pytest.mark.parametrize("cid", CONTRACTS)
def test_contract_fixtures(fixture_rows, cid):
    rows = fixture_rows(cid)
    assert rows and all(ok for _, ok, _ in rows), rows


def test_find_skips_node_modules_and_non_tdg(tmp_path):
    for p in ["z.tdg", "a/y.tdg", "node_modules/n.tdg", ".git/g.tdg", "a/archive/old.tdg", "a/notes.txt"]:
        f = tmp_path / p
        f.parent.mkdir(parents=True, exist_ok=True)
        f.write_text("x")
    assert fs.find_suite_files(str(tmp_path)) == ["a/y.tdg", "z.tdg"]


def test_find_on_file_root_raises(tmp_path):
    f = tmp_path / "f.tdg"
    f.write_text("x")
    with pytest.raises(FileNotFoundError):
        fs.find_suite_files(str(f))


def test_resolve_returns_absolute_normalised(tmp_path):
    got = fs.resolve_in_root(str(tmp_path), "a/./b/../c.tdg")
    assert got == os.path.join(str(tmp_path), "a", "c.tdg")


def test_resolve_prefix_sibling_escapes(tmp_path):
    root = tmp_path / "r"
    root.mkdir()
    with pytest.raises(fs.PathError) as e:
        fs.resolve_in_root(str(root), "../r2/x")
    assert e.value.code == "F002"


def test_atomic_write_replaces_and_leaves_no_temp(tmp_path):
    p = tmp_path / "f.txt"
    p.write_text("old")
    fs.atomic_write(str(p), "new\u00e9")
    assert p.read_text(encoding="utf-8") == "new\u00e9"
    assert sorted(os.listdir(tmp_path)) == ["f.txt"]


def test_lock_reentry_after_release(tmp_path):
    p = str(tmp_path / "t")
    with fs.locked(p, 1):
        pass
    with fs.locked(p, 0.1):
        pass
    assert os.path.exists(p + ".lock")


def test_lock_timeout_code_and_type(tmp_path):
    import fcntl
    p = str(tmp_path / "t")
    fd = os.open(p + ".lock", os.O_RDWR | os.O_CREAT)
    try:
        # flock is per open file description, so a second open in-process contends.
        fcntl.flock(fd, fcntl.LOCK_EX)
        with pytest.raises(fs.LockTimeout) as e:
            with fs.locked(p, 0.2):
                pass
        assert e.value.code == "F003"
    finally:
        os.close(fd)


def test_utc_now_shape():
    assert re.fullmatch(r"\d{4}-\d\d-\d\dT\d\d:\d\d:\d\dZ", fs.utc_now())
