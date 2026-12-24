"""c-archive: fixtures (both runners) plus idempotent save, stale index and replay edge cases."""
import os

import pytest

from taskdagger.archive import (ArchiveError, archive_info, archive_lookup, archive_save, current_index,
                                default_archive, verify_hashes)
from taskdagger.fixtures import Evidence, run_contract
from taskdagger.loader import load_suite, load_texts
from taskdagger.expand import load_expanded

CIDS = [("f-archive-save", 6), ("f-archive-lookup", 6), ("f-archive-list", 2), ("f-archive-info", 2),
        ("f-archive-reindex", 2), ("f-verify-hashes", 4), ("f-replay-report", 2),
        ("f-archive-fulfill", 6), ("f-archive-adoptions", 4), ("f-record-adoption", 2)]
AT = "2026-01-01T00:00:00Z"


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
def calc(root):
    return load_suite(str(root / "tests/data/t3/archive/suite"))[0]


def ok(cid):
    return [Evidence(cid, "fx", True, "", None, AT)]


def test_save_twice_keeps_first_entry(tmp_path, calc):
    a = str(tmp_path / "arch")
    s1 = archive_save(a, calc, "f-add", ok("f-add"), ["cv-a"], "wo1", "src/add.hy", now=AT)
    s2 = archive_save(a, calc, "f-add", ok("f-add"), ["cv-b"], "wo2", "x", now="2027-01-01T00:00:00Z")
    info = archive_info(a, s1)
    assert s1 == s2 and len(s1) == 16 and info["saved-at"] == AT
    assert info["conventions"] == [["cv-a", "Indexes are 0-based."]]
    assert (tmp_path / "arch" / s1 / "implementation_ref").read_text() == "src/add.hy\n"


def test_evidence_for_other_contract_does_not_count(tmp_path, calc):
    with pytest.raises(ArchiveError) as e:
        archive_save(str(tmp_path), calc, "f-add", ok("f-sub"))
    assert e.value.code == "A001"


def test_stale_index_is_rebuilt_on_lookup(tmp_path, calc):
    a = str(tmp_path)
    s = archive_save(a, calc, "f-add", ok("f-add"), now=AT)
    (tmp_path / "index.tdg").write_text("")
    assert archive_lookup(a, calc, "f-add").verdict == "hit" and s in current_index(a)
    text = (tmp_path / "index.tdg").read_text()
    assert text.startswith(f'(index-entry "{s}" :hash ') and ':id "f-add"' in text


def test_lookup_without_archive_is_miss_and_default_path(tmp_path, calc):
    assert archive_lookup(str(tmp_path / "none"), calc, "f-add").verdict == "miss"
    assert default_archive("r") == os.path.join("r", ".taskdagger", "contract-archive")
    (tmp_path / "suite.tdg").write_text('(suite s :title "t" :version "1" :status draft :records (records :dir "rec"))')
    assert default_archive(str(tmp_path)) == os.path.join(str(tmp_path), "rec", "contract-archive")


def test_unreadable_tdg_is_a011(tmp_path, calc):
    a = str(tmp_path)
    s = archive_save(a, calc, "f-sub", ok("f-sub"), now=AT)
    (tmp_path / s / "contract.tdg").write_text("(contract")
    assert [(d.code, d.subject) for d in verify_hashes(a)] == [("A011", "f-sub")]


def test_entry_written_atomically_and_temp_dirs_ignored(tmp_path, monkeypatch):
    # dc-reneg-review (REVIEW-r2-6): a failed write leaves no entry dir; leftover temp dirs are not entries
    import taskdagger.archive as ar
    import tests.adapters.archive as aa
    m = aa.model()
    arc = tmp_path / "arc"
    arc.mkdir()
    (arc / ".tmp-stale").mkdir()

    def boom(*a, **k):
        raise OSError("disk full")
    monkeypatch.setattr(ar, "write_entry_files", boom)
    with pytest.raises(OSError):
        ar.archive_save(str(arc), m, "f-add", aa.make_evidence("f-add", [True]), now=aa.AT)
    assert ar.entry_dirs(str(arc)) == [] and [p.name for p in arc.iterdir() if p.name != "index.tdg"] == [".tmp-stale"]
    monkeypatch.undo()
    short = ar.archive_save(str(arc), m, "f-add", aa.make_evidence("f-add", [True]), now=aa.AT)
    assert ar.entry_dirs(str(arc)) == [short] and list(ar.current_index(str(arc))) == [short]


def test_entry_and_evidence_are_sexpr(tmp_path, calc):
    s = archive_save(str(tmp_path), calc, "f-add", ok("f-add"), conventions=(), now=AT)
    entry = (tmp_path / s / "entry.tdg").read_text()
    ev = (tmp_path / s / "evidence.tdg").read_text()
    assert entry.startswith("(archive-entry f-add :conventions () :executor-authored false :hash ")
    assert ev.startswith("(Evidence ") and "{" not in entry + ev
    assert archive_info(str(tmp_path), s)["id"] == "f-add"


ARCHIVE_CANDIDATE = "tests.adapters.fixtures:add2"
ARCHIVE_HEADER = '(suite s :title "archive fulfillment" :version "1" :status draft)\n'


def fulfillment_model(contract_id, expected=3, fixture_file=False):
    fixtures = '((fixture-file "request-tests.tdg"))' if fixture_file else (
        f'((fixture "adds" :input (:a 1 :b 2) :expected-output {expected}))')
    text = (ARCHIVE_HEADER
            + f'(contract {contract_id} :level function :maturity provisional '
            + f':interface (interface :description "Request {contract_id}" '
            + ':signature "add(a: int, b: int) -> int" :side-effects (none) '
            + ':entry "worker.generated:fulfill") '
            + f':fixtures {fixtures})')
    model, diagnostics = load_texts({"suite.tdg": text})
    assert not diagnostics, diagnostics
    return model


class ArchiveWorker:
    def __init__(self, on_call=None):
        self.calls = 0
        self.on_call = on_call

    def __call__(self, contract_id):
        self.calls += 1
        if self.on_call:
            self.on_call()
        return ARCHIVE_CANDIDATE


def test_archive_fulfill_builds_adopts_and_reuses_without_worker(tmp_path):
    import taskdagger.archive as ar

    archive = str(tmp_path / "archive")
    original_worker = ArchiveWorker()
    original = ar.archive_fulfill(
        archive, fulfillment_model("c-original"), "c-original", original_worker, now=AT)
    assert original.status == "built-tested" and original_worker.calls == 1

    adopted_worker = ArchiveWorker()
    adopted = ar.archive_fulfill(
        archive, fulfillment_model("c-new"), "c-new", adopted_worker, now=AT)
    assert adopted.status == "reused-tested" and adopted_worker.calls == 0
    assert adopted.source_short == original.short_hash
    assert ar.archive_info(archive, adopted.short_hash)["id"] == "c-original"

    adoptions = ar.archive_adoptions(archive, "c-new")
    assert len(adoptions) == 1
    adoption = adoptions[0]
    assert adoption["fulfillment"] == original.short_hash
    assert adoption["candidate"] == ARCHIVE_CANDIDATE
    assert all(e["contract"] == "c-new" and e["ok"] for e in adoption["evidence"])

    for contract_id in ("c-new", "c-original"):
        worker = ArchiveWorker()
        result = ar.archive_fulfill(
            archive, fulfillment_model(contract_id), contract_id, worker, now=AT)
        assert result.status == "reused-exact" and worker.calls == 0


def test_archive_fulfill_rejects_stricter_tests_without_archiving(tmp_path):
    import taskdagger.archive as ar

    archive = str(tmp_path / "archive")
    ar.archive_fulfill(
        archive, fulfillment_model("c-original"), "c-original", ArchiveWorker(), now=AT)
    worker = ArchiveWorker()
    result = ar.archive_fulfill(
        archive, fulfillment_model("c-strict", expected=4), "c-strict", worker, now=AT)
    assert result.status == "failed" and worker.calls == 1
    assert result.evidence and all(not e.ok for e in result.evidence)
    assert len(ar.archive_list(archive)) == 1
    assert ar.archive_adoptions(archive, "c-strict") == []
    lookup = ar.archive_lookup(archive, fulfillment_model("c-strict", expected=4), "c-strict")
    assert lookup.verdict == "warm_start_candidate"


def test_archive_fulfill_worker_cannot_change_deciding_fixture(tmp_path, monkeypatch):
    import taskdagger.archive as ar

    monkeypatch.chdir(tmp_path)
    test_path = tmp_path / "request-tests.tdg"
    test_path.write_text(
        '(fixture "original" :input (:a 1 :b 2) :expected-output 3)\n', encoding="utf-8")

    def mutate_tests():
        test_path.write_text(
            '(fixture "altered" :input (:a 1 :b 2) :expected-output 4)\n', encoding="utf-8")

    worker = ArchiveWorker(mutate_tests)
    result = ar.archive_fulfill(
        str(tmp_path / "archive"), fulfillment_model("c-file", fixture_file=True),
        "c-file", worker, now=AT)
    assert result.status == "built-tested" and worker.calls == 1
    assert [e.label for e in result.evidence] == ["original"]
    assert all(e.ok for e in result.evidence)
    assert "altered" in test_path.read_text(encoding="utf-8")


def test_archive_fulfill_requires_a_worker(tmp_path):
    import taskdagger.archive as ar

    with pytest.raises(TypeError):
        ar.archive_fulfill(str(tmp_path), fulfillment_model("c-original"), "c-original", None)
