"""Independent review r4 repros (vocab, t2-lint, freeze check bodies, maturity). Each is expected to FAIL until fixed."""
import pytest
import hy  # noqa: F401
from taskdagger.loader import load_texts
from taskdagger import lint_refs, lint_layers, lint_terms, lint_contract, lint_coverage, lint
from taskdagger import freeze_fields

H = '(suite s :title "t" :version "1" :status draft) '


def model(text):
    return load_texts({"s.tdg": H + text})[0]


def codes(mod, text, *a):
    return [(d.code, d.subject) for d in mod.check(model(text), *a)]


def test_reserved_word_in_nested_string_field():
    # c-lint-terms L304: "a reserved word appears as a token in an id, a term or ANY string field".
    # Strings inside nested forms (interface :description, :invariants) are never scanned.
    got = codes(lint_terms, '(contract c-a :level function :maturity provisional '
                            ':interface (interface :description "uses chl here" :invariants ("chl again")))')
    assert ("L304", "c-a") in got


def test_lint_l405_and_gate_c205_agree_on_error_fixture():
    # L405 counts a fixture whose expected-output holds a Diagnostic as the error case, so this frozen
    # function is lint-clean; the freeze gate's C205 demands :expected-error for the same obligation.
    # Real case: design f-refs-check (frozen, diagnostics-only fixtures) gets C205 from check-preconditions.
    text = ('(contract f-a :level function :maturity provisional :interface (interface :signature "f()" '
            ':description "d" :side-effects (none)) :fixtures ((fixture "ok" :input (:x 1) :expected-output ()) '
            '(fixture "bad" :input (:x 2) :expected-output ((Diagnostic :code "X" :severity error)))))')
    frozen = text.replace(":maturity provisional", ":maturity frozen")
    assert codes(lint_contract, frozen) == []  # lint: obligation met
    m = model(text)
    assert [d.code for d in freeze_fields.check_preconditions(m, "f-a")] == []  # gate: C205


@pytest.mark.parametrize("mod", [lint_refs, lint_layers, lint_terms, lint_contract], ids=lambda m: m.__name__)
def test_check_rejects_non_model_with_typeerror(mod):
    # t2-lint header: "Every public function here raises TypeError when its model argument is not a Model."
    with pytest.raises(TypeError):
        mod.check(5)


def test_lint_rejects_non_model_with_typeerror():
    with pytest.raises(TypeError):
        lint.lint(5)


def test_ref_subjects_name_the_real_field():
    # c-lint-refs: subject 'HEAD ID :field' naming the referring field; code uses pseudo-fields
    # :sequence / :refs / :contains instead of :ordering / :references / :hierarchy.
    got = codes(lint_refs, '(contract c-a :level module :maturity provisional :hierarchy (contains f-a) '
                           ':ordering (sequence f-a f-zz)) (contract f-a :level function :maturity provisional)')
    assert ("L101", "contract c-a :ordering") in got


def test_orderings_of_different_parents_are_not_one_cycle():
    # L408: "one id ordered before itself by nested sequence steps". Code unions every contract's
    # precedence edges into one graph, so two parents ordering shared ids differently is a false cycle.
    got = codes(lint_contract,
                '(contract c-m :level module :maturity provisional :hierarchy (contains f-a f-b) :ordering (sequence f-a f-b)) '
                '(contract c-n :level module :maturity provisional :hierarchy (contains f-a f-b) :ordering (sequence f-b f-a)) '
                '(contract f-a :level function :maturity provisional) (contract f-b :level function :maturity provisional)')
    assert [c for c in got if c[0] == "L408"] == []


def test_gate_and_lint_agree_on_fixture_file():
    # L405 counts (fixture-file ...) as both output and error fixture; check-preconditions ignores it (C204, C205).
    text = ('(contract f-a :level function :maturity provisional :interface (interface :signature "f()" '
            ':description "d" :side-effects (none)) :fixtures ((fixture-file "fx/f-a.tdg")))')
    assert codes(lint_contract, text.replace("provisional", "frozen")) == []
    assert [d.code for d in freeze_fields.check_preconditions(model(text), "f-a")] == []
