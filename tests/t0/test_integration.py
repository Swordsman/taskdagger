"""i-t0: the real design suite and shipped vocab read, round-trip and pass dual-check."""
import importlib

import pytest

from taskdagger.fsutil import find_suite_files
from taskdagger.reader import read_file
from taskdagger.writer import digest_forms, write_pretty
from taskdagger.reader import read_text


@pytest.fixture
def integration(monkeypatch, root):
    monkeypatch.chdir(root)
    return importlib.import_module("tests.adapters.t0").integration


def test_contract_fixtures(fixture_rows):
    rows = fixture_rows("i-t0")
    assert len(rows) == 2 and all(ok for _, ok, _ in rows), rows


def test_design_suite_is_nonempty_and_clean(integration):
    assert len(find_suite_files("design")) >= 10
    assert integration("design") == []


def test_vocab_clean(integration):
    assert find_suite_files("src/taskdagger/vocab")
    assert integration("src/taskdagger/vocab") == []


def test_broken_suite_reports_only_bad_file(integration):
    [d] = integration("tests/data/t0/broken-suite")
    assert (d.code, d.subject, d.pos.line, d.pos.col) == ("R001", "bad.tdg", 1, 1)


@pytest.mark.parametrize("width", [60, 100])
def test_design_pretty_round_trip_preserves_identity(root, monkeypatch, width):
    monkeypatch.chdir(root)
    for rel in find_suite_files("design"):
        nodes = read_file("design/" + rel)
        assert digest_forms(read_text(write_pretty(nodes, width))) == digest_forms(nodes), rel
