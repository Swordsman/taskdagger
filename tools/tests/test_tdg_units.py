import re
from collections import Counter

from check_tdg import parse
from tdg_units import ROOT, before, build_units, form_spans, load_design, requires, write

D = load_design(ROOT)
U = build_units(D)
BY = {u["id"]: u for u in U}


def test_form_spans_skip_strings_and_comments():
    t = '; (x\n(a "(" ;)\n b)\n(c)'
    assert [t[a:b] for a, b in form_spans(t)] == ['(a "(" ;)\n b)', "(c)"]


def test_write_round_trips_reader_values():
    src = '(a :k "q\\"\\n" -3 (b))'
    assert write(parse(src)[0]) == src


def test_unit_counts_match_gate_sweep():
    """The derived unit count equals the generated gate sweep's build-units row (design/gate-sweep.md)."""
    row = re.search(r"^\| build units \| (\d+) \|$", (ROOT / "design" / "gate-sweep.md").read_text(), re.M)
    assert row and len(U) == int(row[1])
    assert Counter(u["kind"] for u in U) == {"build": 63, "docs": 14, "integration": 10, "scaffold": 1, "verification": 2}


def test_every_tier_ends_in_its_integration_task():
    last = {}
    for u in U:
        last[u["tier"]] = u
    assert all(u["kind"] == "integration" for u in last.values())


def test_each_path_has_exactly_one_owner():
    owned = [p for u in U for p in u["owns"]]
    assert len(owned) == len(set(owned))


def test_leaves_folded_into_their_unit():
    assert BY["c-reader"]["provides"] == ["c-reader", "f-read-text", "f-read-file"]
    assert "tests/adapters/nodes.hy" in BY["c-nodes"]["owns"]


def test_requires_only_strictly_earlier_units():
    for u in U:
        assert all(before(r, u) for r in requires(D, U, u))


def test_integration_requires_whole_tier():
    tier = {u["id"] for u in U if u["tier"] == "c-t0" and u["id"] != "i-t0"}
    assert tier <= {r["id"] for r in requires(D, U, BY["i-t0"])}


def test_docs_task_requires_doclint():
    assert "c-doclint" in {r["id"] for r in requires(D, U, BY["d-skill"])}
