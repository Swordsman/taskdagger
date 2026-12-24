"""c-lint-contract: fixtures (both runners) plus rule edge cases."""
import pytest

from taskdagger.fixtures import run_contract
from taskdagger.loader import load_texts
from taskdagger.expand import load_expanded
from taskdagger.lint_contract import bundle_fields, check, level_rank, ordering_steps
from taskdagger.reader import read_text

HDR = '(suite s :title "t" :version "1" :status draft) '
CIDS = [("f-contract-check", 21), ("f-level-rank", 2), ("f-bundle-fields", 3), ("f-ordering-steps", 2)]


def codes(text, only=None):
    m, _ = load_texts({"s.tdg": HDR + text})
    return sorted((d.code, d.subject) for d in check(m) if only is None or d.code in only)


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


def test_level_rank_order():
    assert [level_rank(x) for x in ("project", "module", "class", "function")] == [4, 3, 2, 1]


def test_bundle_fields_out_side_and_non_arrow():
    sig = read_text("(-> (bundle :a Int) (bundle :c Int :d Str | r))")[0]
    assert bundle_fields(sig, "out") == ["c", "d"]
    assert bundle_fields(read_text("(-> (bundle :a Int) Str)")[0], "in") is None


def test_ordering_steps_seq_and_gate_flatten():
    s = read_text("(sequence a (seq b c) (gate (maturity x frozen) d (par e f)))")[0]
    assert ordering_steps(s) == [["a"], ["b"], ["c"], ["d"], ["e", "f"]]


def test_reference_stranger_and_duplicate_child():
    out = codes('(contract c-m :level module :maturity provisional :hierarchy (contains f-a f-b) '
                ':ordering (sequence f-a f-b f-a) :references (refs (bind (from f-q :port x) (to f-b :port y)))) '
                '(contract f-a :level function :maturity provisional) (contract f-b :level function :maturity provisional)',
                only={"L401", "L402", "L408"})
    assert ("L401", "c-m :references") in out and ("L402", "c-m") in out
    assert ("L408", "f-a") in out  # f-a ordered before itself


def test_fan_in_with_merge_is_clean():
    out = codes('(contract c-m :level module :maturity provisional :hierarchy (contains f-a f-b f-c) '
                ':ordering (sequence (par f-a f-b) f-c) :references (refs (bind (from f-a :port x) (to f-c :port y)) '
                '(bind (from f-b :port x) (to f-c :port y)) (merge-into (to f-c :port y) (from f-a :port x) :strategy union))) '
                '(contract f-a :level function :maturity provisional) (contract f-b :level function :maturity provisional) '
                '(contract f-c :level function :maturity provisional)', only={"L411"})
    assert out == []


def test_ratified_and_integration_skip_fixture_obligation():
    out = codes('(contract f-a :level function :maturity frozen :provenance (provenance :source-file "a" :commit "c" '
                ':extractor "e" :extracted-at "t" :ratification "ok")) '
                '(contract i-a :level function :maturity frozen :task (task :kind integration :test-path "t" :artifacts ()))',
                only={"L405"})
    assert out == []


def test_diagnostic_output_counts_as_error_case():
    out = codes('(contract f-a :level function :maturity frozen :fixtures ((fixture "ok" :input () :expected-output ()) '
                '(fixture "bad" :input () :expected-output ((Diagnostic :code "X" :severity error)))))', only={"L405"})
    assert out == []


def test_module_cannot_contain_project_but_may_nest_modules():
    t = ('(contract c-t :level module :maturity provisional :hierarchy (contains c-n c-o)) '
         '(contract c-n :level module :maturity provisional :hierarchy (contains f-a)) '
         '(contract c-o :level module :maturity provisional) (contract f-a :level function :maturity provisional)')
    assert codes(t, only=("L406", "L415")) == []


def test_function_child_of_function_still_l406():
    t = ('(contract f-p :level function :maturity provisional :hierarchy (contains f-a)) '
         '(contract f-a :level function :maturity provisional)')
    assert codes(t, only=("L406",)) == [("L406", "f-a")]


def test_oversized_build_unit_warned():
    kids = " ".join(f"f-{i}" for i in range(11))
    t = f"(contract c-m :level module :maturity provisional :hierarchy (contains {kids})) " + " ".join(
        f"(contract f-{i} :level function :maturity provisional)" for i in range(11))
    assert codes(t, only=("L415",)) == [("L415", "c-m")]
