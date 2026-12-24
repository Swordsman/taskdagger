# Answers on early decisions D1 to D7
Repo: /home/claude/wt/fc/taskdagger (paths below relative to it unless absolute).

## A. D1, one value per keyword (design/13 splicing dropped)
What splicing was. /home/claude/cbtdag/design/13-contract-sexpr-spec.md:57 `:fixtures FIXTURE*` and :59 `:meta META-FIELD*`.
The `*` means the keyword is followed by any number of loose items, not one list. Example at :137-149:
`:fixtures (fixture "happy path" ...) (fixture "error" ...) :verification type-check :meta :name "Increment X" :parties (...) :blocking t`.
So `:meta` swallows the following keyword/value pairs until the reader recognises a key that is not a meta field.
What v3 does. design/spec.tdg:196-198 (dc-one-value): "Every keyword field takes exactly one value; lists are wrapped.
One parsing rule for every form. No design/13 s-expression files exist, so nothing needs migrating."
Rejected option's reason (:197): "a reader had to know every key set to split them."
So v3 writes `:fixtures ((fixture ...) (fixture ...))` and `:meta (meta :name "X" :blocking true)`.
Tradeoffs.
- For wrapping: parser is generic (keyword, then one value), no per-form key tables; no ambiguity when a meta key
  and a contract key share a name; a typo'd key fails loudly instead of silently landing in :meta; tooling (hashing,
  canonical writer, schema export) treats every field the same.
- Against wrapping: one extra paren level and an extra `meta` head; slightly noisier to hand-write; diff noise is
  about equal (one item per line either way with the block writer), so not a real cost.
- Splicing's real benefit was only terseness when hand-typing; its cost was a context-sensitive grammar.
Was it user-motivated? Not found. The decision cites only the parser reason (:197). Joe's stated choice in this area
is Hy (spec.tdg:211) and IR-is-source (spec.tdg:235); no Joe quote asks for wrapping. Inferred by the agent.

## B. Confidence and similar scores (every occurrence found)
Grep: confidence|certainty|probabilit|likelihood|percent|0-100 over design, src, skill, tests/data, FEATURES.md.
Two distinct things share the word; neither is a probability computed from evidence.
1. Provenance :confidence on observed (brownfield-extracted) contracts.
   - Origin: design/13 :100 `:confidence FLOAT ;; 0.0-1.0, extractor's self-assessment`; :415-417 "informational, not a
     gate". Inventory DS-017 and DS-025 (design/inventory/design.md:24, :32). Features F-vocab-10 (design/features.tdg:21),
     F-contracts-25 (features.tdg:84).
   - Vocab: src/taskdagger/vocab/core.tdg:202 `(field confidence :type int :required true :doc "0..100; informational, never a gate.")`.
   - Producer: src/taskdagger/maturity.hy:81 hard-codes `(Int 50)` for every extracted skeleton. Contract
     design/contracts/t2-contracts.tdg:166,169 fixes it at 50. Not computed from anything.
   - Consumer: none. t2-contracts.tdg:116 "no function here reads it". bridge.hy:117 only maps the v2 field name.
   - Docs: skill/references/brownfield.md:20 (example value 70, hand-written), :23 "never a gate".
   - Legacy mapping: design/contracts/t4-legacy.tdg:93 (v2 provenance.confidence passes through).
   - Verdict: a required field that is always a made-up constant and read by nothing. Removable without loss
     (would need vocab, maturity.hy, fixtures, brownfield.md and a decision form changed).
2. wash closure-confidence (manifest setting, default 2).
   - src/taskdagger/vocab/manifest.tdg:69; src/taskdagger/manifest.hy:21 (range 0..100), :42 (default 2);
     design/contracts/t3-exec.tdg:23-29.
   - Origin: v2 washing machine, /root/.claude/plugins/synced/7691*/sync-swords-plugin/skills/taskdagger/references/
     washing_machine.py:337-342 and manifest.md:192 "how much confirmation the machine requires before it closes a cycle".
   - It is a count-like threshold, not a probability. The 0..100 range in manifest.hy:21 looks borrowed from item 1; unconfirmed why.
Not scores: design/mission.tdg:65 explicitly bans judge grades and pass percentages. Quality threshold 50
(t3-exec.tdg:24) is a cutoff on the measured quality metric, see C. tests/data/t4/sift-dag.json hits (:718, :998, :1090,
:3462) are fixture data copied from the separate sift project, not taskdagger logic.

## C. No floats
dc-grammar :why, design/spec.tdg:203: "Lists, symbols without dots, strings, integers and keywords. ... confidence is an
integer 0 to 100 ..." The rejected option's reason, :201: "Hy reads dotted symbols as attribute access and floats lose
precision; specs must mean the same to every reader."
Verdict: the stated reason is taskdagger's own: canonical text and SHA-256 identity (F-reader-03, FEATURES.md:11) need
every number to print and re-read identically across the Hy reader and the in-house reader. It is not about speed.
No evidence it was borrowed from the Belnap/trit no-float convention: the first-session note
(/mnt/project-files/.task-notes/cmsg_01HgrRTTQbWY4GNBHPjRjAMC9ptYvcXijb3onMzqEP1xG5/working-notes.md:14) states D2 with no
reason, and no inventory row mentions the NN work. Cannot confirm what the agent was thinking beyond that.
Caveat: the only float the rule had to kill was the made-up confidence (B.1), so the rule mostly served a value that
should not exist. A decimal-string or rational form would also have kept identity stable.
Non-integer quantities and their current form:
- Chunk quality metric internal/(internal+boundary): integer percent, floor, src/taskdagger/plan.hy:331-338
  (`(// (* internal 100) total)`), 100 when no edges. Typed int at plan.hy:47. Exact enough; rounding is documented.
- Migration from v2: src/taskdagger/migrate.hy:96 still emits a float ratio into v2-style JSON (state is JSON, dc-state-json
  spec.tdg:221, so floats are legal there).
- Durations/timeouts/backoff: integer seconds (t3-exec.tdg:24). Token budgets: ints.
- AAR metrics, costs: not checked in detail; aar.hy has no float handling found by grep. Unconfirmed.

## D. Belnap / four-valued / trit / ternary
Grep over design/*.tdg, design/contracts, src, skill, vocab, FEATURES.md: zero occurrences of belnap, four-valued,
four-state, ternary or trit logic. Only hits are the repo name "tritdagger" as prior art: design/spec.tdg:267,
FEATURES.md:11, design/inventory/history.md:3,64-79 (parser, serializer, SHA-256 identity, blueprint loader ideas).
That is a sibling project name, not four-valued logic. Nothing to flag. (design/suite.aimpack repeats the same text.)

## E. Plain-word explanations
D3 vocabulary is data. The list of allowed forms (contract, task, decision, which keywords each takes, their types)
lives in text files src/taskdagger/vocab/*.tdg, e.g. core.tdg:202 declares the provenance field `confidence` as int.
The tool reads those files to validate specs, export a schema and generate docs (spec.tdg:206-209). A design suite
cannot invent a new form like `(widget ...)`; it would be rejected. Changing the language means editing vocab, not code.
D4 contains. A module contract lists its children with `(contains f-parse f-write)` (ids pointing to contracts in other
files) or may nest a short contract form inline (spec.tdg:226-229). Reason: one giant nested file is unreadable and merges badly.
D6 suite. The design suite is the set of design documents for one project rooted at its design/ folder
(spec.tdg:314-317): mission.tdg, spec.tdg, features, contracts/, scenarios and walkthrough (spec.tdg:235 lists the
normative two plus non-normative ones). ".tdg" is just the chosen extension for taskdagger s-expression files so tools
can find them; no deeper reason recorded.
D7 seams. src/taskdagger/seams.hy (32 lines): for each chunk whose quality metric is below a threshold (default 50),
it groups that chunk's member tasks by label propagation over their bind/order edges (seams.hy:19-24, graph.hy:147-158)
and returns a Proposal of suggested sub-groups. It never edits the plan (seams.hy:27). dc-seams (spec.tdg:245-247) says
it is advisory, user confirms. It is not spectral: no eigenvectors, no Laplacian. The inventory had parked real
spectral clustering as impractical (spec.tdg:246); "spectral" in D7 is a misnomer for a simple community pass.
