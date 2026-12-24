# dc-reneg-build1 (t0/t1 renegotiated contracts): DONE
- c-writer: UPDATED adapter (canonical-of-text :code builds Code(None, text)); W003 already raised.
- c-tree: UPDATED data: tests/data/t1/tree/views added; code already let views climb to ROOT's parent.
- c-vocab: UNCHANGED (V012 :rest body fixture already passed). c-nodes, c-hyreader, c-pack: UNCHANGED (fixtures pass).
- c-loader: UPDATED: macro-names collects top-level (macro NAME ...); calls of those names that are not base heads are kept in forms (id None, not indexed) without check-form, so no V001; c-expand still sees them.
- c-expand: UPDATED: contract-digest(expansion, id, hasher) with injected hasher; adapter digest-of.
- tests: count asserts updated; new loader test. t0+t1: 253 passed.
- Generator wart: tools/workorder.py output depends on disk (owned path annotated "exists already" once the file exists), so adding tests/data/t1/tree/views makes c-tree.md and index.md differ from regeneration; check_tdg outputs reports 2 findings until the executor regenerates. Not regenerated here (build/workorders is frozen for builders).
