done except one point: STUCK on X001 only (NEW)
Files: src/taskdagger/base.hy, tests/adapters/base.hy, tests/t1/test_base.py.
Fixtures: run_fixtures c-base 10/10. pytest tests/t1/test_base.py 13 passed.
STUCK (known open item): c-base BaseError X001 (wrong kind for a slot) and c-gloss X001 share a code with different meanings;
executor to renegotiate. Everything else built to the contract.
Design: base-env makes a fresh Hy module; base macros (one per vocab head, Python callables in _hy_macros) expand to a call of
a private runtime object (__td_base__) giving Record(head, node); cite/claim/gloss/macro are special. Effects (fetch, clock,
read-file, match-quote, gloss) are injected by the caller (dict, unknown keys TypeError) and exposed as names; no import above t1.
eval-form reads the node's canonical text with Hy (Code nodes are built directly), maps canonical () to [] because Hy cannot
compile (), and unwraps BaseError from Hy's macro-expansion wrapper. run-check binds model and node (node = the form's fields;
a missing field reads as None).
Note: base heads include when, from, to, seq, log, so those override Hy's macros of the same name inside an Env (macro bodies
cannot use Hy's own `when`). That follows the contract (BASE-HEADS = every vocab head) but a reviewer should know.
