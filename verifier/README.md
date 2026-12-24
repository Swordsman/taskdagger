# Verifier index

This index is append-only. Each version remains reproducible against the iteration it measured. Every invocation appends a timestamped JSON record under `verifier/runs/`, including failing and superseded runs.

- 2026-12-24T17:51:36Z — `v1/`: measures atomic task granularity in the real expanded Taskdagger design. It is the initial version and intentionally fails on the preserved baseline while independently testable function contracts lack their own tasks or remain underneath a module-level build task.
- 2026-12-24T17:53:11Z — `v2/`: preserves v1's atomicity thresholds and corrects its interface parsing by decoding the interface s-expression before reading `entry`. v1's exit-2 run remains unchanged in the run log.
- 2026-12-24T17:54:29Z — `v3/`: preserves the same thresholds and decodes only the interface keyword payload after removing its head. This follows an empirical decoder probe; v2's exit-2 run is preserved.
- 2026-12-24T17:58:17Z — `v4/`: adds direct executable-archive experiments for initial external acceptance, exact reuse, tested adoption, stricter-test rejection, and immutable fixture snapshots. Worker calls are independently observed. It does not change v3's atomicity criteria.
- 2026-12-24T18:06:02Z — `v5/`: preserves all v4 experiments, replaces the invalid content-addressed entry-id assertion with an independent adoption-record assertion, and requires exact reuse through that record with zero worker calls. v4's failed run is preserved.
- 2026-12-24T18:07:51Z — `v6/`: preserves all v5 experiments and requires the stricter contract's precise non-accepting `warm_start_candidate` verdict, no additional archive entry, and no adoption record. v5's failed runs are preserved.
- 2026-12-24T18:08:54Z — `v7/`: preserves all v6 experiments and corrects the worker-mutation case to use an actual `fixture-file` contract. The production snapshot behavior was independently probed before the correction; v6's failed run is preserved.
