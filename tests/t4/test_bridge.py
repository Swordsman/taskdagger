"""c-bridge: fixtures (both runners), lossless round trips, codes and synthesis."""
import json

import pytest

from taskdagger.aliases import normalise
from taskdagger.bridge import (BridgeError, canonical_json, contract_to_form, json_to_tree, load_json_forms,
                               read_json, tree_to_json)
from taskdagger.fixtures import run_contract
from taskdagger.hashing import hash_input_from_json, hash_v2
from taskdagger.loader import load_texts
from taskdagger.expand import load_expanded
from taskdagger.writer import write_canonical

CIDS = {"f-json-to-tree": 5, "f-contract-to-form": 3, "f-tree-to-json": 5, "f-load-json-forms": 2, "f-legacy-object": 5, "f-read-json": 4}


@pytest.mark.parametrize("cid", sorted(CIDS))
def test_contract_fixtures(fixture_rows, cid):
    rows = fixture_rows(cid)
    assert len(rows) == CIDS[cid] and all(ok for _, ok, _ in rows), rows


def test_c_fixtures_runner_agrees(monkeypatch, root):
    monkeypatch.chdir(root)
    m, _ = load_expanded("design")
    for cid, n in CIDS.items():
        ev = run_contract(m, cid)
        assert len(ev) == n and all(e.ok for e in ev), [(e.label, e.detail) for e in ev]


def roundtrip(d):
    forms, diags = json_to_tree(d)
    model, ldiags = load_texts({"b.tdg": "\n".join(map(write_canonical, forms))})
    assert not [x for x in ldiags if x.severity == "error"], ldiags
    return canonical_json(tree_to_json(model)), diags


@pytest.fixture
def sift(root):
    return json.loads((root / "tests/data/t4/sift-dag.json").read_text(encoding="utf-8"))


def test_sift_roundtrips_raw_and_normalised(sift):
    assert roundtrip(sift)[0] == canonical_json(sift)
    canon, _ = normalise(sift)
    assert roundtrip(canon)[0] == canonical_json(canon)


@pytest.mark.parametrize("d", [
    {"tasks": []},
    {"epic": {}, "tasks": [], "chunks": []},
    {"epic": "x", "tasks": [{"id": "t", "dependencies": "a", "output_artifacts": [1], "test_path": 3}]},
    {"epic": {"id": "e", "title": 7}, "tasks": [], "chunks": [{"id": "k", "members": [], "name": "K"}],
     "contracts": [{"id": "c", "parties": {"provider": "a"}, "stub": 1, "scope": "boundary", "blocking": True,
                    "provenance": {"commit": "x", "confidence": 90}, "fixtures": [{"label": "l", "input": 1, "x": 2}],
                    "definition": {"side_effects": ["writes files"], "invariants": ["i"]}}]},
])
def test_odd_shapes_roundtrip(d):
    assert roundtrip(d)[0] == canonical_json(d)


def test_project_hierarchy_and_binds():
    d = {"epic": {"id": "e", "title": "E"}, "contracts": [], "chunks": [{"id": "k", "members": ["a"]}],
         "tasks": [{"id": "a", "dependencies": []}, {"id": "b", "dependencies": ["a"]}]}
    forms, diags = json_to_tree(d)
    assert diags == []
    assert write_canonical(forms[1]) == (
        '(contract "project:e" :level project :maturity provisional :hierarchy (contains k b) '
        ':references (refs (bind (from a :port done) (to b :port done))))')


def test_synthesised_provenance_fields_listed_absent():
    node, diags = contract_to_form({"id": "c", "contract_maturity": "frozen",
                                    "provenance": {"source_file": "s", "commit": "x", "extractor": "e",
                                                   "extracted_at": "t"}})
    assert diags == []
    assert ':provenance (provenance :source-file "s" :commit "x" :extractor "e" :extracted-at "t")' \
        in write_canonical(node)
    assert "$absent" not in write_canonical(node)


def test_legacy_confidence_is_opaque_legacy_data():
    d = {"id": "c", "contract_maturity": "frozen",
         "provenance": {"source_file": "s", "commit": "x", "extractor": "e", "extracted_at": "t", "confidence": 0.7}}
    node, diags = contract_to_form(d)
    text = write_canonical(node)
    assert ":confidence" not in text
    assert ':legacy "{\\"provenance\\":{\\"confidence\\":0.7}}"' in text


def test_unmappable_values_are_b001_and_kept():
    node, diags = contract_to_form({"id": "c", "contract_maturity": "frozen", "type": "weird"})
    assert [(x.code, x.subject) for x in diags] == [("B001", "contract c type")]
    assert ':legacy "{\\"type\\":\\"weird\\"}"' in write_canonical(node)


def test_b004_and_b010():
    _, diags = json_to_tree({"tasks": [{"name": "no id"}, 3]})
    assert [(x.code, x.subject) for x in diags] == [("B004", "tasks[0]"), ("B004", "tasks[1]")]
    for bad in ([], {"tasks": {}}):
        with pytest.raises(BridgeError) as e:
            json_to_tree(bad)
        assert e.value.code == "B010"


def test_project_id_clash_is_b003():
    _, diags = json_to_tree({"epic": {"id": "e"}, "tasks": [{"id": "project:e"}]})
    assert [(x.code, x.subject) for x in diags] == [("B003", "project:e")]


def test_hashing_uses_contract_to_form():
    c = {"id": "c", "contract_maturity": "frozen", "definition": {"description": "d", "signature": "s"}}
    assert len(hash_v2(hash_input_from_json(c, contract_to_form)).full) == 64


def test_load_json_forms_keeps_alias_diags(tmp_path):
    p = tmp_path / "d.json"
    p.write_text(json.dumps({"tasks": [], "contracts": [{"id": "c", "maturity": "frozen"}]}), encoding="utf-8")
    forms, diags = load_json_forms(str(p))
    assert [x.code for x in diags] == ["U002"] and ":maturity frozen" in write_canonical(forms[2])


NATIVE_RT = {"s.tdg": """(suite calc :title "c" :version "0.1.0" :status draft)
(contract c-calc :level project :maturity provisional :hierarchy (contains c-core f-help) :ordering (sequence c-core))
(contract c-core :level module :maturity provisional :hierarchy (contains c-add i-calc) :ordering (sequence c-add i-calc))
(contract c-add :level function :maturity frozen
  :fixtures ((fixture "happy" :input (:a 1 :b 2) :expected-output 3))
  :task (task :kind build :test-path "t/a.py" :artifacts ("a.py")))
(contract i-calc :level function :maturity provisional
  :task (task :kind integration :test-path "t/i.py" :artifacts ("t/i.py")))
(contract f-help :level function :maturity frozen
  :fixtures ((fixture "h" :input (:x 1) :expected-output 1)))
"""}


def _plan_view(m):
    from taskdagger.plan import derive_plan
    from taskdagger.writer import write_canonical
    p, _ = derive_plan(m)
    return ({i: (t.kind, sorted(t.deps)) for i, t in p.tasks.items()},
            {i: sorted(c.members) for i, c in p.chunks.items()},
            {f.id: (str(f.fields.get("maturity")), write_canonical(f.fields["fixtures"]) if "fixtures" in f.fields else None)
             for f in m.forms if f.head == "contract" and str(f.fields.get("level")) == "function"})


def test_native_round_trip_keeps_plan_contracts_fixtures_maturity():
    from taskdagger.loader import load_texts
    from taskdagger.bridge import tree_to_json, json_to_tree
    from taskdagger.writer import write_canonical
    m, _ = load_texts(NATIVE_RT)
    d = tree_to_json(m)
    tasks = {t["id"]: t for t in d["tasks"]}
    assert tasks["i-calc"]["dependencies"] == ["c-add"]
    assert tasks["i-calc"]["metadata"] == {"kind": "integration"}
    assert tasks["c-add"]["metadata"] == {"maturity": "frozen"} and tasks["c-add"]["fixtures"]
    assert [c["id"] for c in d["contracts"]] == ["f-help"]
    forms, diags = json_to_tree(d)
    assert [x for x in diags if x.severity == "error"] == []
    m2, _ = load_texts({"x.tdg": "\n".join(write_canonical(f) for f in forms)})
    assert _plan_view(m2) == _plan_view(m)


def test_legacy_metadata_kind_round_trips_byte_for_byte():
    import json
    from taskdagger.loader import load_texts
    from taskdagger.bridge import tree_to_json, json_to_tree, canonical_json
    from taskdagger.writer import write_canonical
    for md in ({"kind": "docs"}, {"kind": "docs", "x": 1}, {"kind": "build"}, {}, {"maturity": "frozen", "y": [1]}):
        d = {"epic": {"id": "e", "title": "E"},
             "tasks": [{"dependencies": [], "id": "a", "metadata": md, "output_artifacts": [], "test_path": ""}]}
        forms, _ = json_to_tree(d)
        m, _ = load_texts({"x.tdg": "\n".join(write_canonical(f) for f in forms)})
        assert canonical_json(tree_to_json(m)) == canonical_json(d), md


def test_read_json_returns_the_object_unchanged(tmp_path):
    p = tmp_path / "d.json"
    p.write_text('{"tasks":[{"id":"t","metadata":{"chunk_id":"k"}}]}', encoding="utf-8")
    assert read_json(str(p)) == {"tasks": [{"id": "t", "metadata": {"chunk_id": "k"}}]}


@pytest.mark.parametrize("text", ['"x"', "3", "null", "[]"])
def test_read_json_refuses_non_objects(tmp_path, text):
    p = tmp_path / "d.json"
    p.write_text(text, encoding="utf-8")
    with pytest.raises(BridgeError) as e:
        read_json(str(p))
    assert e.value.code == "B010"


def test_load_json_forms_reads_through_read_json(tmp_path, monkeypatch):
    import taskdagger.bridge as br
    seen = []
    real = br.read_json
    monkeypatch.setattr(br, "read_json", lambda path: seen.append(path) or real(path))
    p = tmp_path / "d.json"
    p.write_text('{"epic":{"id":"e"},"tasks":[]}', encoding="utf-8")
    br.load_json_forms(str(p))
    assert seen == [str(p)]
