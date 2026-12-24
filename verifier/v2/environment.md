# Environment facts for verifier v2

Observed 2026-12-24:

- Baseline repository commit: `e5084d5e8b729b10b78623e5df2ab898e9268537`.
- Runtime: CPython 3.12 and Hy 1.3.1; project dependency declaration remains authoritative.
- The active worktree is under `/tmp`, which is ephemeral. The authorized `Swordsman/taskdagger` repository is the frequent-commit checkpoint.
- Git checkout settings are `core.autocrlf=false` and `core.eol=lf`; no byte-for-byte archive reproducibility claim is made.
- Test-only dependencies are installed in `/tmp/taskdagger-atomic-deps`, outside the worktree.
- The verifier must run the production loader against `design/`; it must not use the implementation under test as its own expected-output oracle.
