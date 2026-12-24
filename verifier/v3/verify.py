#!/usr/bin/env python3
"""Measure atomic task granularity in the real expanded design; append every result."""
import datetime
import json
import os
from pathlib import Path
import sys
import traceback

ROOT = Path(__file__).resolve().parents[2]
RUN_LOG = ROOT / "verifier" / "runs" / "v3.jsonl"
COMMAND = "python3 verifier/v3/verify.py"


def measure():
    import hy  # noqa: F401
    from taskdagger.expand import load_expanded
    from taskdagger.fixtures import from_data
    from taskdagger.model import children, field, of_head
    from taskdagger.nodes import SList

    model, diagnostics = load_expanded(str(ROOT / "design"))
    forms = list(of_head(model, "contract"))
    by_id = {f.id: f for f in forms if f.id}

    def text(value):
        return "" if value is None else str(value)

    def atomic(form):
        interface = field(form, "interface")
        return (text(field(form, "level")) == "function"
                and interface is not None
                and from_data(SList(interface[1:])).get("entry") is not None
                and field(form, "fixtures") is not None)

    atomic_forms = [f for f in forms if atomic(f)]
    without_task = sorted(f.id for f in atomic_forms if field(f, "task") is None)
    collapsed = []
    for form in forms:
        if text(field(form, "level")) != "module" or field(form, "task") is None:
            continue
        atomic_children = sorted(c.id for c in children(model, form.id) if c.id in by_id and atomic(by_id[c.id]))
        if atomic_children:
            collapsed.append({"module": form.id, "atomic_children": atomic_children})
    values = {
        "expanded_diagnostics": len(diagnostics),
        "atomic_contracts": len(atomic_forms),
        "atomic_without_task_count": len(without_task),
        "atomic_without_task": without_task,
        "collapsed_module_count": len(collapsed),
        "collapsed_modules": collapsed,
    }
    code = 0 if not diagnostics and not without_task and not collapsed else 1
    return code, values


def main():
    started = datetime.datetime.now(datetime.timezone.utc)
    try:
        code, values = measure()
        error = None
    except Exception as exc:  # environment and verifier failures are recorded, not hidden
        code = 2
        values = {}
        error = {"type": type(exc).__name__, "message": str(exc), "traceback": traceback.format_exc()}
    record = {
        "timestamp": started.isoformat().replace("+00:00", "Z"),
        "version": "v3",
        "command": COMMAND,
        "cwd": str(ROOT),
        "pythonpath": os.environ.get("PYTHONPATH", ""),
        "exit_code": code,
        "values": values,
        "error": error,
    }
    RUN_LOG.parent.mkdir(parents=True, exist_ok=True)
    with RUN_LOG.open("a", encoding="utf-8") as stream:
        stream.write(json.dumps(record, sort_keys=True) + "\n")
    print(json.dumps(record, sort_keys=True))
    return code


if __name__ == "__main__":
    sys.exit(main())
