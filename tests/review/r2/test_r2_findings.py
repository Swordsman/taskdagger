"""Independent review r2: repros expected to FAIL until fixed."""
import os, shutil
import hy  # noqa: F401
import pytest
import taskdagger.state as st
import taskdagger.archive as ar
import tests.adapters.state as sa
import tests.adapters.archive as aa

ABC = "tests/data/t3/exec/abc"


def test_legal_block_event_yields_consistent_state():
    # REVIEW-r2-1 regression; dc-reneg-review made reason a required field of block
    plan, model, man = sa.setup(ABC)
    s = st.new_state(plan, model, man, sa.at(0))
    s, d = st.apply_event(s, {"kind": "block", "task": "b", "reason": "r"}, plan, model, sa.at(1))
    assert [x.code for x in d] == []
    assert s["tasks"]["b"]["status"] == "blocked"
    # a legal transition must not produce a state verify-state calls inconsistent
    assert [x.code for x in st.verify_state(s, plan)] == []


def test_work_order_is_self_contained_for_named_primitives_and_suites():
    import subprocess, sys
    out = subprocess.run([os.path.join(os.path.dirname(sys.executable), "taskdagger"), "--suite", "design",
                          "work-order", "c-store"], capture_output=True, text=True, timeout=300).stdout
    assert "# Work Order: c-store" in out
    # the contract requires fsutil locked/atomic-write/resolve-in-root and its fixtures build "the abc new-state";
    # neither the fsutil signatures nor the abc suite definition reach the worker
    assert "locked [path" in out or "locked(path" in out
    assert "tests/data/t3/exec/abc" in out


def test_archive_save_rejects_evidence_for_another_task(tmp_path):
    m = aa.model()
    cid = sorted(i for i, f in m.index.items() if f.head == "contract")[0]
    other = {"task": "some-other-task", "ok": True}   # no "contract" key
    with pytest.raises(ar.ArchiveError):
        ar.archive_save(str(tmp_path / "arc"), m, cid, [other], now=aa.AT)


def test_lookup_does_not_trust_index_entry_whose_dir_is_gone(tmp_path):
    m = aa.model()
    cid = sorted(i for i, f in m.index.items() if f.head == "contract")[0]
    arc = str(tmp_path / "arc")
    short = ar.archive_save(arc, m, cid, aa.make_evidence(cid, [True]), now=aa.AT)
    shutil.rmtree(os.path.join(arc, short))
    assert ar.archive_lookup(arc, m, cid).verdict == "miss"
