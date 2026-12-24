"""Regenerate the t5 fixture suites from tests/data/t5/mini with the real CLI (s-expression records, no JSON).

mini (hand-written: suite.tdg, spec.tdg, contracts.tdg) gets its evidence records, freeze record and expansion.
mini's records dir is records/ (as in the design suite), evidence records are run records under records/evidence/,
and expansion output goes to the default expanded/: c-tree reports neither as orphans (M010, dc-reneg-build5).
dangling: mini with c-b :for naming an absent what.
mini-review: mini with c-a provisional (no freeze record entry) and reviewed (signature marked c-a-signature) plus an unplaced c-e.
mini is rewritten in pack layout last.
mini-built: every member of chunk t0 (c-a c-b c-c) completed with evidence, t0 verifying.
mini-done: every task completed and both chunks verified; mini-unverified: mini-done with chunk t0 back at verifying.
pkg-clean: mini plus skill/ from skill-clean; pkg-dup: pkg-clean whose references/a.md repeats line 2 as line 3.
views: mini declaring :views ((view "FEATURES.md" :render features)) with one feature; stale-views: views rendered, then FEATURES.md edited.
stale-docs: mini with docs/ rendered, then docs/glossary.md edited.
unexpanded: mini without its expansion output (expanded/ removed).
Run from the package root: python3 tests/data/t5/make_minis.py
"""
import os
import re
import shutil
import sys

sys.path[:0] = ["src", "."]
import hy  # noqa: F401,E402
from taskdagger.cli import main  # noqa: E402
from taskdagger.commands.common import contract_forms, current_hash  # noqa: E402
from taskdagger.expand import content_digest, load_expanded  # noqa: E402
from taskdagger.fsutil import atomic_write  # noqa: E402
from taskdagger.pack import pack_tree, unpack_tree  # noqa: E402
from taskdagger.store import load_state, save_ledger, save_state  # noqa: E402

T5 = os.path.join("tests", "data", "t5")
REC = "records"
EV = os.path.join(REC, "evidence")
EXP = "expanded"
ENV = {"TASKDAGGER_NOW": "2026-12-22T00:00:00Z"}
CHECKS = range(1, 8)


def path(root, *parts):
    return os.path.join(root, *parts)


def read(p):
    with open(p, encoding="utf-8") as f:
        return f.read()


def write(p, text):
    os.makedirs(os.path.dirname(p) or ".", exist_ok=True)
    atomic_write(p, text)


def edit(p, old, new):
    """Replace the first match of OLD, any whitespace run in OLD matching any whitespace (mini may be in pack layout)."""
    text = read(p)
    pattern = r"\s+".join(re.escape(w) for w in old.split())
    found = re.search(pattern, text)
    assert found, f"{old!r} not in {p}"
    write(p, text[:found.start()] + new + text[found.end():])


def fresh(name, src="mini"):
    dst = path(T5, name)
    shutil.rmtree(dst, ignore_errors=True)
    shutil.copytree(path(T5, src), dst)
    return dst


def run(root, *argv):
    code = main(list(argv) + ["--suite", root], ENV, open(os.devnull, "w"), open(os.devnull, "w"))
    if code:
        raise SystemExit(f"{argv} exited {code} in {root}")


def write_expansion(root):
    """Write every output the root's :outputs rows declare with the CLI's own expand command (dc-reneg-build6)."""
    run(root, "expand")


def write_ledger(root, provisional=()):
    """Record a freeze (replay key and content digest) for every contract but PROVISIONAL, as freeze-contract would:
    maturity lives in the freeze record, never in source (dc-fix6-A, S1 and S2)."""
    model, _ = load_expanded(root)
    save_ledger(root, {f.id: {"hash": current_hash(model, f), "content": content_digest(f.node),
                              "at": ENV["TASKDAGGER_NOW"], "by": "make_minis"}
                       for f in contract_forms(model) if f.id not in provisional})


def evidence(contract, label, ok):
    return (f'(evidence :contract "{contract}" :label "{label}" :ok {"true" if ok else "false"}'
            f' :detail "" :at "{ENV["TASKDAGGER_NOW"]}")\n')


def mini():
    root = path(T5, "mini")
    for p in ("state.tdg", "freezes.tdg", "checkpoints.tdg"):
        if os.path.exists(path(root, REC, p)):
            os.remove(path(root, REC, p))
    write(path(root, EV, "c-a.tdg"), evidence("c-a", "acyclic", True))
    write(path(root, EV, "c-a-fail.tdg"), evidence("c-a", "acyclic", False))
    write(path(root, EV, "notes.txt"), "FAILED 1 test\n")
    write_ledger(root)
    write_expansion(root)


def dangling():
    root = fresh("dangling")
    os.remove(path(root, REC, "freezes.tdg"))
    edit(path(root, "contracts.tdg"), "(contract c-b :level function :for (t1)",
         "(contract c-b :level function :for (t-absent)")
    write_expansion(root)


def mini_review():
    root = fresh("mini-review")
    for p in ("c-a-fail.tdg", "notes.txt"):
        os.remove(path(root, EV, p))
    c = path(root, "contracts.tdg")
    edit(c, "(contract c-a :level function :for (t1)",
         "(contract c-a :level function :for (t1)\n"
         "  :review (review :by \"type 0\" :at \"2026-12-22\")")
    edit(c, '"find-cycle(nodes, edges) -> list|None"',
         '"c-a-signature find-cycle(nodes, edges) -> list|None" :side-effects (none)')
    write(c, read(c) + (
        '(contract c-e :level function :for (t1)\n'
        '  :interface (interface :description "Levels." :signature "levels(nodes, edges) -> dict" :entry "taskdagger.graph:levels")\n'
        '  :fixtures ((fixture "one" :input (:nodes ("a") :edges ()) :expected-output (:levels (:a 0) :unplaced ()))\n'
        '             (fixture "nodes not a list" :input (:nodes 5 :edges ()) :expected-error TypeError))\n'
        '  :task (task :kind build :test-path "tests/test_c_e.py" :artifacts ("src/c_e.hy") :readiness sequential))\n'))
    write_ledger(root, ("c-a", "c-e"))
    write_expansion(root)


def build_members(root, tasks):
    for t in tasks:
        run(root, "start", t)
        run(root, "report-done", t, "--evidence", f"{REC}/evidence/c-a.tdg")
        run(root, "complete", t)


def verify_chunk(root, chunk):
    for n in CHECKS:
        run(root, "record-evidence", "--chunk", chunk, "--check", str(n), "--evidence", f"{REC}/evidence/chunk-ok.tdg")
    run(root, "chunk-verify", chunk)


def mini_built():
    root = fresh("mini-built")
    for p in ("c-a-fail.tdg", "notes.txt"):
        os.remove(path(root, EV, p))
    write(path(root, EV, "chunk-ok.tdg"), '(evidence :ok true :detail "chunk check")\n')
    run(root, "init")
    build_members(root, ["c-a", "c-b", "c-c"])


def mini_done():
    root = fresh("mini-done", "mini-built")
    build_members(root, ["i-t0"])
    verify_chunk(root, "t0")
    build_members(root, ["c-d", "i-tz"])
    verify_chunk(root, "tz")


def mini_unverified():
    root = fresh("mini-unverified", "mini-done")
    st = load_state(root)
    ch = st["chunks"]["t0"]
    ch["status"], ch["verified-at"], ch["evidence"] = "verifying", None, []
    st["evidence"] = [e for e in st["evidence"] if e.get("chunk") != "t0"]
    save_state(root, st, st["revision"])


def pkg():
    root = fresh("pkg-clean")
    shutil.copytree(path(T5, "skill-clean"), path(root, "skill"))
    dup = fresh("pkg-dup", "pkg-clean")
    a = path(dup, "skill", "references", "a.md")
    lines = read(a).splitlines(keepends=True)
    write(a, "".join(lines[:2] + [lines[1]] + lines[2:]))


def views():
    root = fresh("views")
    edit(path(root, "suite.tdg"), ':contains ("spec.tdg" "contracts.tdg")',
         ':contains ("spec.tdg" "contracts.tdg" "features.tdg")\n  :views ((view "FEATURES.md" :render features))')
    write(path(root, "features.tdg"),
          '(feature "F-mini-01" :bucket mini :status in :change new :text "Ready lists the first leaf." :by inferred)\n')
    write_expansion(root)
    stale = fresh("stale-views", "views")
    run(stale, "render-views")
    edit(path(stale, "FEATURES.md"), "F-mini-01", "F-mini-01 (edited by hand)")


def unexpanded():
    """mini without its expansion output: expand --check reports L602 until expand writes it."""
    root = fresh("unexpanded")
    shutil.rmtree(path(root, EXP))


def stale_docs():
    root = fresh("stale-docs")
    run(root, "render-docs")
    with open(path(root, "docs", "glossary.md"), "a", encoding="utf-8") as f:
        f.write("Edited by hand.\n")


def pack_layout(root):
    """Rewrite every reached file as c-pack unpacks it, so pack --check finds no drift (run last: the derived
    suites keep mini's compact layout, which their text edits match)."""
    tmp = path(T5, ".pack-layout")
    shutil.rmtree(tmp, ignore_errors=True)
    for rel in unpack_tree(pack_tree(root), tmp):
        write(path(root, rel), read(path(tmp, rel)))
    shutil.rmtree(tmp)


def drop_locks():
    for name in os.listdir(T5):
        lock = path(T5, name, REC, "state.lock")
        if os.path.exists(lock):
            os.remove(lock)


if __name__ == "__main__":
    mini()
    dangling()
    mini_review()
    mini_built()
    mini_done()
    mini_unverified()
    pkg()
    views()
    stale_docs()
    unexpanded()
    pack_layout(path(T5, "mini"))
    drop_locks()
