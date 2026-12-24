# Verifier index

This index is append-only. Each version remains reproducible against the iteration it measured. Every invocation appends a timestamped JSON record under `verifier/runs/`, including failing and superseded runs.

- 2026-12-24T17:51:36Z — `v1/`: measures atomic task granularity in the real expanded Taskdagger design. It is the initial version and intentionally fails on the preserved baseline while independently testable function contracts lack their own tasks or remain underneath a module-level build task.
- 2026-12-24T17:53:11Z — `v2/`: preserves v1's atomicity thresholds and corrects its interface parsing by decoding the interface s-expression before reading `entry`. v1's exit-2 run remains unchanged in the run log.
- 2026-12-24T17:54:29Z — `v3/`: preserves the same thresholds and decodes only the interface keyword payload after removing its head. This follows an empirical decoder probe; v2's exit-2 run is preserved.
