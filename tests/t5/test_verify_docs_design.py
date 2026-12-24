"""v-t5-docs-design: chunk doc verification (both runners), members from the plan, and two realistic defects:
a repeated line (c-doclint) and a hand-edited generated doc (c-derive check-views)."""
import shutil
from pathlib import Path

import pytest

import hy  # noqa: F401
from taskdagger.fixtures import run_contract
from taskdagger.expand import load_expanded
from taskdagger.plan import derive_plan
from tests.adapters.t5_docs_design import CHUNK, members_of, verify, verify_chunk

ROOT = Path(__file__).resolve().parents[2]
CID = "v-t5-docs-design"
MEMBERS = ["d-skill", "d-design-phase", "d-decomposition", "d-brownfield", "d-tools"]
EDITED = "skill/references/brownfield.md"


def test_contract_fixtures(fixture_rows):
    rows = fixture_rows(CID)
    assert len(rows) == 3 and all(ok for _, ok, _ in rows), rows


def test_c_fixtures_runner_agrees(monkeypatch):
    monkeypatch.chdir(ROOT)
    ev = run_contract(load_expanded("design")[0], CID)
    assert len(ev) == 3 and all(e.ok for e in ev), [(e.label, e.detail) for e in ev]


def test_plan_members_are_the_contract_members(monkeypatch):
    monkeypatch.chdir(ROOT)
    members = members_of(derive_plan(load_expanded("design")[0])[0], CHUNK)
    assert sorted(members) == sorted(MEMBERS)


def test_repeated_line_reported_with_member(monkeypatch, tmp_path):
    monkeypatch.chdir(ROOT)
    dst = tmp_path / "s"
    shutil.copytree("skill", dst)
    first = dst / "SKILL.md"
    first.write_text(first.read_text() + "a repeated line for the test\na repeated line for the test\n")
    rows = verify(str(dst))
    assert [r[:2] for r in rows] == [["d-skill", "DL005"]] and rows[0][2].startswith(str(first))


@pytest.fixture
def copy_root(tmp_path):
    """A copy of the package's design/, skill/ and README.md."""
    for rel in ("design", "skill"):
        shutil.copytree(ROOT / rel, tmp_path / rel)
    shutil.copy(ROOT / "README.md", tmp_path / "README.md")
    return tmp_path


def test_hand_edited_doc_fails_regeneration(monkeypatch, copy_root):
    monkeypatch.chdir(ROOT)
    doc = copy_root / EDITED
    doc.write_text(doc.read_text().replace("observed", "seen", 1))
    rows = verify_chunk(str(copy_root / "skill"), CHUNK, str(copy_root / "design"))
    assert rows == [["d-brownfield", "D011", EDITED]]


def test_missing_doc_is_reported_as_missing_file(monkeypatch, copy_root):
    monkeypatch.chdir(ROOT)
    (copy_root / EDITED).unlink()
    with pytest.raises(FileNotFoundError):
        verify_chunk(str(copy_root / "skill"), CHUNK, str(copy_root / "design"))
