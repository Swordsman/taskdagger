"""Independent review r6d: end-to-end user journey with the installed CLI, following the generated skill docs.

Each test states the documented or ruled behaviour and is expected to FAIL until the finding is fixed.
Findings and transcript: build/review/r6d.md.
"""
import os
import pathlib
import subprocess
import sys

import pytest

HERE = pathlib.Path(__file__).resolve().parent
PKG = HERE.parents[2]
SKILL = PKG / "skill"
LEGACY = PKG / "tests" / "data" / "t5" / "legacy" / "dag.json"
sys.path.insert(0, str(HERE))
from proj_data import FILES  # noqa: E402

BRIEF = ('(intent-brief ib1 :thesis "A tiny text stats library." :problem "People need word and line counts." '
         ':solution-shape "One module." :success-criteria ("words of a b is 2") :non-goals ("Unicode"))\n')


def td(*args, cwd):
    """Run the installed CLI (python -m taskdagger is documented as the same command)."""
    p = subprocess.run([sys.executable, "-m", "taskdagger", *args], cwd=str(cwd), capture_output=True, text=True,
                       timeout=300)
    return p.returncode, p.stdout + p.stderr


def write(root, files):
    for rel, text in files.items():
        f = root / rel
        f.parent.mkdir(parents=True, exist_ok=True)
        f.write_text(text, encoding="utf-8")


@pytest.fixture
def proj(tmp_path):
    """The journey project: contracts c-words and c-lines are calls of the project macro `counter`."""
    write(tmp_path, FILES)
    rc, out = td("--suite", "design", "expand", cwd=tmp_path)
    assert rc == 0, out
    return tmp_path


def s(*a):
    return ("--suite", "design") + a


# ---------------------------------------------------------------- blockers


def test_edit_after_freeze_contract_is_drift(proj):
    # S2: once freeze-contract has frozen a macro-call contract, any edit to its expansion is CC008 and the
    # contract is stamped broken until renegotiated; freeze-contract after the fix re-freezes it.
    rc, out = td(*s("freeze-contract", "c-words"), cwd=proj)
    assert rc == 0, out
    core = proj / "design/modules/core.tdg"
    core.write_text(core.read_text().replace('"Counts words."', '"Counts the words of a text."'))
    rc, out = td(*s("verify-hashes"), cwd=proj)
    assert rc == 1 and "CC008" in out and "c-words" in out, out
    rc, out = td(*s("--sexp", "contracts"), cwd=proj)
    assert "broken" in out, out
    rc, out = td(*s("freeze-contract", "c-words"), cwd=proj)
    assert rc == 0, out
    rc, out = td(*s("verify-hashes"), cwd=proj)
    assert rc == 0, out

def test_freeze_contract_freezes_a_macro_call_contract(proj):
    # 09:48 ruling: contracts are macro expansions of the one tree, and the freeze locks them.
    # freeze-contract refuses every contract written as a project macro call (CC010).
    rc, out = td(*s("freeze-contract", "c-words"), cwd=proj)
    assert rc == 0, out


def test_edit_after_hand_freeze_of_macro_contract_is_caught(proj):
    # Decided (dc-fix6-A, S1): maturity lives in the freeze record, so `frozen` written in the call by hand is X009,
    # an error every command reports, and the contract stays provisional; the edit after it is then refused too.
    core = proj / "design/modules/core.tdg"
    core.write_text(core.read_text().replace("(counter c-words provisional", "(counter c-words frozen"))
    td(*s("expand"), cwd=proj)
    core.write_text(core.read_text().replace('"words(text: str) -> int"', '"words(text: str, sep: str) -> int"'))
    td(*s("expand"), cwd=proj)
    rc, out = td(*s("verify-hashes"), cwd=proj)
    assert rc == 1 and "c-words" in out and "error" in out, out


def test_skill_docs_teach_contracts_as_macro_calls():
    # 09:48 ruling: no hand-written contract files. orchestrator.md step 1 still says to write every module
    # contract under design/contracts/, and no skill doc shows a (macro ...) definition or a macro call.
    orch = (SKILL / "references/orchestrator.md").read_text()
    docs = "".join(p.read_text() for p in (SKILL / "references").glob("*.md")) + (SKILL / "SKILL.md").read_text()
    assert "Write every module contract under `design/contracts/`" not in orch
    assert "(macro " in docs


def test_to_sexpr_output_is_a_loadable_buildable_suite(tmp_path):
    # SKILL.md "I have a dag.json": to-sexpr, validate, freeze, build. The output puts every form in the file
    # that holds the suite form, which the loader refuses (M007) when it is suite.tdg.
    rc, out = td("to-sexpr", str(LEGACY), "--out", "suite.tdg", cwd=tmp_path)
    assert rc == 0, out
    rc, out = td("contracts", cwd=tmp_path)
    assert "M007" not in out, out


def test_converted_suite_can_init_state(tmp_path):
    # Rewritten for dc-fix6-D: to-sexpr --out writes the root plus one member, so no hand split is needed; the
    # converter's project id project:NAME is written to run state and read back (store encode-key).
    rc, out = td("to-sexpr", str(LEGACY), "--out", "suite.tdg", cwd=tmp_path)
    assert rc == 0, out
    rc, out = td("init", cwd=tmp_path)
    assert rc == 0, out
    rc, out = td("status", "--sexp", cwd=tmp_path)
    assert rc == 0 and '"project:legacy-p"' in out, out


def test_legacy_dag_init(tmp_path):
    (tmp_path / "dag.json").write_text(LEGACY.read_text())
    rc, out = td("--dag", "dag.json", "init", cwd=tmp_path)
    assert rc == 0, out


def test_scaffold_lint_fails_on_hand_edited_generated_doc(tmp_path):
    # 09:48/09:52 rulings: generated docs come from the tree and lint fails on a hand edit. The scaffold declares
    # no :views or :outputs, so in a new project only render-docs --check sees it; lint stays clean.
    (tmp_path / "brief.tdg").write_text(BRIEF)
    td("scaffold", "brief.tdg", "p", cwd=tmp_path)
    d = tmp_path / "p"
    td(*s("render-docs"), cwd=d)
    m = d / "design/docs/mission.md"
    m.write_text(m.read_text() + "hand edit\n")
    rc, out = td(*s("lint"), cwd=d)
    assert rc == 1, out


# ---------------------------------------------------------------- majors

def test_commands_run_from_the_scaffold_dir(tmp_path):
    # design-phase.md: "Commands run from DIR; when design/ exists, only .tdg files under it are suite input."
    (tmp_path / "brief.tdg").write_text(BRIEF)
    td("scaffold", "brief.tdg", "p", cwd=tmp_path)
    rc, out = td("lint", cwd=tmp_path / "p")
    assert rc == 0 and "L501" not in out, out


def test_evidence_path_is_relative_to_the_working_dir(proj):
    # The work order: "Run every command from the project folder"; ev/ok.tdg there is CE004 (resolved under design/).
    (proj / "ev").mkdir()
    (proj / "ev/ok.tdg").write_text('(evidence :contract c-words :label "t" :ok true :detail "ok")\n')
    td(*s("init"), cwd=proj)
    td(*s("start", "c-words"), cwd=proj)
    rc, out = td(*s("report-done", "c-words", "--evidence", "ev/ok.tdg"), cwd=proj)
    assert rc == 0, out


def test_lint_reports_vocab_errors_other_commands_refuse(proj):
    # lint is the exit gate; a term with a bad :cat passes lint but every model command fails V005.
    spec = proj / "design/spec.tdg"
    spec.write_text(spec.read_text().replace("(term word :cat component", "(term word :cat domain"))
    td(*s("expand"), cwd=proj)
    rc_c, out_c = td(*s("contracts"), cwd=proj)
    assert "V005" in out_c
    rc, out = td(*s("lint"), cwd=proj)
    assert rc == 1 and "V005" in out, out


def test_lint_reports_orphan_tdg(proj):
    (proj / "design/ev").mkdir()
    (proj / "design/ev/x.tdg").write_text('(evidence :contract c-words :label "t" :ok true :detail "")\n')
    rc_c, out_c = td(*s("status"), cwd=proj)
    assert "M010" in out_c
    rc, out = td(*s("lint"), cwd=proj)
    assert rc == 1 and "M010" in out, out


def test_work_order_on_scaffolded_project_exits_zero(proj):
    # O002 false positives: phase id `design` (scaffold) vs the fixed text "design/", and `ib1` in a :source string.
    rc, out = td(*s("work-order", "c-words"), cwd=proj)
    assert rc == 0 and "O002" not in out, out


def test_report_done_refuses_evidence_for_another_contract(proj):
    (proj / "ev").mkdir()
    (proj / "ev/w.tdg").write_text('(evidence :contract c-words :label "t" :ok true :detail "ok")\n')
    td(*s("init"), cwd=proj)
    td(*s("start", "c-lines"), cwd=proj)
    rc, out = td(*s("report-done", "c-lines", "--evidence", "ev/w.tdg"), cwd=proj)
    assert rc == 1, out


def test_pack_unpack_keeps_freeze_records(proj, tmp_path):
    rc, out = td(*s("freeze-contract", "i-stats"), cwd=proj)
    assert rc == 0, out
    td(*s("expand"), cwd=proj)
    pack = tmp_path / "all.pack"
    td(*s("pack", "--out", str(pack)), cwd=proj)
    out_dir = tmp_path / "un"
    td(*s("unpack", str(pack), "--out", str(out_dir)), cwd=proj)
    td("expand", cwd=out_dir)
    # Under dc-fix6-A (S1) a contract with no freeze record is provisional, so CC009 no longer shows the loss; the
    # loss is that i-stats is no longer frozen after the round trip.
    rc, out = td("--sexp", "contracts", cwd=out_dir)
    assert '"i-stats"' in out and "frozen" in out, out


def test_bridge_round_trip_keeps_contract_identity(proj, tmp_path):
    # tdg -> dag.json -> tdg drops signature, entry, side effects, review and :for; the hash changes, so the
    # archive misses. (from-sexpr also takes neither a multi-file suite nor a pack: one hand-made file is used.)
    d = proj / "design"
    exp = (d / "expanded/modules/core.tdg").read_text()
    body = "".join((d / f).read_text() for f in ("mission.tdg", "spec.tdg", "plan.tdg")) + exp
    one = tmp_path / "w"
    one.mkdir()
    (one / "suite.tdg").write_text('(suite ib1-suite :title "t" :version "0.1.0" :status draft)\n' + body)
    rc, out = td("from-sexpr", "suite.tdg", "--out", str(tmp_path / "dag.json"), cwd=one)
    assert rc == 0, out
    rt = tmp_path / "rt"
    rt.mkdir()
    rc, out = td("to-sexpr", str(tmp_path / "dag.json"), "--out", "suite.tdg", cwd=rt)
    assert rc == 0, out
    text = (rt / "suite.tdg").read_text() + (rt / "suite-forms.tdg").read_text()
    assert '"words(text: str) -> int"' in text and "tests.adapters.stats:words" in text, text[:800]
    # contract identity: the replay key of c-words is the same before and after the round trip
    rc1, h1 = td(*s("contract-hash", "c-words"), cwd=proj)
    rc2, h2 = td("contract-hash", "c-words", cwd=rt)
    assert rc1 == 0 and rc2 == 0 and h1 == h2, (h1, h2)
    # from-sexpr also takes the multi-file suite in place and a pack (dc-fix6-D)
    assert td("from-sexpr", "design/suite.tdg", cwd=proj)[0] == 0
    td(*s("pack", "--out", str(tmp_path / "p.pack")), cwd=proj)
    assert td("from-sexpr", str(tmp_path / "p.pack"), cwd=proj)[0] == 0


def test_dag_mode_inside_a_suite_does_not_read_suite_state(proj):
    # --dag FILE run inside a suite dir syncs that suite's run state into the legacy view: status counts the
    # suite's completed tasks as legacy tasks.
    (proj / "ev").mkdir()
    (proj / "ev/w.tdg").write_text('(evidence :contract c-words :label "t" :ok true :detail "ok")\n')
    for c in (("init",), ("start", "c-words"), ("report-done", "c-words", "--evidence", "ev/w.tdg"),
              ("complete", "c-words")):
        rc, out = td(*s(*c), cwd=proj)
        assert rc == 0, out
    rc, out = td("--dag", str(LEGACY), "status", cwd=proj / "design")
    assert "S027" not in out, out


def test_skill_docs_say_where_the_manifest_lives():
    # wash.md: "The manifest's wash.slot picks what fills it" but no doc names the manifest file or the slot syntax.
    docs = "".join(p.read_text() for p in (SKILL / "references").glob("*.md"))
    assert "manifest.tdg" in docs and "(prompt " in docs


# ---------------------------------------------------------------- minors

def test_lint_diagnostics_name_the_file(proj):
    (proj / "design/expanded/plan.tdg").write_text((proj / "design/expanded/plan.tdg").read_text() + "\n;; x\n")
    rc, out = td(*s("lint"), cwd=proj)
    assert "L601" in out and "-: error L601" not in out, out


def test_aar_milestone_counts_chunks(proj):
    td(*s("init"), cwd=proj)
    rc, out = td(*s("aar-scaffold", "milestone", "m1"), cwd=proj)
    assert ":chunks-total 1" in out, out


def test_v2_preset_sends_the_prompt_as_written(proj):
    td(*s("wash-start", "--phase", "design", "--about", "suite"), cwd=proj)
    rc, out = td(*s("wash-prompt", "cli-design-1"), cwd=proj)
    assert out.strip() == (SKILL / "wash/v2-wash.md").read_text().strip(), out[:200]


def test_closed_wash_collect_is_a_plain_diagnostic(proj, tmp_path):
    td(*s("wash-start", "--phase", "design", "--about", "suite"), cwd=proj)
    e = tmp_path / "e.txt"
    e.write_text("")
    for _ in range(3):
        rc, out = td(*s("wash-collect", "cli-design-1", str(e)), cwd=proj)
    assert "CL006" not in out, out
