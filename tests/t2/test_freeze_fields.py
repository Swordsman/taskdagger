"""c-freeze-fields: fixtures (both runners) plus edge cases."""
import pytest

from taskdagger.fixtures import run_contract
from taskdagger.freeze_fields import (check_cross_ref, check_filter, check_fixture_form, check_ports,
                                      check_preconditions, field_set)
from taskdagger.loader import load_texts
from taskdagger.expand import load_expanded

CIDS = [("f-check-preconditions", 6), ("f-check-fixture-form", 5), ("f-check-cross-ref", 5),
        ("f-check-field-backing", 3), ("f-check-filter", 4), ("f-check-ports", 3)]


def model(text):
    return load_texts({"s.tdg": text})[0]


def codes(diags):
    return sorted((d.code, d.subject) for d in diags)


@pytest.mark.parametrize("cid,n", CIDS)
def test_contract_fixtures(fixture_rows, cid, n):
    rows = fixture_rows(cid)
    assert len(rows) == n and all(ok for _, ok, _ in rows), rows


@pytest.mark.parametrize("cid,n", CIDS)
def test_c_fixtures_runner_agrees(monkeypatch, root, cid, n):
    monkeypatch.chdir(root)
    m, _ = load_expanded("design")
    ev = run_contract(m, cid)
    assert len(ev) == n and all(e.ok for e in ev), [(e.label, e.detail) for e in ev]


def test_field_set_shapes():
    m = model('(contract a :level function :maturity provisional :interface (interface :signature (-> (bundle :x Int) (bundle :y Int | r)))) '
              '(contract b :level function :maturity provisional :interface (interface :signature (bundle :p Str | r))) '
              '(contract c :level function :maturity provisional :interface (interface :signature "f()")) '
              '(contract d :level function :maturity provisional)')
    assert [field_set(m.index[k]) for k in "abcd"] == [["y"], ["p"], None, None]


def test_preconditions_observed_and_broken_are_freezable_frozen_is_not():
    # dc-fix6-A: a broken contract freezes again after renegotiation (freeze-contract performs broken -> provisional).
    base = ('(contract c-a :level function :maturity {} :interface (interface :description "d" :signature "f" :side-effects (none)) '
            ':fixtures ((fixture "h" :input () :expected-output 1) (fixture "e" :input () :expected-error E)))')
    assert check_preconditions(model(base.format("observed")), "c-a") == []
    assert check_preconditions(model(base.format("broken")), "c-a") == []
    assert codes(check_preconditions(model(base.format("frozen")), "c-a")) == [("C206", "c-a")]


def test_fixture_form_neither_expectation_and_bad_error_list():
    m = model('(contract c-a :level function :maturity provisional :fixtures ((fixture "n" :input ()) (fixture "e" :input () :expected-error (E 1))))')
    assert codes(check_fixture_form(m, "c-a")) == [("C241", "c-a fixture n"), ("C242", "c-a fixture e")]


def test_cross_ref_extra_own_field_flagged():
    m = model('(contract t :level function :maturity frozen :interface (interface :signature (bundle :a Str))) '
              '(contract c :level function :maturity provisional :interface (interface :signature (bundle :a Str :b Str) :invariants ("identical to t")))')
    assert codes(check_cross_ref(m, "c")) == [("C211", "c :b")]


def test_filter_transient_field_exempt_and_unknown_target():
    m = model('(contract f :level function :maturity frozen :interface (interface :signature "s" :invariants ("accepts a"))) '
              '(contract c :level function :maturity provisional :interface (interface :signature (bundle :a Str :tmp Str) '
              ':invariants ("passes filter f" "passes filter g" "transient tmp")))')
    assert codes(check_filter(m, "c")) == [("C210", "c g")]


def test_ports_to_side_checked_against_in_bundle():
    m = model('(contract a :level function :maturity provisional :interface (interface :signature (-> (bundle :x Int) (bundle :y Int)))) '
              '(contract b :level function :maturity provisional :interface (interface :signature (-> (bundle :y Int) (bundle :z Int)))) '
              '(contract p :level project :maturity provisional :references (refs (bind (from a :port y) (to b :port z))))')
    assert codes(check_ports(m, "b")) == [("C255", "b :z")]
    assert check_ports(m, "a") == []


def test_json_input_needs_injected_predicate():
    """dc-json-ban: without the bridge's predicate no (json ...) input passes; with it, the predicate decides."""
    import hy
    from taskdagger import freeze_fields as ff
    is_input_form_ok = getattr(ff, hy.mangle("input-form-ok?"))
    from taskdagger.reader import read_text
    node = lambda t: read_text(t)[0]
    assert is_input_form_ok(node('(:a 1)'))
    assert not is_input_form_ok(node('(json "{}")'))
    accept_all = lambda n: True
    assert is_input_form_ok(node('(json "{}")'), accept_all)
    assert not is_input_form_ok(node('(json "[1]")'), lambda n: False)
    assert "import json" not in open(ff.__file__.replace(".py", ".hy") if ff.__file__.endswith(".py") else ff.__file__).read()
