"""c-commands-suite: fixtures (both runners) plus docs, conversion, scaffold, wash and AAR handlers."""
import io
import json
import os
import shutil

import pytest

from tests.adapters.cli import read_result
from taskdagger.bridge import load_json_forms
from taskdagger.reader import read_text
from taskdagger.writer import write_canonical

from taskdagger.cli import main
from taskdagger.fixtures import run_contract
from taskdagger.expand import load_expanded
from taskdagger.model import field

CIDS = [("f-suite-handlers", 2), ("f-s-render-docs", 3), ("f-s-package", 3), ("f-s-expand", 5), ("f-s-legacy-input", 5)]
CLOCK = {"TASKDAGGER_NOW": "2026-12-22T00:00:00Z", "TASKDAGGER_WASH_ID": "w1"}


@pytest.mark.parametrize("cid,n", CIDS)
def test_contract_fixtures(fixture_rows, cid, n):
    rows = fixture_rows(cid)
    passing = sum(ok for _, ok, _ in rows)
    assert len(rows) == n and passing == n, rows


@pytest.mark.parametrize("cid,n", CIDS)
def test_c_fixtures_runner_agrees(monkeypatch, root, cid, n):
    monkeypatch.chdir(root)
    m, _ = load_expanded("design")
    ev = run_contract(m, cid)
    assert len(ev) == n and sum(e.ok for e in ev) == n


@pytest.fixture
def suite(tmp_path, root, monkeypatch):
    dst = tmp_path / "mini"
    shutil.copytree(root / "tests/data/t5/mini", dst)
    monkeypatch.chdir(dst)  # commands run from the project directory; path arguments resolve there (dc-fix6-D S3)
    return str(dst)


def run(suite, *argv):
    out = io.StringIO()
    code = main(list(argv) + ["--suite", suite, "--sexp"], CLOCK, out)
    doc = read_result(out.getvalue())
    return code, [d["code"] for d in doc["diagnostics"]], doc["data"]


def test_render_check_writes_nothing(suite):
    code, codes, _ = run(suite, "render-docs", "--check")
    assert code == 1 and codes[0] == "CS003" and set(codes[1:]) == {"D001"}
    assert not os.path.exists(os.path.join(suite, "docs"))


def test_output_outside_root_is_cs002(suite):
    assert run(suite, "schema-export", "--out", "../x.tdg")[1] == ["CS002"]
    assert run(suite, "render-docs", "--out", "../d")[1] == ["CS002"]


def test_schema_export_to_file(suite):
    code, _, out = run(suite, "schema-export", "--out", "gen/schema.tdg")
    with open(os.path.join(suite, out), encoding="utf-8") as f:
        nodes = read_text(f.read())
    assert code == 0 and len(nodes) == 1 and "contract" in write_canonical(nodes[0])


def test_sexpr_round_trip(suite, root):
    shutil.copy(root / "tests/data/t5/legacy/dag.json", os.path.join(suite, "dag.json"))
    assert run(suite, "to-sexpr", "dag.json", "--out", "dag.tdg")[0] == 0
    code, _, out = run(suite, "from-sexpr", "dag.tdg", "--out", "back.json")
    forms, _ = load_json_forms(os.path.join(suite, out))
    assert code == 0 and [str(f[1]) for f in forms if "(task " in write_canonical(f)] == ["a", "b", "c"]
    assert run(suite, "to-sexpr", "nope.json")[1] == ["CS001"]


def test_scaffold_refuses_non_empty(suite, root):
    shutil.copy(root / "tests/data/t4/brief.tdg", os.path.join(suite, "brief.tdg"))
    assert run(suite, "scaffold", "brief.tdg", "new")[0] == 0
    assert run(suite, "scaffold", "brief.tdg", "new")[1] == ["CS004"]


def test_wash_start_load_prompt_collect(suite):
    code, _, rec = run(suite, "wash-start", "--phase", "worker", "--about", "the plan")
    assert code == 0 and rec["id"] == "w1-worker-1" and rec["slot"] == "preset" and rec["passes"] == 0
    assert run(suite, "wash-load", rec["id"])[2]["about"] == "the plan"
    code, _, prompt = run(suite, "wash-prompt", rec["id"])
    assert code == 0 and prompt.startswith("calm down") and "the plan" not in prompt
    assert run(suite, "wash-load", rec["id"])[2]["passes"] == 0
    with open(os.path.join(suite, "reply.txt"), "w", encoding="utf-8") as f:
        f.write("1. The plan names no owner for c-b.\n2. Chunk t0 has no exit check.\n")
    code, _, after = run(suite, "wash-collect", rec["id"], "reply.txt", "--tokens", "40")
    assert code == 0 and after["passes"] == 1 and after["items"] == 2 and after["tokens"] == 40 and after["closed"]
    assert run(suite, "wash-status")[2][0]["washer"] == "w1"


def test_wash_second_start_numbers_the_record(suite):
    run(suite, "wash-start", "--phase", "worker", "--about", "a")
    assert run(suite, "wash-start", "--phase", "worker", "--about", "b")[2]["id"] == "w1-worker-2"


def test_aar_scaffold_then_validate(suite):
    code, _, text = run(suite, "aar-scaffold", "milestone", "m1")
    with open(os.path.join(suite, "m1.tdg"), "w", encoding="utf-8") as f:
        f.write(text)
    assert run(suite, "aar-validate", "m1.tdg")[:2] == (1, ["E006"])
    with open(os.path.join(suite, "m1.tdg"), "w", encoding="utf-8") as f:
        f.write(text.replace("TODO", "m1-done"))
    assert run(suite, "aar-validate", "m1.tdg")[:2] == (0, [])


def test_aar_scaffold_file_lands_in_aar_dir_and_compile_reads_it(suite):
    code, _, rel = run(suite, "aar-scaffold", "milestone", "m1", "--file")
    assert code == 0 and rel.startswith("records/aar/cli/") and rel.endswith("-m1.tdg")
    assert run(suite, "aar-validate", rel)[1] == ["E006"]


def test_conversion_without_out_prints_raw_text(suite, root):
    shutil.copy(root / "tests/data/t5/legacy/dag.json", os.path.join(suite, "dag.json"))
    code, _, text = run(suite, "to-sexpr", "dag.json")
    assert code == 0 and text.startswith("(suite ")
    assert not os.path.exists(os.path.join(suite, "dag.tdg"))


def test_offline_cite_verify_and_manifest(suite):
    assert run(suite, "cite-verify", "--offline")[0] == 0
    assert run(suite, "manifest-check")[:2] == (0, [])
    assert run(suite, "suggest-chunks")[0] == 0


def test_from_sexpr_with_errors_writes_nothing(suite):
    with open(os.path.join(suite, "bad.tdg"), "w", encoding="utf-8") as f:
        f.write("(contract c-x :level function\n")
    code, codes, _ = run(suite, "from-sexpr", "bad.tdg", "--out", "bad.json")
    assert code == 1 and codes
    assert not os.path.exists(os.path.join(suite, "bad.json"))


def test_pack_to_stdout_then_unpack_round_trips(suite):
    code, _, text = run(suite, "pack")
    assert code == 0 and text.startswith("(taskdagger-pack :version 2 :root mini")
    with open(os.path.join(suite, "mini.tdgpack"), "w", encoding="utf-8") as f:
        f.write(text)
    code, _, files = run(suite, "unpack", "mini.tdgpack", "--out", "copy")
    # the member files, then the run records under records/ (dc-fix6-D, r6d-10)
    assert code == 0 and files[:3] == ["suite.tdg", "spec.tdg", "contracts.tdg"]
    assert files[3:] and all(f.startswith("records/") and f.endswith(".tdg") for f in files[3:])
    for rel in files:
        assert open(os.path.join(suite, "copy", rel)).read() == open(os.path.join(suite, rel)).read()
    assert run(suite, "unpack", "mini.tdgpack", "--out", "copy")[1] == ["CS006"]


def test_to_sexpr_out_is_a_loadable_suite_and_from_sexpr_reads_it(suite, root):
    # dc-fix6-D, r6d-3 and r6d-11: root file plus one member; init writes the project:NAME id; from-sexpr reads it
    shutil.copy(root / "tests/data/t5/legacy/dag.json", os.path.join(suite, "dag.json"))
    code, _, paths = run(suite, "to-sexpr", "dag.json", "--out", "conv/root.tdg")
    assert code == 0 and paths == ["conv/root.tdg", "conv/root-forms.tdg"]
    assert open(os.path.join(suite, "conv/root.tdg")).read().count("\n") == 1
    code, codes, back = run(suite, "from-sexpr", "conv/root.tdg")
    assert code == 0 and '"id":"a"' in back
    code, _, paths = run(suite, "to-sexpr", "dag.json", "--out", "conv2/suite.tdg")
    out = io.StringIO()
    os.chdir(os.path.join(suite, "conv2"))
    assert main(["init", "--sexp"], CLOCK, out) == 0, out.getvalue()


@pytest.mark.parametrize("maturity", ["frozen", "broken"])
def test_to_sexpr_moves_gate_maturity_into_the_freeze_record(suite, root, maturity):
    data = json.loads((root / "tests/data/t5/legacy/dag.json").read_text())
    data["contracts"][0]["contract_maturity"] = maturity
    with open(os.path.join(suite, "dag.json"), "w", encoding="utf-8") as f:
        json.dump(data, f)
    code, codes, _ = run(suite, "to-sexpr", "dag.json", "--out", "converted/suite.tdg")
    assert code == 0 and not [c for c in codes if c == "X009"]
    converted = os.path.join(suite, "converted")
    source = "".join(open(os.path.join(converted, p)).read() for p in ("suite.tdg", "suite-forms.tdg"))
    assert f":maturity {maturity}" not in source
    record = open(os.path.join(converted, ".taskdagger/freezes.tdg")).read()
    assert "(freeze c1 " in record and ":hash " in record and ":content " in record
    assert (':broken "migrated from legacy source"' in record) == (maturity == "broken")
    model, diagnostics = load_expanded(converted)
    assert not [d for d in diagnostics if d.severity == "error"]
    assert str(field(model.index["c1"], "maturity")) == maturity


def test_aar_compile_prints_forms(suite):
    os.makedirs(os.path.join(suite, "records/aar/cli"))
    with open(os.path.join(suite, "records/aar/cli/a.tdg"), "w", encoding="utf-8") as f:
        f.write('(aar-abandonment ab1 :subject c-x :generated-at "t" :harness "cli" :reason "r" :state-left "s" '
                ':findings (fd1)) (finding fd1 :text "x" :shape "y" :detector "TODO")\n')
    code, _, checks = run(suite, "aar-compile")
    assert code == 0 and checks == [{"files": [], "finding": "fd1", "pattern": "TODO", "severity": "warning"}]


def test_render_views_writes_then_checks_clean(tmp_path, root):
    suite = str(tmp_path / "v")
    shutil.copytree(root / "tests/data/t5/views", suite)
    code, _, paths = run(suite, "render-views")
    assert code == 0 and paths == ["FEATURES.md"] and "F-mini-01" in open(os.path.join(suite, "FEATURES.md")).read()
    assert run(suite, "render-views", "--check")[:2] == (0, [])


def run_bare(*argv):
    out = io.StringIO()
    code = main(list(argv) + ["--sexp"], CLOCK, out)
    doc = read_result(out.getvalue())
    return code, [d["code"] for d in doc["diagnostics"]], doc["data"]


def test_schema_check_reads_the_legacy_dict_through_the_bridge(root, monkeypatch):
    monkeypatch.chdir(root)
    code, codes, data = run_bare("schema-check", "--dag", "tests/data/t4/sift-dag.json")
    assert code == 0 and "CL006" not in codes
    assert data["tasks"] == 41 and data["conflicts"] == 0 and list(data["contract-ready"]) == [0, 32]
    mapped = list(data["mapped"])
    assert mapped[0::2] == sorted(mapped[0::2]) and all(isinstance(n, int) for n in mapped[1::2])


def test_migrate_reads_the_tdag_through_the_bridge(root, monkeypatch, tmp_path):
    monkeypatch.chdir(root)
    code, codes, data = run_bare("migrate", str(root / "tests/data/t4/tdag-sample.json"), "--suite", str(tmp_path))
    assert code == 0 and not codes
    assert "(contract edge:a:b" in data or '(contract "edge:a:b"' in data


def test_migrate_refuses_a_non_object(root, monkeypatch, tmp_path):
    monkeypatch.chdir(root)
    code, codes, _ = run_bare("migrate", os.path.join(str(root), "tests/data/t4/array.json"), "--suite", str(tmp_path))
    assert code == 1 and codes


def _expand_run(suite, *argv):
    from taskdagger.cli import main
    import io
    out = io.StringIO()
    code = main(list(argv) + ["--suite", str(suite), "--sexp"], {}, out, io.StringIO())
    return code, out.getvalue()


def test_expand_refuses_source_under_the_expansion_dir(tmp_path, root):
    import shutil
    dst = tmp_path / "s"
    shutil.copytree(root / "tests/data/t5/mini", dst)
    (dst / "expanded" / "extra.tdg").write_text('(why w-x :term x :text "y" :by inferred)\n')
    text = (dst / "suite.tdg").read_text().replace('"contracts.tdg")', '"contracts.tdg" "expanded/extra.tdg")', 1)
    (dst / "suite.tdg").write_text(text)
    before = (dst / "expanded" / "contracts.tdg").read_text()
    code, out = _expand_run(dst, "expand")
    assert code == 1 and '"L604"' in out and (dst / "expanded" / "extra.tdg").exists()
    assert (dst / "expanded" / "contracts.tdg").read_text() == before


def test_expand_removes_strays_and_writes_outputs(tmp_path, root):
    import shutil
    dst = tmp_path / "s"
    shutil.copytree(root / "tests/data/t5/unexpanded", dst)
    (dst / "expanded").mkdir()
    (dst / "expanded" / "old.tdg").write_text("stale\n")
    code, out = _expand_run(dst, "expand")
    assert code == 0 and '"expanded/old.tdg"' in out and not (dst / "expanded" / "old.tdg").exists()
    assert (dst / "expanded" / "contracts.tdg").exists()
    assert _expand_run(dst, "expand", "--check")[0] == 0


def test_expand_output_may_not_climb_past_the_package_root(tmp_path):
    from taskdagger.commands import suite
    from taskdagger.commands.common import Ctx
    ctx = Ctx(str(tmp_path / "pkg" / "design"), None, (), False, {})
    assert suite.package_path(ctx, "../skill/x.md").endswith("pkg/skill/x.md")
    with pytest.raises(ValueError):
        suite.package_path(ctx, "../../x.md")
