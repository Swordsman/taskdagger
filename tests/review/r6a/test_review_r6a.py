"""Independent review r6a repros (tiers t0, t1, t2: reader, base, expand, loader, tree, pack, lint, freeze).
Each is expected to FAIL until fixed; see build/review/r6a.md."""
import os
import subprocess
import sys
from pathlib import Path

import pytest
import hy

from taskdagger.loader import load_texts, load_suite
from taskdagger.expand import collect_macros, expand_tree, load_expanded
from taskdagger.tree import read_root
from taskdagger.pack import pack_tree
from taskdagger.nodes import Sym
from taskdagger.writer import write_canonical, WriteError
from taskdagger.lint import lint
from taskdagger import lint_rules
from taskdagger.freeze import freeze_check
from taskdagger.freeze_assembly import freeze_hash
import taskdagger.lint_expansion as LX

ROOT = Path(__file__).resolve().parents[3]
H = '(suite s :title "t" :version "1" :status draft :contains ("m.tdg"))'
LEAF = '(macro leaf (id) :doc "d" `(contract ~id :level function :maturity provisional))'


def suite_dir(tmp_path, suite, files):
    (tmp_path / "suite.tdg").write_text(suite + "\n")
    for name, text in files.items():
        p = tmp_path / name
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(text + "\n")
    return str(tmp_path)


def expand_codes(member):
    m, _ = load_texts({"s.tdg": H, "m.tdg": member})
    table, _ = collect_macros(m)
    return [d.code for d in expand_tree(m, table).diagnostics]


def test_macro_body_with_brackets_expands():
    # c-base: "Macro bodies are ordinary Hy; quasiquote, unquote, brackets ... are all allowed."
    # A macro using let (a bracket binding vector) crashes expand-tree with WriteError W003 from suite-digest.
    member = '(macro leaf (id) :doc "d" (let [x id] `(contract ~x :level function :maturity provisional))) (leaf f-a)'
    assert expand_codes(member) == []


def test_expansion_dir_may_not_be_the_root_or_escape(tmp_path):
    # An (expansion :dir ".") makes EXP the suite root: expand then overwrites source m.tdg and removes suite.tdg.
    # A dir "../x" writes outside the root. read-root accepts both without M009.
    root = suite_dir(tmp_path, '(suite s :title "t" :version "1" :status draft :contains ("m.tdg") :expansion (expansion :dir "."))',
                     {"m.tdg": '(open-question oq :text "q" :by inferred) ' + LEAF + ' (leaf f-a)'})
    _, diags = read_root(root)
    assert "M012" in [d.code for d in diags]  # dc-fix6-A: a new code for a bad generated or records dir
    _, _, outputs, _ = LX.expected_outputs(root)
    assert "m.tdg" not in outputs  # expansion output must never land on a source file


def test_pack_carries_hy_source(tmp_path):
    # Principle: a pack command emits the whole tree as one literal file. With the default :reader hy, a macro
    # written with backtick (the f-expand-tree "quasiquote macro compiles" fixture) makes pack-tree raise R006.
    root = suite_dir(tmp_path, H, {"m.tdg": LEAF + " (leaf f-a)"})
    assert pack_tree(root).startswith("(taskdagger-pack")


def test_expanded_forms_are_vocab_and_id_checked(tmp_path):
    # load-expanded drops load-forms' diagnostics of the expanded model: a macro emitting a misspelled field
    # (:maturty, V006) and the same id twice (M001) gives no diagnostic at all, and lint is silent too.
    bad = '(macro leaf (id) :doc "d" `(contract ~id :level function :maturty provisional))'
    root = suite_dir(tmp_path, H, {"m.tdg": '(open-question oq :text "q" :by inferred) ' + bad + ' (leaf f-a) (leaf f-a)'})
    model, diags = load_expanded(root)
    _, ldiags = lint(model, load_diagnostics=diags)
    found = {d.code for d in list(diags) + list(ldiags)}
    assert {"V006", "M001"} <= found


def test_cycle_through_nested_call_is_x002():
    # X002 promises cycle detection, but expand-children restarts the stack: a macro whose base-form output
    # holds the same call recurses until RecursionError (surfacing as a Hy LexException without .code).
    member = '(macro a (x) :doc "d" `(contract ~x :level function :maturity provisional :doc (a ~x))) (a f-a)'
    assert "X002" in expand_codes(member)


def test_growing_expansion_terminates():
    # A macro whose call grows each step, (g x) -> (g (x)), never repeats a canonical text, so expand-node loops
    # forever. Run in a subprocess with a timeout; a finished run with a diagnostic is the fix.
    code = ("import hy, sys; sys.path[:0]=['src','.']\n"
            "from taskdagger.loader import load_texts\n"
            "from taskdagger.expand import collect_macros, expand_tree\n"
            "m,_=load_texts({'s.tdg':'(suite s :title \"t\" :version \"1\" :status draft)'"
            ",'x.tdg':'(macro g (x) :doc \"d\" `(g (~x))) (g 1)'})\n"
            "t,_=collect_macros(m); print([d.code for d in expand_tree(m,t).diagnostics])\n")
    try:
        out = subprocess.run([sys.executable, "-c", code], cwd=ROOT, capture_output=True, text=True, timeout=90)
    except subprocess.TimeoutExpired:
        out = None
    assert out is not None and out.returncode == 0


def test_macro_error_is_a_diagnostic():
    # A project macro called with the wrong arity raises a Hy macro-expansion TypeError out of expand-tree
    # (and so out of load-expanded, lint and every CLI command) instead of one diagnostic for that form.
    member = LEAF + " (leaf f-a f-b) (leaf f-c)"
    assert expand_codes(member) != []


def test_reader_canonical_on_a_continuation_line(tmp_path):
    # c-loader: source is read by the root's :reader. root-reader ignores the parsed root and matches
    # '(suite ... :reader canonical' on ONE line of suite.tdg text, so a multi-line suite form reads as Hy.
    root = suite_dir(tmp_path, '(suite s :title "t" :version "1" :status draft\n  :reader canonical :contains ("a.tdg"))',
                     {"a.tdg": '(why w1 :term a :text "x" :by inferred :aspirational [true])'})
    _, diags = load_suite(root)
    assert "R006" in [d.code for d in diags]


def test_contract_checks_are_run():
    # vocab contract :checks = "Runnable predicates that hold for this contract (c-base run-check)". Nothing calls
    # run-check: lint has no rule set for it and the freeze gate skips :checks, so a false predicate freezes.
    text = (H.replace(' :contains ("m.tdg")', '') +
            ' (contract c-a :level function :maturity provisional :meta (meta :parties (parties :provider t-a :consumers (t-b)))'
            ' :review (review :by "t-b" :at "2026-12-22")'
            ' :interface (interface :description "d" :signature "f() -> int" :side-effects (none)'
            ' :checks ((check never :of c-a false)))'
            ' :fixtures ((fixture "h" :input () :expected-output 1) (fixture "e" :input (:x 1) :expected-error ValueError)))')
    # :checks is an interface field (vocab core.tdg); written there the check loads with no V006.
    m, diags = load_texts({"s.tdg": text})
    assert diags == []
    report = freeze_check(m, "c-a")
    _, ldiags = lint(m)
    assert not report.ok and any("never" in (d.subject or "") for d in ldiags)


def test_freeze_hash_sees_description_and_task_changes():
    # 09:48: contracts are LOCKED TO THE SPEC and the freeze hashes the expanded output. Decided (dc-fix6-A, S2): the
    # freeze records two digests, the v2 replay key (freeze-hash, unchanged by prose) and a content digest over the whole
    # expanded contract, so a source edit to :description or the task's artifacts of a frozen contract is drift.
    from taskdagger.expand import expanded, content_digest

    def src(desc, art):
        return ('(macro unit (id desc art) :doc "d" `(contract ~id :level function'
                ' :interface (interface :description ~desc :signature "f()" :side-effects (none))'
                ' :task (task :kind build :test-path "t.py" :artifacts (~art))))'
                f' (unit f-a "{desc}" "{art}")')
    replay, content = [], []
    for desc, art in (("adds two numbers", "a.hy"), ("deletes the database", "b.hy")):
        m, _ = load_texts({"s.tdg": H, "m.tdg": src(desc, art)})
        replay.append(freeze_hash(m, "f-a").full)
        xm, _ = expanded(m)
        content.append(content_digest(xm.index["f-a"].node))
    assert replay[0] == replay[1] and content[0] != content[1]


def test_convention_why_must_be_traced():
    # 10:21 safeguard 3: lint flags any convention without a TRACED why (to type 0 or a real project need).
    # L521 only checks that :why is non-blank, so an untraced word passes.
    from taskdagger import lint_provenance
    m, _ = load_texts({"s.tdg": H.replace(' :contains ("m.tdg")', '') +
                       ' (convention cv1 :kind other :rule "r" :applies-to () :why "x" :by inferred)'})
    assert "L521" in [d.code for d in lint_provenance.check(m)]


def test_writer_refuses_symbols_hy_reads_as_numbers():
    # c-writer: a Sym must not read as a number. Sym('+1') and Sym('NaN') are written, but Hy reads them back as
    # Integer and Float, so c-base eval (node->model reads canonical text with Hy) changes their kind.
    for text in ("+1", "NaN"):
        with pytest.raises(WriteError):
            write_canonical(Sym(text))


def test_no_trace_form_gives_no_l531():
    # c-lint-rules: "A suite with no trace form gives no L530 to L532." A rule with :v2 still gets L531.
    m, _ = load_texts({"s.tdg": H.replace(' :contains ("m.tdg")', '') +
                       ' (template t1 :path "d.md" (section "A" (rules)))'
                       ' (rule r1 :text "x" :roles (type1) :in t1 :section "A" :status restored :v2 ("V2-a-1") :by inferred)'})
    assert [d.code for d in lint_rules.check(m)] == []
