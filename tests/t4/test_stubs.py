"""c-stubs: fixtures (both runners) plus Python/Hy stub behaviour and overwrite policies."""
import shutil

import hy
import pytest

from taskdagger.fixtures import run_contract
from taskdagger.loader import load_suite
from taskdagger.expand import load_expanded
from taskdagger.manifest import defaults
from taskdagger.stubs import StubError, generate_stub, write_stub

CIDS = [("f-generate-stub", 6), ("f-write-stub", 3)]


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
def model(root):
    m, diags = load_suite(str(root / "tests/data/t4/stub-suite"))
    assert diags == []
    return m


def test_python_stub_shape_and_missing_keys(model):
    text = generate_stub(model, "f-add")
    assert text.startswith("# taskdagger stub for f-add signature-hash ")
    ns = {}
    exec(text, ns)
    add = ns["add"]
    assert add(a=1, b=2) == 3 and add(a=0) == 0
    with pytest.raises(NotImplementedError, match="f-add"):
        add(a="x", b=1)  # error fixtures are not reproduced
    with pytest.raises(TypeError):
        add(1, 2)


def test_hy_stub_reads_and_runs(model):
    text = generate_stub(model, "f-add", "hy")
    assert "(import" not in text  # self-contained
    ns = {}
    hy.eval(hy.read_many(text), ns)
    assert ns["add"](a=1, b=2) == 3
    with pytest.raises(NotImplementedError):
        ns["add"](a=9)
    with pytest.raises(TypeError):
        ns["add"](1, 2)  # keyword-only


def test_no_output_fixture(model):
    with pytest.raises(StubError) as e:
        generate_stub(model, "f-err-only")
    assert e.value.code == "K003"


def test_overwrite_policies(tmp_path, model):
    m = defaults()
    m["stubs"]["output-path"] = "gen"
    assert write_stub(str(tmp_path), model, "f-add", "hy", m) == "gen/f-add.hy"
    path = tmp_path / "gen" / "f-add.hy"
    path.write_text(";; taskdagger stub for f-add signature-hash 0000000000000000\n")
    assert write_stub(str(tmp_path), model, "f-add", "hy", m) == "gen/f-add.hy"  # hash changed
    m["stubs"]["overwrite"] = "never"
    path.write_text("old")
    assert write_stub(str(tmp_path), model, "f-add", "hy", m) is None and path.read_text() == "old"
    m["stubs"]["overwrite"] = "always"
    assert write_stub(str(tmp_path), model, "f-add", "hy", m) == "gen/f-add.hy" and path.read_text() != "old"
