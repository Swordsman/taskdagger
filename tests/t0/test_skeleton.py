"""k-skeleton: contract fixtures plus checks of the scaffold itself."""
import re
import sys

import pytest

import taskdagger

SEP = "/"
ABS_PATH = "|".join(re.escape(SEP + d + SEP) for d in ("home", "root", "Users")) + "|" + re.escape("~" + SEP)


def test_contract_fixtures(fixture_rows):
    rows = fixture_rows("k-skeleton")
    assert len(rows) == 2
    assert all(ok for _, ok, _ in rows), rows


def test_version():
    assert taskdagger.__version__ == "3.0.0"


def test_init_defines_only_version(root):
    text = (root / "src/taskdagger/__init__.py").read_text()
    names = re.findall(r"^(\w+)\s*=", text, re.M)
    assert names == ["__version__"]


def test_adapters_init_empty(root):
    assert (root / "tests/adapters/__init__.py").read_text() == ""


@pytest.mark.skipif(sys.version_info < (3, 11), reason="tomllib needs 3.11")
def test_pyproject_declarations(root):
    import tomllib
    p = tomllib.loads((root / "pyproject.toml").read_text())
    proj = p["project"]
    assert proj["name"] == "taskdagger"
    assert proj["dependencies"] == ["hy==1.3.1"]
    assert proj["optional-dependencies"]["test"] == ["pytest"]
    assert proj["scripts"]["taskdagger"] == "taskdagger.cli:main"
    assert p["tool"]["setuptools"]["package-dir"] == {"": "src"}
    assert "vocab/*.tdg" in p["tool"]["setuptools"]["package-data"]["taskdagger"]


def test_vocab_shipped(root):
    assert list((root / "src/taskdagger/vocab").glob("*.tdg"))


def test_skeleton_files_have_no_absolute_paths(root):
    files = ["pyproject.toml", "src/taskdagger/__init__.py", "tests/conftest.py",
             "tests/adapters/skeleton.hy", "tests/t0/test_skeleton.py"]
    for f in files:
        text = (root / f).read_text()
        assert not re.search(ABS_PATH, text), f
