# Environment facts for verifier v6

Observed 2026-12-24. Runtime and dependency facts inherit from `verifier/v1/environment.md`. The candidate callable is `tests.adapters.fixtures:add2`, executed through Taskdagger's production fixture runner. Temporary suites and archives are created by the verifier. The worker callback is an untrusted candidate source; its observed call count is held by the verifier, not supplied by the implementation under test.
