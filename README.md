# taskdagger v3

A rebuild of taskdagger, the contract-based task DAG tool, in Hy 1.3.1. This folder holds the design suite, the vocabulary, an interim checker, and test data. The design is the build plan. This README is generated from design/readme.tdg; agents read skill/SKILL.md and skill/llms.txt instead. Status is in design/gate-sweep.md and design/plan-summary.md, both generated.

## Layout

| Path | What |
|---|---|
| design/suite.tdg | The root form. Every authored file is reached from it (:contains); records and views are declared on it (dc-redo-tree). A .tdg under design/ that it does not reach is an error. |
| design/mission.tdg | Why: intent brief, whys, non-goals. Normative. |
| design/spec.tdg | What and how: whats, hows, how-nots, decisions, terms, conventions. Normative. |
| design/macros.tdg, design/modules/t0..t5-*.tdg | Contract source: module and leaf contracts per tier, with fixtures and build tasks, written as project macro calls. |
| design/contracts/ | The contracts those calls expand to, written by taskdagger expand; never edited. |
| design/plan.tdg | Project contract c-taskdagger. Its ordering is the build DAG. |
| design/scenarios.tdg, walkthrough.tdg | Independent coverage documents. Non-normative. |
| design/features.tdg | Feature inventory, in/out scope, inventory decisions, provenance. The source of FEATURES.md. |
| design/skill/*.tdg, design/readme.tdg | Templates and behavioural rule nodes; SKILL.md, references, llms.txt and this README are their views. |
| design/FEATURES.md, errata.md, plan-summary.md, gate-sweep.md, prose/ | Views rendered from the tree (c-derive; interim tools/render_views.py). Never edit; edit the tree and re-render. |
| design/records/freezes.tdg | The freeze record: recipe v2 hash per contract (tools/record_hashes.py). |
| design/suite.aimpack | The whole suite in one MIME container (dc-aimpack). |
| design/inventory/ | Source inventories cited by the spec. |
| src/taskdagger/vocab/ | The base language forms, shipped as package data; project forms are macros in the tree (dc-redo-core). |
| tools/check_tdg.py | Interim stdlib checker; stands in for c-lint until t2 is built. |
| tests/data/ | Vendored test inputs, each with provenance. |

## Run the checker

From this folder:

```
python3 tools/check_tdg.py
python3 -m unittest tools/test_check_tdg.py
```

Every check must print PASS. Run it before and after any design edit. After an edit, re-record and re-render:

```
.venv/bin/python tools/record_hashes.py
.venv/bin/python tools/render_views.py      # --check reports stale views
python3 tools/workorder.py
```

## Regenerate the aimpack

```
A=<plugin root>/sync-swords-plugin/scripts/aimpack.py
S=$(mktemp -d); mkdir -p $S/design $S/vocab
cp design/*.tdg $S/design/; cp -r design/modules design/contracts design/prose design/skill $S/design/
cp src/taskdagger/vocab/*.tdg $S/vocab/
python3 $A pack $S -o design/suite.aimpack --checksum sha256 --author taskdagger-v3
python3 $A verify design/suite.aimpack; rm -rf $S
```

## Decisions

All decisions are `decision` forms in design/spec.tdg and the contract files, each with :by (type0 or inferred) and, for type 0, :source and :quote. design/prose/decisions.md lists them.
