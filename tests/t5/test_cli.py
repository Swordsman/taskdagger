"""c-cli: fixtures (both runners) plus dispatch table, global options, output and entry points."""
import io
import os
import subprocess
import sys

import pytest

from tests.adapters.cli import read_result

import taskdagger.cli as cli
from taskdagger.expand import load_expanded
from taskdagger.diag import Diagnostic
from taskdagger.fixtures import run_contract
from taskdagger.loader import load_suite

CIDS = [("f-main", 6), ("f-make-ctx", 7), ("f-archive-paths", 3), ("f-emit", 3)]
MINI = "tests/data/t5/mini"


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


@pytest.fixture(autouse=True)
def at_root(monkeypatch, root):
    monkeypatch.chdir(root)


def run(argv, env=None):
    out = io.StringIO()
    return cli.main(argv, env or {}, out), out.getvalue()


def test_commands_table_is_union_of_handlers():
    from taskdagger.commands import contract, exec as ex, query, suite
    names = [n for m in (query, contract, ex, suite) for n in m.HANDLERS]
    assert len(names) == len(set(names)) == len(cli.COMMANDS)
    assert all(cli.COMMANDS[n] is m.HANDLERS[n] for m in (query, contract, ex, suite) for n in m.HANDLERS)


def test_duplicate_handler_name_is_cl009():
    with pytest.raises(cli.CliError) as ei:
        cli.merge_handlers([{"a": 1}, {"a": 2}])
    assert ei.value.code == "CL009"


def test_global_options_before_or_after_command():
    a = run(["--sexp", "--suite", MINI, "ready"])
    b = run(["ready", "--suite", MINI, "--sexp"])
    assert a == b and read_result(a[1])["data"] == ["c-a"]


def test_argparse_usage_error_is_cl007_exit_2():
    code, text = run(["task", "--sexp", "--suite", MINI])
    doc = read_result(text)
    assert code == 2 and doc["diagnostics"][0]["code"] == "CL007" and doc["data"] is None


def test_suite_with_dag_is_cl004():
    code, text = run(["status", "--sexp", "--suite", MINI, "--dag", "tests/data/t5/legacy/dag.json"])
    assert code == 1 and read_result(text)["diagnostics"][0]["code"] == "CL004"


def test_legacy_dag_from_env():
    code, text = run(["ready", "--sexp"], {"TASKDAGGER_FILE": "tests/data/t5/legacy/dag.json"})
    assert code == 0 and read_result(text)["data"] == ["a"]


def test_root_found_from_the_project_directory(tmp_path, monkeypatch):
    # dc-fix6-D S3: ./design/suite.tdg first, else ./suite.tdg; a legacy DAG gets its own run root beside it
    monkeypatch.chdir(tmp_path)
    assert cli.find_root() == "."
    (tmp_path / "design").mkdir()
    (tmp_path / "design/suite.tdg").write_text("(suite s :title \"t\" :version \"1\" :status draft)\n")
    assert cli.find_root() == "design"
    assert cli.legacy_root("x/dag.json") == os.path.join("x", "dag-progress")


def test_coded_library_error_keeps_its_code(monkeypatch):
    # dc-fix6-D, r6d-17: an exception carrying a diagnostic code is that diagnostic, not CL006
    class Refused(ValueError):
        code = "Y002"
    def boom(args, ctx):
        raise Refused("Y002: wash record is closed")
    monkeypatch.setitem(cli.COMMANDS, "status", boom)
    code, text = run(["status", "--sexp", "--suite", MINI])
    d = read_result(text)["diagnostics"][0]
    assert code == 1 and d["code"] == "Y002" and d["subject"] == "status"


def test_handler_exception_is_cl006(monkeypatch):
    def boom(args, ctx):
        raise RuntimeError("bad")
    monkeypatch.setitem(cli.COMMANDS, "status", boom)
    code, text = run(["status", "--sexp", "--suite", MINI])
    d = read_result(text)["diagnostics"][0]
    assert code == 1 and d["code"] == "CL006" and "RuntimeError" in d["message"]


def test_archive_warning_cl005(tmp_path):
    f = tmp_path / "file"
    f.write_text("x")
    ns = cli.global_parser().parse_args(["--archive", str(f), "--suite", MINI])
    ctx, diags = cli.make_ctx(ns, {})
    assert [(d.code, d.severity) for d in diags] == [("CL005", "warning")]
    assert ctx.archives[0] == str(f)


def test_text_output_sorts_diagnostics():
    out = io.StringIO()
    r = cli.Result(0, "hello", (Diagnostic("L2", "warning", "b"), Diagnostic("L1", "error", "a")))
    assert cli.emit(r, False, None, out) == 1
    assert out.getvalue().splitlines()[0] == "hello"


def test_help_goes_to_injected_stdout():
    code, text = run(["--help"])
    assert code == 0 and "COMMAND" in text


def test_entry_points(root):
    for argv in ([sys.executable, "-m", "taskdagger", "ready", "--suite", MINI, "--sexp"],
                 [sys.executable, "scripts/taskdagger-cli.py", "ready", "--suite", MINI, "--sexp"]):
        r = subprocess.run(argv, capture_output=True, text=True, cwd=root)
        assert r.returncode == 0 and read_result(r.stdout)["data"] == ["c-a"], r.stderr


def test_sexp_output_is_one_result_form():
    code, text = run(["ready", "--sexp", "--suite", MINI])
    assert code == 0 and text == '(result :data ("c-a") :diagnostics () :exit 0)\n'


def test_text_output_of_records_is_an_s_expression():
    out = io.StringIO()
    cli.emit(cli.Result(0, {"b": 1, "a": ["x"]}, ()), False, None, out, io.StringIO())
    assert out.getvalue() == '(:a ("x") :b 1)\n'


def test_generators_follow_the_roots_outputs_rows(tmp_path):
    import shutil
    from taskdagger.expand import collect_macros, expand_tree, load_expanded
    suite = tmp_path / "s"
    shutil.copytree(MINI, suite)
    text = (suite / "suite.tdg").read_text()
    (suite / "suite.tdg").write_text(text.replace(
        ':contains ("spec.tdg" "contracts.tdg")',
        ':contains ("spec.tdg" "contracts.tdg")\n  :outputs ((output stubs :path "records/stubs" :generator c-stubs :check "L601"))'))
    model, _ = load_suite(str(suite))
    assert sorted(cli.stubs_generator(model)) == [f"records/stubs/{c}.py" for c in ("c-a", "c-b", "c-c", "c-d")]
    assert cli.work_orders_generator(model) == {} and cli.views_generator(model) == {}
    outs = expand_tree(model, collect_macros(model)[0], cli.GENERATORS).outputs
    assert "records/stubs/c-a.py" in outs and "expanded/contracts.tdg" in outs


def test_lint_runs_the_expansion_check(tmp_path):
    import shutil
    suite = tmp_path / "s"
    shutil.copytree(MINI, suite)
    exp = suite / "expanded" / "contracts.tdg"
    exp.write_text(exp.read_text() + ";; edited\n")
    code, text = run(["lint", "--sexp", "--suite", str(suite)])
    assert code == 1 and [d["code"] for d in read_result(text)["diagnostics"]] == ["L601"]


def test_effects_cover_the_base_effect_names():
    from taskdagger.base import EFFECT_NAMES
    assert set(cli.EFFECTS) == set(EFFECT_NAMES)


def test_console_script_imports_project_fixture_modules(tmp_path):
    """The installed console script, run from a project, imports that project's fixture entry module (dc-reneg-build6)."""
    import os
    from pathlib import Path
    script = Path(sys.executable).with_name("taskdagger")
    assert script.exists(), script
    (tmp_path / "design").mkdir()
    (tmp_path / "tests" / "adapters").mkdir(parents=True)
    for p in ("tests/__init__.py", "tests/adapters/__init__.py"):
        (tmp_path / p).write_text("")
    (tmp_path / "tests/adapters/tinyfix.py").write_text("def add2(a, b):\n    return a + b\n")
    (tmp_path / "design/suite.tdg").write_text('(suite p :title "p" :version "1" :status draft :contains ("c.tdg"))\n')
    (tmp_path / "design/c.tdg").write_text(
        '(contract c-p :level project :maturity provisional :hierarchy (contains c-m) :ordering (sequence c-m))\n'
        '(contract c-m :level module :maturity provisional :hierarchy (contains f-a) :ordering (sequence f-a))\n'
        '(contract f-a :level function :maturity provisional\n'
        '  :interface (interface :signature "add2(a, b) -> int" :entry "tests.adapters.tinyfix:add2")\n'
        '  :fixtures ((fixture "sum" :input (:a 1 :b 2) :expected-output 3))\n'
        '  :task (task :kind build :test-path "tests/test_f_a.py" :artifacts ("src/f_a.py")))\n')
    env = {k: v for k, v in os.environ.items() if k not in ("PYTHONPATH",)}
    r = subprocess.run([str(script), "--suite", "design", "contract-validate", "f-a", "--sexp"],
                       cwd=tmp_path, capture_output=True, text=True, env=env)
    assert r.returncode == 0 and ':ok true' in r.stdout, r.stdout + r.stderr
