# Verifier v3: atomic task granularity

## Difference from v3

v3 removes the `interface` head and decodes only its keyword payload. v3 decoded the whole interface list, producing a list rather than a mapping. v1 and v3 error runs remain preserved. No acceptance threshold changed.

## Measured claim

A function contract is independently testable when its expanded form has `level function`, an interface `entry`, and fixtures. Every such contract must have its own `task`. A module containing any such child must not retain a module-level build task that collapses that child into the module's fulfillment.

## Method

Run `python3 verifier/v3/verify.py` from the repository root with Hy and the repository's `src/` directory on `PYTHONPATH`. The verifier loads the actual expanded `design/` suite through Taskdagger's production loader. It does not parse generated work orders or infer success from source prose.

Exit 0 requires `atomic_without_task == 0` and `collapsed_modules == 0`. Exit 1 is a measured architecture mismatch. Exit 2 is a verifier or environment error. Each run appends command, exit code, counts, offending ids, and timestamp to `verifier/runs/v3.jsonl`.

## Scope

This version measures atomic planning only. Archive execution, external-oracle authority, changed-test rejection, and nested reuse require later verifier versions. No result from v3 may be presented as evidence for those unmeasured properties.
