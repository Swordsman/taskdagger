"""c-commands-common: fixtures (both runners) plus the shared handler helpers."""
import ast
import os

import pytest

from taskdagger.commands import common
from taskdagger.fixtures import run_contract
from taskdagger.expand import load_expanded

CIDS = [("f-check-env", 3), ("f-now-of", 2), ("f-load-model", 2)]
CMD_DIR = "src/taskdagger/commands"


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


def ctx(root, env=None):
    return common.Ctx(str(root), None, (), False, env or {})


def test_now_of_real_clock_shape():
    s = common.now_of({})
    assert len(s) == 20 and s.endswith("Z") and s[10] == "T"


def test_check_env_tuple_and_dict_identity():
    d = {"A": "1"}
    assert common.check_env(()) == {} and common.check_env(d) is d
    with pytest.raises(TypeError):
        common.check_env(["x"])


def test_write_in_root_writes_and_refuses_escape(tmp_path):
    c = ctx(tmp_path)
    p = common.write_in_root(c, "a/b.txt", "hi")
    assert open(p).read() == "hi" and p.startswith(str(tmp_path))
    with pytest.raises(ValueError):
        common.write_in_root(c, "../out.txt", "x")
    assert not (tmp_path.parent / "out.txt").exists()


def test_arg_path_and_write_arg_resolve_against_the_working_dir(tmp_path, monkeypatch):
    # dc-fix6-D S3: path arguments resolve against the working directory, never the suite root
    (tmp_path / "design").mkdir()
    monkeypatch.chdir(tmp_path)
    c = ctx(tmp_path / "design")
    assert common.arg_path("x") == os.path.join(str(tmp_path), "x")
    assert common.arg_path("/abs") == "/abs"
    assert common.write_arg(c, "out/w.md", "x") == str(tmp_path / "out/w.md")
    assert (tmp_path / "out/w.md").read_text() == "x"
    with pytest.raises(ValueError):
        common.write_arg(c, "../escape.md", "x")
    assert not (tmp_path.parent / "escape.md").exists()


def test_results():
    r = common.fail("X1", "bad", "s")
    assert r.exit == 1 and r.diagnostics[0].code == "X1" and r.diagnostics[0].subject == "s"
    assert common.ok([1]).exit == 0 and common.result(2, None, []).diagnostics == ()


def test_no_command_module_imports_cli(root):
    for name in os.listdir(os.path.join(root, CMD_DIR)):
        if name.endswith(".hy"):
            text = open(os.path.join(root, CMD_DIR, name)).read()
            assert "taskdagger.cli" not in text and "(cli)" not in text, name


def test_ctx_output_flag_is_as_sexp():
    assert [f for f in common.Ctx.__dataclass_fields__] == ["root", "dag", "archives", "as_sexp", "env"]


def test_load_model_reads_the_suite_from_its_root(root):
    m, diags = common.load_model(ctx(os.path.join(root, "tests/data/t5/mini")))
    assert [d for d in diags if d.severity == "error"] == []
    assert m.files == ("suite.tdg", "spec.tdg", "contracts.tdg") and "c-a" in m.index


def test_load_model_missing_root_raises(tmp_path):
    with pytest.raises(FileNotFoundError):
        common.load_model(ctx(tmp_path / "absent"))


def test_sexp_text_of_records_and_diagnostics():
    from taskdagger.diag import Diagnostic
    d = Diagnostic("X1", "error", "m", subject="s")
    assert common.sexp_text([d]) == '((:code "X1" :message "m" :severity "error" :subject "s"))'
    assert common.sexp_text({"b": {1, 2}, "a": (None, True)}) == "(:a (nil true) :b (1 2))"


def test_no_json_in_rebuilt_modules(root):
    for rel in ("src/taskdagger/cli.hy", "src/taskdagger/commands/common.hy", "src/taskdagger/commands/suite.hy",
                "src/taskdagger/commands/exec.hy", "src/taskdagger/commands/contract.hy",
                "src/taskdagger/commands/query.hy", "src/taskdagger/multiedit.py"):
        text = open(os.path.join(root, rel), encoding="utf-8").read()
        assert "import json" not in text and "json.load" not in text and "json.dump" not in text, rel


def test_load_model_sees_contracts_written_as_macro_calls(root):
    m, diags = common.load_model(ctx(root / "tests/data/t1/macro-contracts"))
    assert diags == [] and {"f-a", "f-b", "c-m", "mc-p"} <= set(m.index)


def test_maturity_moves_write_the_record_never_source(tmp_path, root):
    # dc-fix6-A (S1): maturity lives in the freeze record, so breaking a contract written as a project macro call
    # marks its record entry broken, leaves every source file as it was, and the expansion stamps it broken.
    import io
    import shutil
    from taskdagger.cli import main
    from taskdagger.expand import load_expanded, content_digest
    from taskdagger.store import load_ledger, record_freeze
    dst = tmp_path / "s"
    shutil.copytree(root / "tests/data/t1/macro-contracts", dst)
    before = {p.name: p.read_text() for p in dst.glob("*.tdg")}
    m, _ = common.load_model(ctx(dst))
    f = m.index["f-a"]
    record_freeze(str(dst), "f-a", common.current_hash(m, f), "test", "2026-12-24T00:00:00Z", content_digest(f.node))
    from taskdagger.model import field
    assert str(field(load_expanded(str(dst))[0].index["f-a"], "maturity")) == "frozen"
    out = io.StringIO()
    assert main(["break-contract", "f-a", "fixture wrong", "--suite", str(dst)], {}, out, io.StringIO()) == 0, out.getvalue()
    assert {p.name: p.read_text() for p in dst.glob("*.tdg")} == before
    assert load_ledger(str(dst))["f-a"]["broken"] == "fixture wrong"
    xm, _ = load_expanded(str(dst))
    assert str(field(xm.index["f-a"], "maturity")) == "broken"


def test_read_legacy_names_the_file_and_reason(root):
    from taskdagger import bridge
    with pytest.raises(common.LegacyInputError) as err:
        common.read_legacy(bridge.read_json, str(root / "tests/data/t4/array.json"), "array.json")
    e = err.value
    assert e.code == "CS007" and e.path == "array.json" and "B010" in e.reason and str(e).startswith("legacy input unusable: array.json: ")


def test_read_legacy_passes_other_errors_through(root):
    from taskdagger import bridge
    with pytest.raises(FileNotFoundError):
        common.read_legacy(bridge.read_json, str(root / "tests/data/t5/legacy/none.json"))
