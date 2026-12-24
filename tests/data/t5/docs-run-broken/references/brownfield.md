# Brownfield

Load this when type 0 wants to extend existing code. It replaces the Elicitation section of `references/design-phase.md`; every other part of the design phase still applies. Greenfield design describes something that does not exist yet. Brownfield design describes something that exists and is about to change, so the most valuable output is the delta between what the code does and what type 0 wants.

## Extraction protocol

Extract only at the boundaries the new work touches. Finished code has no remaining work, so there is no plan to recover from it. The plan is for the new work, and its leaf dependencies resolve to observed contracts instead of tasks.

1. Survey the substrate. For each module the new work will touch, find its files, its external interface (exports, public functions, data shapes) and what depends on it. This is the minimum survey that makes boundaries visible, not an index of the codebase.
2. Propose boundaries. A boundary is where new code calls existing code, existing code calls new code, or both touch the same data. For each, show type 0 the module on each side, what crosses, and why it is a boundary, at type 0's level of jargon. Type 0 confirms, corrects or extends the set.
3. Extract observed contracts. For each confirmed boundary, read the source and write a contract with `:maturity observed` and all four structures:
   - Interface: the signatures, data shapes and visible guarantees at the seam. Type only the fields the new work uses; the row variable covers the rest.
   - Hierarchy: the sub-components the new work needs to know about, and only those.
   - Ordering: the sequence of operations, as an ordering, not a set. "Open, then write, then close" is not "open, write, close" in any order.
   - References: state that passes across the boundary, such as a handle returned by one call and passed to the next.
4. Record provenance on every observed contract. It is required:

   ```lisp
   (provenance :source-file "src/store.py" :commit "abc1234" :extractor "type 2 extraction pass"
               :extracted-at "2026-12-01T09:30:00Z")
   ```
5. Validate each observed contract. Does it cover everything the new work needs at that boundary? Is its ordering complete? Are its references complete? At this stage the contract describes the code: where it contradicts the code, the contract is wrong. Where the code contradicts what type 0 expects, that is a finding (see Delta output).
6. Complete the extraction when every field the new work uses is typed, every sequence it depends on is ordered, every state transfer is bound, every observed contract has provenance, and type 0 has confirmed the boundary set.

Then write the suite for the new work as usual. Observed contracts appear as prior art in the spec and as terminal nodes in decomposition. `taskdagger lint` checks them like any other contract.

An observed contract becomes provisional or frozen only by passing fixtures or by recorded ratification: `taskdagger promote-contract ID RATIONALE`. The rationale is required.

## Delta output

Brownfield output is a delta, not a reconstruction. It has three parts:

- The suite for the new work: mission, spec, scenarios, walkthrough, with the new contracts.
- The observed contracts at every boundary the new work touches.
- The findings: every place where observed behaviour contradicts the mission or what type 0 expects.

A contradiction is a finding, never a silent fix. Record it in the suite with the provenance of the observed contract it came from. Bring it to type 0. It may be a bug, or intended behaviour type 0 forgot. Either way it shapes the new work, and the decision type 0 makes is recorded as a decision form. Never edit the observed contract to match the mission, and never change existing code outside a task.

## Defect kinds

Every defect found in a contract, observed or new, is one of two kinds. The kind decides who catches it.

| Kind | What it is | Caught by |
|---|---|---|
| Documentary | The contract text is wrong on its face: a missing field, a dangling reference, an undeclared convention, a fixture that contradicts an invariant. Visible without running anything. | `taskdagger lint`, `taskdagger contract-validate ID` and `taskdagger freeze-check ID --explain`, at assembly and freeze time. |
| Empirical | The contract reads fine but the world disagrees: the library behaves differently, the API returns another shape, the observed code does something else. Visible only by running something. | Probes at freeze time, and a worker reporting stuck with the contract id, the fixture and the observed behaviour. |

The wash catches neither kind on purpose. Washes surface items nobody wrote down; defects that a check can find become checks. When a defect slips through, file a failure after-action report and give its finding a detector (`references/aar.md`), so the next run catches it mechanically.
