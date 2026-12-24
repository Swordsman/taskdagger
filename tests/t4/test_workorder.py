"""c-workorder: fixtures (both runners) plus generation, split, lint and gate edge cases."""
import os
import shutil

import pytest

from taskdagger import workorder as wo
from taskdagger.archive import archive_save
from taskdagger.fixtures import Evidence, run_contract
from taskdagger.loader import load_suite
from taskdagger.expand import load_expanded
from taskdagger.manifest import defaults
from taskdagger.plan import derive_plan

# f-split-adversarial "sections divided" is reported STUCK (fixture contradicts the invariant)
CIDS = [("f-generate-work-order", 11, 11), ("f-work-orders", 3, 3), ("f-split-adversarial", 2, 2), ("f-self-contained-check", 13, 13),
        ("f-gate-questions", 5, 5), ("f-write-work-order", 3, 3)]
CLOCK = "2026-12-22T00:00:00Z"


@pytest.mark.parametrize("cid,n,ok", CIDS)
def test_contract_fixtures(fixture_rows, cid, n, ok):
    rows = fixture_rows(cid)
    assert len(rows) == n and sum(1 for _, good, _ in rows if good) == ok, rows


@pytest.mark.parametrize("cid,n,ok", CIDS)
def test_c_fixtures_runner_agrees(monkeypatch, root, cid, n, ok):
    monkeypatch.chdir(root)
    m, _ = load_expanded("design")
    ev = run_contract(m, cid)
    assert len(ev) == n and sum(e.ok for e in ev) == ok, [(e.label, e.detail) for e in ev]


@pytest.fixture
def suite(root, tmp_path):
    dst = tmp_path / "wo-suite"
    shutil.copytree(root / "tests/data/t4/wo-suite", dst)
    m, _ = load_expanded(str(dst))
    return dst, m, derive_plan(m)[0]


def heads(text):
    return [l[3:] for l in text.splitlines() if l.startswith("## ")]


def test_generated_order_is_self_contained(suite):
    _, m, p = suite
    for t in p.tasks:
        text = wo.generate_work_order(m, p, t, defaults(), now=CLOCK)
        assert wo.self_contained_check(text, frozenset(m.index)) == [], t
        assert "Test path: " in text and "Generated: " + CLOCK in text


def test_citations_chain_and_deps(suite):
    _, m, p = suite
    text = wo.generate_work_order(m, p, "c-leaf", defaults(), now=CLOCK)
    sec = dict(wo.split_sections(text)[1])
    assert [l for l in sec["Spec Citations"] if l.startswith("- ")] == ["- t1", "- w1"]
    assert "  why chain: t1 -> w1" in sec["Spec Citations"]
    assert any(l.startswith("- `c-dep`: provider task `c-dep`, status frozen") for l in sec["Dependency Contracts"])
    assert "c-washed" not in "\n".join(sec["Dependency Contracts"])


def test_existing_artifact_adds_write_safety_and_files(suite):
    root, m, p = suite
    # artifact paths are relative to the project folder, the folder that holds the suite root (dc-fix6-b)
    (root.parent / "src").mkdir()
    (root.parent / "src" / "leaf.hy").write_text("a\nb\n")
    text = wo.generate_work_order(m, p, "c-leaf", defaults(), now=CLOCK)
    assert "Write Safety" in heads(text)
    row = [l for l in text.splitlines() if l.startswith("| src/leaf.hy")][0].split(" | ")
    assert row[1] == "1-2" and len(row[3]) == 64 and row[4] == row[3][:16]


def test_stub_mode_and_archive_hit(suite, tmp_path):
    _, m, p = suite
    man = defaults()
    man["enforcement"]["chunk-gate"] = "stub"
    text = wo.generate_work_order(m, p, "c-leaf", man, now=CLOCK)
    assert "  - stub: wo-suite/.taskdagger/stubs/c-dep.py" in text
    arch = str(tmp_path / "arch")
    archive_save(arch, m, "c-leaf", [Evidence("c-leaf", "adds one", True, "", None, CLOCK)], now=CLOCK)
    hit = wo.generate_work_order(m, p, "c-leaf", defaults(), archive=arch, now=CLOCK)
    assert "Archive verdict: hit" in hit and "Completion Protocol" in heads(hit)


def test_lint_order_and_skill_variants():
    text = "# Work Order: t\n## Completion Protocol\nx\n## Task\nsee skills/a and SKILL.md\n## Testing Requirements\nTest path: t.py\n"
    codes = sorted((d.code, d.subject) for d in wo.self_contained_check(text))
    assert codes == [("O001", "SKILL.md"), ("O001", "skills/a"), ("O004", "Task")]


def test_split_keeps_h1_and_rejects_other():
    impl, tests = wo.split_adversarial("# Work Order: t\n\n## Fixtures\nf\n## Task\nx\n")
    assert impl.startswith("# Work Order: t") and "## Fixtures" not in impl
    assert "## Fixtures" in tests and "## Task" in tests


def test_gates_save_load_covered_by_integration(root):
    m, _ = load_suite(str(root / "tests/data/t4/gate-suite"))
    assert wo.gate_questions(m, "f-load") == [] and wo.gate_questions(m, "f-decode")[0].code == "O012"


def test_write_refuses_dot_ids(tmp_path):
    for bad in ["../x", ".hidden", "a/b", ""]:
        with pytest.raises(ValueError):
            wo.write_work_order(str(tmp_path), bad, "x")


def test_own_outputs_exempt_only_listed_paths():
    from taskdagger.workorder import self_contained_check
    text = "# Work Order: t\n## Task\nwrite references/a.md and references/b.md\n## Testing Requirements\nTest path: tests/x.py\n## Completion Protocol\nDONE\n"
    assert [d.subject for d in self_contained_check(text, own_outputs=frozenset({"references/a.md"}))] == ["references/b.md"]


def test_spec_citations_carry_why_quote_and_walkthrough(monkeypatch, root):
    import hy  # noqa: F401
    from taskdagger import workorder as wo
    from taskdagger.loader import load_suite
    from taskdagger.plan import derive_plan
    from taskdagger.manifest import defaults
    monkeypatch.chdir(root)
    m = load_expanded("design")[0]
    text = wo.generate_work_order(m, derive_plan(m)[0], "c-wash", defaults(), now="2026-12-22T00:00:00Z")
    cites = text.split("## Spec Citations", 1)[1].split("## Completion Protocol", 1)[0]
    assert "- wt-wash\n  text: " in cites
    assert "why chain: wt-wash -> w-surface" in cites
    assert "type 0 quote: \"Context wash stops when it runs dry\"" in cites
    assert "- sc-gate-wash\n" in cites and "`" not in cites


def test_work_orders_are_the_committed_build_orders(root, monkeypatch):
    """One work-order format (dc-reneg-build7): build/workorders is exactly the generator's output on design/."""
    monkeypatch.chdir(root)
    from taskdagger.manifest import defaults
    from taskdagger.plan import derive_plan
    m, _ = load_expanded("design")
    out = wo_mod().work_orders(m, derive_plan(m)[0], defaults())
    on_disk = {str(q.relative_to(root / "build/workorders")): q.read_text() for q in (root / "build/workorders").rglob("*.md")}
    assert on_disk == out
    assert out["index.md"].startswith("<!-- generated by taskdagger from suite ")


def rule_text(model, rid):
    from taskdagger.model import field
    return str(field(model.index[rid], "text"))


def section(text, name):
    return dict(wo.split_sections(text)[1]).get(name)


def test_v2_sections_carried(monkeypatch, root):
    """Every section v2's template requires is there, generated from the tree, for a real unit."""
    monkeypatch.chdir(root)
    from taskdagger.manifest import defaults
    m, _ = load_expanded("design")
    p = derive_plan(m)[0]
    text = wo.generate_work_order(m, p, "c-stubs", defaults(), now=CLOCK)
    assert section(text, "Mode") == ["validated: every fixture of the contracts above must pass before you report done.", ""]
    acc = "\n".join(section(text, "Acceptance Criteria"))
    assert "`taskdagger --suite design contract-validate ID`" in acc and "f-generate-stub, f-write-stub" in acc
    assert "The tests at tests/t4/test_stubs.py pass" in acc and "You do not edit design/" in acc
    task = section(text, "Task")
    assert "- Yours to create or modify: src/taskdagger/stubs.hy, tests/adapters/stubs.hy, tests/t4/test_stubs.py, tests/data/t4/stub-suite" in task
    assert any(l.startswith("- Shared, read only") and "tests/data/t1/macro-contracts" in l for l in task)
    conv = "\n".join(section(text, "Semantic Conventions"))
    assert "`cv-build-tests` (other): Unit tests run from the project folder" in conv and "`cv-records`" in conv
    assert rule_text(m, "r-work-order-template-6") in conv  # the rule's own wording, from the tree (dc-fix6-b)
    deps = section(text, "Dependency Contracts")
    assert any(l.startswith("  - `f-archive-lookup`: archive-lookup(") for l in deps)
    testing = "\n".join(section(text, "Testing Requirements"))
    assert all(rule_text(m, r) in testing for r in ("r-work-order-template-9", "r-work-order-template-10", "r-work-order-template-11"))
    proto = section(text, "Completion Protocol")
    assert "- STUCK: every blocker you found, not just the first, each with what you tried." in proto
    assert "If the Semantic Conventions name a report file, write the report there." in proto
    assert "Cross-chunk stubs consumed: none" in "\n".join(section(text, "Chunk Context"))


def test_writes_design_task_gets_write_safety(monkeypatch, root):
    monkeypatch.chdir(root)
    from taskdagger.manifest import defaults
    m, _ = load_expanded("design")
    text = wo.generate_work_order(m, derive_plan(m)[0], "m-contracts-to-source", defaults(), now=CLOCK)
    ws = "\n".join(section(text, "Write Safety"))
    assert "You write under design/" in ws and "`taskdagger --suite design expand`" in ws
    assert rule_text(m, "r-work-order-template-12") in ws


def test_wash_section_names_slot_commands_and_groups(suite):
    _, m, p = suite
    text = wo.generate_work_order(m, p, "c-washed", defaults(), now=CLOCK)
    w = "\n".join(section(text, "Wash"))
    assert "The wash slot is preset v2-wash." in w and "> calm down breathe explore the context window" in w
    assert "taskdagger" not in w
    groups = [l for l in section(text, "Wash") if l.startswith("- ")]
    assert groups == ["- " + b for b in wo.parse_template(wo.read_template())[("Wash", "groups")]] and len(groups) == 3
    assert all(g in w for g in ("- A, stuff you actually found", "- B, stuff you looked at and ruled out", "- C, stuff you could not settle"))
    protocol = "\n".join(section(text, "Completion Protocol"))
    assert "Wash before you report, DONE or STUCK alike" in protocol
    assert len([l for l in section(text, "Completion Protocol") if "stuck report" in l.lower()]) == 1


def test_enforced_mode_asks_for_output_and_stub_mode_lists_cross_chunk_stubs(suite):
    _, m, p = suite
    man = defaults()
    man["enforcement"]["mode"] = "enforced"
    man["enforcement"]["chunk-gate"] = "stub"
    text = wo.generate_work_order(m, p, "c-leaf", man, now=CLOCK)
    assert section(text, "Mode")[0].startswith("enforced: every fixture and every test must pass")
    assert "Paste the acceptance commands' output into the report." in section(text, "Completion Protocol")


def test_every_design_order_is_self_contained(monkeypatch, root):
    monkeypatch.chdir(root)
    from taskdagger.manifest import defaults
    m, _ = load_expanded("design")
    p = derive_plan(m)[0]
    known = frozenset(f.id for f in m.forms if f.id)
    for rel, text in wo.work_orders(m, p, defaults()).items():
        if rel != "index.md":
            tid = rel.split("/")[1][:-3]
            assert wo.self_contained_check(text, known, frozenset(p.tasks[tid].artifacts)) == [], tid


def test_work_orders_are_reproducible_and_index_hashes_match(root):
    from taskdagger.manifest import defaults
    from taskdagger.plan import derive_plan
    import hashlib
    m, _ = load_expanded(str(root / "tests/data/t1/macro-contracts"))
    p = derive_plan(m)[0]
    a, b = wo_mod().work_orders(m, p, defaults()), wo_mod().work_orders(m, p, defaults())
    assert a == b
    for rel in ("c-m/f-a.md", "c-m/f-b.md"):
        assert f"`{hashlib.sha256(a[rel].encode()).hexdigest()[:16]}`" in a["index.md"]


def wo_mod():
    import taskdagger.workorder as w
    return w


def test_template_slots_fill_values_and_keep_other_braces():
    t = wo.parse_template("# T\n\n## Mode\n\n### a\n\nx {suite} {nope}\n\nsecond\n\n## Task\n\n### b\n\ny\n")
    assert t == {("Mode", "a"): ["x {suite} {nope}", "second"], ("Task", "b"): ["y"]}
    ctx = {"template": t, "suite": "design", "id": "c-x"}
    assert wo.slots(ctx, "Mode", "a") == ["x design {nope}", "second"]
    assert wo.slot(ctx, "Task", "b") == "y"
    with pytest.raises(KeyError):
        wo.slot(ctx, "Task", "missing")


def test_quoted_citation_fields_are_not_references():
    text = ("# Work Order: t\n## Task\nx\n## Testing Requirements\nTest path: t.py\n## Spec Citations\n- d1\n"
            "  why: Because c-other said so, see src/x.hy and skill/SKILL.md.\n## Completion Protocol\nx\n")
    assert wo.self_contained_check(text, frozenset({"d1", "c-other"})) == []
    bare = text.replace("  why: Because", "Because")
    assert {d.code for d in wo.self_contained_check(bare, frozenset({"d1", "c-other"}))} == {"O001", "O002"}
