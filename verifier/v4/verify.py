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
RUN_LOG = ROOT / "verifier" / "runs" / "v4.jsonl"
COMMAND = "python3 verifier/v4/verify.py"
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
        assert archive.archive_info(archive_root, adopted.short_hash)["id"] == "c-new"
        values["tested_adoption"] = {"status": adopted.status, "observed_worker_calls": adopted_worker.calls,
                                     "source_short": adopted.source_short, "new_short": adopted.short_hash}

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
        assert archive.archive_lookup(archive_root, contract_model("c-strict", expected=4), "c-strict").verdict == "miss"
        values["stricter_rejection"] = {"status": strict.status, "observed_worker_calls": strict_worker.calls,
                                        "failed_evidence": len(strict.evidence)}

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
            result = archive.archive_fulfill(archive_root, contract_model("c-file"), "c-file", worker, now=AT)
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
    record = {"timestamp": started.isoformat().replace("+00:00", "Z"), "version": "v4", "command": COMMAND,
              "cwd": str(ROOT), "pythonpath": os.environ.get("PYTHONPATH", ""), "exit_code": code,
              "values": values, "error": error}
    RUN_LOG.parent.mkdir(parents=True, exist_ok=True)
    with RUN_LOG.open("a", encoding="utf-8") as stream:
        stream.write(json.dumps(record, sort_keys=True) + "\n")
    print(json.dumps(record, sort_keys=True))
    return code


if __name__ == "__main__":
    sys.exit(main())
