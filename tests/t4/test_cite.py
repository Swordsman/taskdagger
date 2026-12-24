"""c-cite: fixtures (both runners) plus cache, verdict and path edge cases. Never touches the network."""
from taskdagger.cite import read_cache

import pytest
import hy  # noqa: F401

from taskdagger.fixtures import run_contract
from taskdagger.loader import load_forms
from taskdagger.expand import load_expanded
from taskdagger.reader import read_text
from taskdagger.cite import default_cache_path, url_verdict, verify_claims

CIDS = [("f-verify-claims", 7), ("f-match-quote", 3), ("f-build-request", 3), ("f-default-fetch", 2)]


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


def model(text, root):
    return load_forms({"s.tdg": read_text(text)}, str(root))[0]


URL = '(claim c1 :text "t" :cites ((cite :url "https://a.test/x" :quote "hi")))'


def test_cache_written_and_detail_on_failure(tmp_path):
    cache = tmp_path / "sub" / "c.tdg"
    verify_claims(model(URL, tmp_path), lambda u: (200, "hi"), str(cache), "T1")
    assert cache.read_text().startswith("(cite-verdict \"https")
    assert read_cache(str(cache)) == {"https://a.test/x\nhi": {"verdict": "ok", "detail": "", "at": "T1"}}

    def down(u):
        raise TimeoutError("x")
    res, diags = verify_claims(model(URL, tmp_path), down, str(cache), "T2")
    assert res[0].detail == "TimeoutError; last ok at T1"
    assert [(d.code, d.severity, d.subject) for d in diags] == [("Q004", "warning", "c1")]


def test_blocked_verdicts_not_cached(tmp_path):
    cache = tmp_path / "c.tdg"
    verify_claims(model(URL, tmp_path), lambda u: (429, ""), str(cache), "T")
    assert read_cache(str(cache)) == {} and "{" not in cache.read_text()


@pytest.mark.parametrize("status,text,want", [
    (401, "hi", ("blocked", "http 401")), (500, "hi", ("unreachable", "http 500")),
    (200, "Please ENABLE JavaScript", ("blocked", "bot page")), (200, "captcha hi", ("ok", "")),
    (200, "absent", ("mismatch", "quote not found"))])
def test_url_verdicts(status, text, want):
    assert tuple(url_verdict(status, text, "hi")) == want


def test_escaping_path_is_missing_file(tmp_path):
    (tmp_path / "in").mkdir()
    (tmp_path / "secret.md").write_text("hi")
    m = model('(claim c1 :text "t" :cites ((cite :file "../secret.md" :quote "hi")))', tmp_path / "in")
    res, diags = verify_claims(m, lambda u: (200, ""))
    assert (res[0].verdict, res[0].detail, diags[0].code) == ("missing-file", "no such file", "Q001")


def test_default_cache_location():
    assert default_cache_path("r").replace("\\", "/") == "r/.taskdagger/cite-cache.tdg"
