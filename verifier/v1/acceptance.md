# Verifier v1: atomic task granularity

## Measured claim

A function contract is independently testable when its expanded form has `level function`, an interface `entry`, and fixtures. Every such contract must have its own `task`. A module containing any such child must not retain a module-level build task that collapses that child into the module's fulfillment.

## Method

Run `python3 verifier/v1/verify.py` from the repository root with Hy and the repository's `src/` directory on `PYTHONPATH`. The verifier loads the actual expanded `design/` suite through Taskdagger's production loader. It does not parse generated work orders or infer success from source prose.

Exit 0 requires `atomic_without_task == 0` and `collapsed_modules == 0`. Exit 1 is a measured architecture mismatch. Exit 2 is a verifier or environment error. Each run appends command, exit code, counts, offending ids, and timestamp to `verifier/runs/v1.jsonl`.

## Scope

This version measures atomic planning only. Archive execution, external-oracle authority, changed-test rejection, and nested reuse require later verifier versions. No result from v1 may be presented as evidence for those unmeasured properties.
