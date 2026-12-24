"""c-package: fixtures (both runners) plus bundle contents, determinism and scan edges."""

import shutil
import zipfile

import pytest

from taskdagger.fixtures import run_contract
from taskdagger.expand import load_expanded
import os

from taskdagger.package import build_bundle, reflect_plugin, scan_home_paths, scan_reserved, list_tools

CIDS = [("f-build-bundle", 6), ("f-scan-reserved", 4), ("f-scan-base64", 4),
        ("f-scan-home-paths", 4), ("f-list-tools", 2), ("f-reflect-plugin", 4)]
CLEAN = "tests/data/t5/skill-clean"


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


@pytest.fixture
def skill(tmp_path, root):
    dst = tmp_path / "skill"
    shutil.copytree(f"{root}/{CLEAN}", dst)
    return dst


def test_bundle_contents_and_manifest(skill, tmp_path):
    diags, b = build_bundle(str(skill), str(tmp_path / "out.zip"))
    assert diags == [] and b.manifest["tools"] == ["references/tool.py"] and b.manifest["name"] == "mini"
    with zipfile.ZipFile(b.path) as z:
        names = z.namelist()
        assert names == sorted(names) and "manifest.tdg" in names and "logo.png" in names
        assert "manifest.json" not in names
        assert z.read("manifest.tdg").decode().startswith('(skill-manifest :name "mini"')
        assert all(i.date_time == (1980, 1, 1, 0, 0, 0) for i in z.infolist())


def test_bundle_is_byte_identical(skill, tmp_path):
    a = build_bundle(str(skill), str(tmp_path / "a.zip"))[1].path
    b = build_bundle(str(skill), str(tmp_path / "b.zip"))[1].path
    assert open(a, "rb").read() == open(b, "rb").read()


def test_missing_frontmatter_blocks(skill, tmp_path):
    (skill / "SKILL.md").write_text("# no frontmatter\n")
    diags, b = build_bundle(str(skill), str(tmp_path / "o.zip"))
    assert [d.code for d in diags] == ["PK005"] and b is None and not (tmp_path / "o.zip").exists()


def test_every_scan_runs_before_refusal(skill, tmp_path):
    (skill / "references" / "chl-notes.md").write_text("path /root/x and " + "A" * 300 + "\n")
    diags, _ = build_bundle(str(skill), str(tmp_path / "o.zip"))
    assert sorted(d.code for d in diags) == ["PK002", "PK003", "PK004"]


def test_cache_dirs_skipped(skill, tmp_path):
    (skill / "references" / "__pycache__").mkdir()
    (skill / "references" / "__pycache__" / "x.pyc").write_bytes(b"\x00chl")
    diags, b = build_bundle(str(skill), str(tmp_path / "o.zip"))
    assert diags == [] and not any("__pycache__" in f for f in b.files)


def test_scan_edges():
    assert scan_reserved("a.md", "CHL-ok", {"CHL": "x"})[0].subject == "a.md:chl"
    assert scan_home_paths("a", "C:\\Users\\j\\x") and scan_home_paths("a", "/Users/j/") and not scan_home_paths("a", "/home/")
    assert list_tools(("references/z.hy", "references/a.py")) == ["references/a.py", "references/z.hy"]


def test_default_out_is_name_skill_with_aimpack_beside(skill):
    diags, b = build_bundle(str(skill))
    out = skill.parent / "mini.skill"
    assert diags == [] and b.path == str(out) and zipfile.is_zipfile(out)
    pack, txt = skill.parent / "mini.aimpack", skill.parent / "mini.aimpack.txt"
    assert pack.exists() and os.path.samefile(pack, txt)


def test_aimpack_holds_every_file_text_and_base64(skill, tmp_path):
    build_bundle(str(skill), str(tmp_path / "x.skill"))
    text = (tmp_path / "x.aimpack").read_text()
    assert text.startswith("MIME-Version: 1.0\nContent-Type: multipart/mixed;")
    for name in ("SKILL.md", "logo.png", "references/a.md", "references/tool.py", "manifest.tdg"):
        assert f'filename="{name}"' in text
    assert "Content-Transfer-Encoding: base64" in text and "second line of text" in text
    boundary = text.split('boundary="')[1].split('"')[0]
    assert text.rstrip("\n").endswith(f"--{boundary}--")


def test_aimpack_rebuild_replaces_hardlink(skill, tmp_path):
    build_bundle(str(skill), str(tmp_path / "x.skill"))
    (skill / "references" / "a.md").write_text("# Reference\nchanged\n")
    build_bundle(str(skill), str(tmp_path / "x.skill"))
    assert "changed" in (tmp_path / "x.aimpack.txt").read_text()
    assert os.path.samefile(tmp_path / "x.aimpack", tmp_path / "x.aimpack.txt")


def test_reflect_writes_missing_and_removes_extra(skill, tmp_path):
    _, b = build_bundle(str(skill), str(tmp_path / "x.skill"))
    plugin = tmp_path / "plugin"
    (plugin / "old" / "deep").mkdir(parents=True)
    (plugin / "old" / "deep" / "gone.md").write_text("stale\n")
    codes = reflect_plugin(b, str(plugin), check=True)
    assert sorted(d.subject for d in codes) == sorted(list(b.files) + ["old/deep/gone.md"])
    assert not (plugin / "SKILL.md").exists()
    assert reflect_plugin(b, str(plugin)) == []
    assert sorted(p.relative_to(plugin).as_posix() for p in plugin.rglob("*") if p.is_file()) == list(b.files)
    assert not (plugin / "old").exists() and (plugin / "logo.png").read_bytes() == (skill / "logo.png").read_bytes()
    assert reflect_plugin(b, str(plugin), check=True) == []
