# Verifier v4: executable archive fulfillment

## Difference from v3

v4 adds behavioral archive experiments rather than changing v3's atomicity check. It exercises the production archive with real importable candidates and independently observes worker invocation.

## Acceptance criteria

1. An initial candidate returned by a worker is accepted only after the requesting contract's tests pass; it is then archived.
2. A superficially different contract with equivalent executable tests adopts an archived candidate with zero observed worker calls.
3. An exact archived fulfillment is reused with zero observed worker calls and a sound entry hash and passing evidence.
4. A stricter expected output rejects both archived and newly returned candidates, archives no fulfillment, and records failed evidence.
5. A worker may rewrite an on-disk fixture file during construction. The deciding run must still use the original expanded fixture snapshot and report the original fixture label.

Exit 0 requires every experiment. Exit 1 means the capability is absent or an experiment failed. Exit 2 is a verifier/environment error. Every invocation appends a complete record to `verifier/runs/v4.jsonl`.

## Scope

This version tests the archive operation directly. It does not yet claim CLI plan integration, artifact transplantation, or nested composite reuse.
