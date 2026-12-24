# Verifier v6: executable archive fulfillment and precise rejection

## Difference from v5

v6 preserves every v5 behavioral experiment and corrects the stricter-contract lookup assertion. A different expected output with the same signature is a `warm_start_candidate`, not an accepted hit and not necessarily a bare `miss`. v6 requires that precise verdict, no additional archive entry, and no adoption record for the rejected contract. v5's failed runs remain unchanged in its run log.

## Acceptance criteria

1. An initial candidate returned by a worker is accepted only after the requesting contract's tests pass; it is then archived.
2. A superficially different contract with equivalent executable tests adopts an archived candidate with zero observed worker calls and records a separate adoption mapping naming the source fulfillment, candidate reference, and passing evidence for the requesting contract.
3. A later request for that adopted contract reuses the mapped fulfillment exactly with zero observed worker calls, without requiring the content-addressed entry's original contract id to change.
4. An exact archived fulfillment is reused with zero observed worker calls and a sound entry hash and passing evidence.
5. A stricter expected output rejects both archived and newly returned candidates, yields the non-accepting `warm_start_candidate` lookup verdict, adds no archive entry or adoption record, and records failed evidence.
6. A worker may rewrite an on-disk fixture file during construction. The deciding run must still use the original expanded fixture snapshot and report the original fixture label.

Exit 0 requires every experiment. Exit 1 means the capability is absent or an experiment failed. Exit 2 is a verifier/environment error. Every invocation appends a complete record to `verifier/runs/v6.jsonl`.

## Scope

This version tests the archive operation directly. It does not yet claim CLI plan integration, artifact transplantation, or nested composite reuse.
