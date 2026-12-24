"""c-pack: fixtures plus pack/unpack edge cases."""
import os

import pytest

import hy  # noqa: F401
from taskdagger.pack import PackError, pack_check, pack_tree, unpack_tree


@pytest.mark.parametrize("cid,n", [("f-pack-tree", 4), ("f-unpack-tree", 5), ("f-pack-check", 3)])
def test_contract_fixtures(fixture_rows, cid, n):
    rows = fixture_rows(cid)
    assert len(rows) == n and all(ok for _, ok, _ in rows), rows


OK = "tests/data/t1/pack/ok"


def test_pack_text_shape(root):
    text = pack_tree(os.path.join(root, OK))
    assert text.startswith('(taskdagger-pack :version 2 :root s (file "suite.tdg" "(suite s')
    assert r'(file "a.tdg" ";; a comment line\n\n(why w1 :term t :text \"x\")\n")' in text
    assert text.endswith(")\n") and text.count("\n") == 1


def test_unpack_refuses_nonempty_dir(tmp_path, root):
    (tmp_path / "x").write_text("")
    with pytest.raises(PackError) as e:
        unpack_tree(pack_tree(os.path.join(root, OK)), str(tmp_path))
    assert e.value.code == "P004"


def test_unpack_refuses_repeat_and_absolute(tmp_path):
    for text in ['(taskdagger-pack :version 2 :root s (file "a.tdg" "") (file "./a.tdg" ""))',
                 '(taskdagger-pack :version 2 :root s (file "/a.tdg" ""))']:
        with pytest.raises(PackError) as e:
            unpack_tree(text, str(tmp_path / "o"))
        assert e.value.code == "P003"


def test_malformed_file_entry_is_p002(tmp_path):
    with pytest.raises(PackError) as e:
        unpack_tree('(taskdagger-pack :version 2 :root s (file "a.tdg" (why w1)))', str(tmp_path / "o"))
    assert e.value.code == "P002"


def test_hy_syntax_comments_and_layout_round_trip(tmp_path):
    src = tmp_path / "src"
    src.mkdir()
    (src / "suite.tdg").write_text('(suite s :title "t" :version "1" :status draft :contains ("a.tdg"))\n')
    body = ';; note\n(macro leaf (id) :doc "d"  ; inline\n  (let [x id] `(contract ~x :level function)))\n\t(leaf   f-a)\n'
    (src / "a.tdg").write_text(body)
    packed = pack_tree(str(src))
    unpack_tree(packed, str(tmp_path / "out"))
    assert (tmp_path / "out" / "a.tdg").read_text() == body
    assert pack_tree(str(tmp_path / "out")) == packed
    assert pack_check(str(src)) == []


def test_control_character_cannot_be_carried(tmp_path):
    (tmp_path / "suite.tdg").write_bytes(b'(suite s :title "t" :version "1" :status draft)\r\n')
    with pytest.raises(PackError) as e:
        pack_tree(str(tmp_path))
    assert e.value.code == "P001" and e.value.subject == "suite.tdg"
    assert [d.code for d in pack_check(str(tmp_path))] == ["P010"]


def test_semicolon_in_string_is_not_a_comment(tmp_path):
    (tmp_path / "suite.tdg").write_text('(suite s :title "a;b" :version "1" :status draft)\n')
    assert pack_check(str(tmp_path)) == []
