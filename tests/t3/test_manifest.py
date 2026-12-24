"""c-manifest: fixtures (both runners) plus loading, merging and validation edge cases."""
import pytest

from taskdagger.fixtures import run_contract
from taskdagger.expand import load_expanded
from taskdagger.manifest import (defaults, get_setting, human_gates, load_manifest, merge_layers,
                                 task_settings, validate_manifest)

CIDS = [("f-defaults", 2), ("f-get-setting", 2), ("f-records-path", 5), ("f-merge-layers", 3), ("f-load-manifest", 6),
        ("f-validate-manifest", 7), ("f-task-settings", 3), ("f-human-gates", 3), ("f-check-file-index", 3)]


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


def write(tmp_path, name, text):
    d = tmp_path / ".taskdagger" / "manifests"
    d.mkdir(parents=True, exist_ok=True)
    (d / name).write_text(text)


def test_defaults_are_fresh_and_valid():
    a = defaults()
    a["retry"]["max"] = 99
    assert defaults()["retry"]["max"] == 3 and validate_manifest(defaults()) == []


def test_missing_taskdagger_dir_gives_defaults(tmp_path):
    m, d = load_manifest(str(tmp_path))
    assert m == defaults() and d == []


def test_full_layer_converts_sections(tmp_path):
    write(tmp_path, "base.tdg", '(manifest base :kind base :readiness hybrid '
          ':enforcement (enforcement :mode enforced :per-contract ((contract-mode c-x :mode spec-only))) '
          ':drone (drone :default-provider ds :providers ((provider ds :endpoint "e" :model "m" :max-rounds 4))) '
          ':human-gates ((human-gate "deploy-*" :approvers ("ops"))) '
          ':task-overrides ((task-override "t-*" :drone true)) '
          ':wash (wash :slot (program "pkg.mod:washer") :options (:required-empty-passes 3)) '
          ':log (log :sink (program "pkg.log:sink")) '
          ':health-checks ((health-check api :entry "pkg.h:up")) '
          ':notify (notify :on (gate done)))')
    m, d = load_manifest(str(tmp_path))
    assert d == []
    assert get_setting(m, "readiness") == "hybrid"
    assert get_setting(m, "enforcement.per-contract") == {"c-x": "spec-only"}
    assert get_setting(m, "drone.providers")["ds"]["max-rounds"] == 4
    assert get_setting(m, "wash.slot") == ["program", "pkg.mod:washer"]
    assert get_setting(m, "wash.options") == {"required-empty-passes": 3}
    assert get_setting(m, "log.sink") == ["program", "pkg.log:sink"]
    assert get_setting(m, "health-checks") == {"api": {"entry": "pkg.h:up", "before": "dispatch", "on-fail": "halt"}}
    assert get_setting(m, "notify.on") == ["gate", "done"] and get_setting(m, "notify.sink") == "none"
    assert get_setting(m, "drone.providers")["ds"]["requests-per-minute"] == 0
    assert human_gates(m, ["deploy-a", "b"]) == ["deploy-a"]
    s = task_settings(m, "t-1")
    assert s["drone"] is True and s["drone-max-rounds"] == 4 and s["mode"] == "enforced"
    assert task_settings(m, "c-x")["mode"] == "spec-only"


def test_vocab_and_read_errors_become_diagnostics(tmp_path):
    write(tmp_path, "a.tdg", "(manifest a :kind base :retry (retry :max \"x\"))")
    write(tmp_path, "b.tdg", "(manifest b")
    m, d = load_manifest(str(tmp_path))
    codes = sorted(x.code for x in d)
    assert codes[0].startswith("R") and codes[1].startswith("V") and get_setting(m, "retry.max") == 3


def test_duplicate_name_and_profile_without_selection(tmp_path):
    write(tmp_path, "a.tdg", "(manifest p :kind profile :retry (retry :max 0))")
    write(tmp_path, "b.tdg", "(manifest p :kind profile)")
    m, d = load_manifest(str(tmp_path))
    assert [x.code for x in d] == ["N005"] and get_setting(m, "retry.max") == 3


def test_manifest_tdg_read_before_manifests_dir(tmp_path):
    (tmp_path / ".taskdagger").mkdir()
    (tmp_path / ".taskdagger" / "manifest.tdg").write_text("(manifest base :kind base :retry (retry :max 4))")
    write(tmp_path, "x.tdg", "(manifest x :kind profile :retry (retry :max 6))")
    assert get_setting(load_manifest(str(tmp_path))[0], "retry.max") == 4
    assert get_setting(load_manifest(str(tmp_path), "x")[0], "retry.max") == 6


def test_merge_does_not_mutate_inputs():
    a, b = {"x": {"y": [1]}}, {"x": {"z": 2}}
    out = merge_layers([a, b])
    out["x"]["y"].append(9)
    assert a == {"x": {"y": [1]}} and b == {"x": {"z": 2}}


def test_validate_ranges_and_override_provider():
    m = merge_layers([defaults(), {"quality": {"threshold": 101}, "retry": {"max": -1},
                                   "task-overrides": [{"pattern": "a", "settings": {"drone-provider": "q"}}]}])
    got = sorted((x.code, x.subject) for x in validate_manifest(m))
    assert got == [("N003", "quality threshold"), ("N003", "retry max"), ("N007", "task-overrides[0] q")]


def test_get_setting_unknown_and_cli_task_settings():
    with pytest.raises(KeyError):
        get_setting(defaults(), "retry.max.deeper")
    assert task_settings(defaults(), "a", {"retry-max": 9})["retry-max"] == 9


def test_redo_section_defaults():
    from taskdagger.manifest import defaults
    d = defaults()
    assert get_setting(d, "wash.slot") == ["preset", "v2-wash"] and get_setting(d, "wash.options") == []
    assert get_setting(d, "log.sink") == "records" and get_setting(d, "secrets.resolve") == "env"
    assert get_setting(d, "notify.on") == ["gate", "stuck", "failed"] and get_setting(d, "health-checks") == {}
    assert "closure-count" not in d["wash"]


def test_bad_entries_and_unimportable_secret_resolver():
    from taskdagger.manifest import defaults, merge_layers, validate_manifest
    m = merge_layers([defaults(), {"health-checks": {"db": {"entry": "nocolon"}},
                                   "log": {"sink": ["program", "bad"]},
                                   "secrets": {"resolve": ["program", "no_such_mod_xyz:f"]},
                                   "drone": {"default-provider": "ds",
                                             "providers": {"ds": {"endpoint": "e", "model": "m", "key": "DS"}}}}])
    got = sorted((d.code, d.subject) for d in validate_manifest(m))
    assert got == [("N011", "db"), ("N011", "log"), ("N012", "ds")]


def test_importable_secret_resolver_is_clean():
    from taskdagger.manifest import defaults, merge_layers, validate_manifest
    m = merge_layers([defaults(), {"secrets": {"resolve": ["program", "os.path:join"]},
                                   "drone": {"default-provider": "ds",
                                             "providers": {"ds": {"endpoint": "e", "model": "m", "key": "DS"}}}}])
    assert validate_manifest(m) == []


def test_manifest_read_from_root_records_dir(tmp_path):
    (tmp_path / "suite.tdg").write_text('(suite s :title "t" :version "1" :status draft :records (records :dir "rec"))')
    (tmp_path / "rec").mkdir()
    (tmp_path / "rec" / "manifest.tdg").write_text("(manifest base :kind base :retry (retry :max 6))")
    m, d = load_manifest(str(tmp_path))
    assert get_setting(m, "retry.max") == 6
