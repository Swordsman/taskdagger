#!/usr/bin/env python3
"""Verify executable archive fulfillment and external-oracle authority; log every run."""
import datetime
import json
import os
from pathlib import Path
import sys
import tempfile
import traceback

ROOT = Path(__file__).resolve().parents[2]
RUN_LOG = ROOT / "verifier" / "runs" / "v7.jsonl"
COMMAND = "python3 verifier/v7/verify.py"
CANDIDATE = "tests.adapters.fixtures:add2"
AT = "2026-12-24T00:00:00Z"
HEADER = '(suite s :title "archive verifier" :version "1" :status draft)\n'


def contract_model(contract_id, expected=3, fixture_file=False):
    from taskdagger.loader import load_texts

    fixtures = '((fixture-file "request-tests.tdg"))' if fixture_file else (
        f'((fixture "adds" :input (:a 1 :b 2) :expected-output {expected}))')
    text = (HEADER + f'(contract {contract_id} :level function :maturity provisional '
            f':interface (interface :description "Request {contract_id}" :signature "add(a: int, b: int) -> int" '
            f':side-effects (none) :entry "worker.generated:fulfill") :fixtures {fixtures})')
    model, diagnostics = load_texts({"suite.tdg": text})
    assert not diagnostics, diagnostics
    return model


def measure():
    import hy  # noqa: F401
    import taskdagger.archive as archive
    from taskdagger.fixtures import Evidence

    if not hasattr(archive, "archive_fulfill"):
        return 1, {"implemented": False, "reason": "archive_fulfill is absent"}

    values = {"implemented": True}

    class Worker:
        def __init__(self, on_call=None):
            self.calls = 0
            self.on_call = on_call

        def __call__(self, contract_id):
            self.calls += 1
            if self.on_call:
                self.on_call()
            return CANDIDATE

    with tempfile.TemporaryDirectory() as tmp:
        archive_root = str(Path(tmp) / "archive")
        original_worker = Worker()
        original = archive.archive_fulfill(archive_root, contract_model("c-original"), "c-original", original_worker, now=AT)
        assert original.status == "built-tested", original
        assert original_worker.calls == 1
        assert original.short_hash in archive.current_index(archive_root)
        values["initial_build"] = {"status": original.status, "observed_worker_calls": original_worker.calls}

        adopted_worker = Worker()
        adopted = archive.archive_fulfill(archive_root, contract_model("c-new"), "c-new", adopted_worker, now=AT)
        assert adopted.status == "reused-tested", adopted
        assert adopted_worker.calls == 0
        adoptions = archive.archive_adoptions(archive_root, "c-new")
        assert len(adoptions) == 1, adoptions
        adoption = adoptions[0]
        assert adoption["fulfillment"] == adopted.source_short, adoption
        assert adoption["candidate"] == CANDIDATE, adoption
        assert adoption["evidence"], adoption
        assert all(e["contract"] == "c-new" and e["ok"] is True for e in adoption["evidence"]), adoption
        values["tested_adoption"] = {"status": adopted.status, "observed_worker_calls": adopted_worker.calls,
                                     "source_short": adopted.source_short, "new_short": adopted.short_hash,
                                     "adoption_recorded": True}

        adopted_exact_worker = Worker()
        adopted_exact = archive.archive_fulfill(
            archive_root, contract_model("c-new"), "c-new", adopted_exact_worker, now=AT)
        assert adopted_exact.status == "reused-exact", adopted_exact
        assert adopted_exact_worker.calls == 0
        assert adopted_exact.short_hash == adopted.source_short
        assert adopted_exact.source_short == adopted.source_short
        values["adoption_exact_reuse"] = {"status": adopted_exact.status,
                                          "observed_worker_calls": adopted_exact_worker.calls}

        exact_worker = Worker()
        exact = archive.archive_fulfill(archive_root, contract_model("c-original"), "c-original", exact_worker, now=AT)
        assert exact.status == "reused-exact", exact
        assert exact_worker.calls == 0
        values["exact_reuse"] = {"status": exact.status, "observed_worker_calls": exact_worker.calls}

        strict_worker = Worker()
        strict = archive.archive_fulfill(archive_root, contract_model("c-strict", expected=4), "c-strict", strict_worker, now=AT)
        assert strict.status == "failed", strict
        assert strict_worker.calls == 1
        assert strict.evidence and all(not e.ok for e in strict.evidence)
        strict_lookup = archive.archive_lookup(archive_root, contract_model("c-strict", expected=4), "c-strict")
        assert strict_lookup.verdict == "warm_start_candidate", strict_lookup
        assert len(archive.archive_list(archive_root)) == 1
        assert archive.archive_adoptions(archive_root, "c-strict") == []
        values["stricter_rejection"] = {"status": strict.status, "observed_worker_calls": strict_worker.calls,
                                        "failed_evidence": len(strict.evidence), "lookup_verdict": strict_lookup.verdict,
                                        "archive_entry_count": 1, "adoption_recorded": False}

    with tempfile.TemporaryDirectory() as tmp:
        previous = os.getcwd()
        os.chdir(tmp)
        try:
            Path("request-tests.tdg").write_text(
                '(fixture "original" :input (:a 1 :b 2) :expected-output 3)\n', encoding="utf-8")
            archive_root = str(Path(tmp) / "archive")

            def alter_worker_tests():
                Path("request-tests.tdg").write_text(
                    '(fixture "altered" :input (:a 1 :b 2) :expected-output 4)\n', encoding="utf-8")

            worker = Worker(alter_worker_tests)
            result = archive.archive_fulfill(archive_root, contract_model("c-file", fixture_file=True), "c-file", worker, now=AT)
            assert result.status == "built-tested", result
            assert worker.calls == 1
            assert [e.label for e in result.evidence] == ["original"]
            assert all(e.ok for e in result.evidence)
            values["worker_test_mutation"] = {"status": result.status, "observed_worker_calls": worker.calls,
                                               "deciding_fixture_labels": [e.label for e in result.evidence]}
        finally:
            os.chdir(previous)

    return 0, values


def main():
    started = datetime.datetime.now(datetime.timezone.utc)
    try:
        code, values = measure()
        error = None
    except AssertionError as exc:
        code, values, error = 1, {}, {"type": "AssertionError", "message": str(exc), "traceback": traceback.format_exc()}
    except Exception as exc:
        code, values, error = 2, {}, {"type": type(exc).__name__, "message": str(exc), "traceback": traceback.format_exc()}
    record = {"timestamp": started.isoformat().replace("+00:00", "Z"), "version": "v7", "command": COMMAND,
              "cwd": str(ROOT), "pythonpath": os.environ.get("PYTHONPATH", ""), "exit_code": code,
              "values": values, "error": error}
    RUN_LOG.parent.mkdir(parents=True, exist_ok=True)
    with RUN_LOG.open("a", encoding="utf-8") as stream:
        stream.write(json.dumps(record, sort_keys=True) + "\n")
    print(json.dumps(record, sort_keys=True))
    return code


if __name__ == "__main__":
    sys.exit(main())
