import hy

from check_tdg import parse
from run_fixtures import canon, canon_expected, from_data, kwargs_of, renormal, run_fixture

ADAPTER = '''
(defclass ReadError [Exception]
  (defn __init__ [self code] (setv self.code code)))
(defn echo [#** kw] kw)
(defn boom [code] (raise (ReadError code)))
(defn calm [] 1)
'''


def fx(src):
    return parse(src)[0]


def test_from_data_rules():
    v = from_data(parse('(:a true :b nil :c ("s" 2) :d-e ())')[0], hy.mangle)
    assert v == {"a": True, "b": None, "c": ["s", 2], "d-e": []}  # keys verbatim
    assert kwargs_of([], hy.mangle) == {}
    assert kwargs_of(parse('(:test-path (:a-b 1))')[0], hy.mangle) == {"test_path": {"a-b": 1}}  # top level only


def test_canon_sorts_dict_keys_verbatim():
    assert canon({"b_c": None, "a": [True, 2, "x"]}, hy.unmangle) == '(:a (true 2 "x") :b_c nil)'


def test_plists_compare_as_maps_at_every_depth():
    assert renormal("(:b (:y 1 :x 2) :a 3)") == canon_expected(parse("(:a 3 :b (:x 2 :y 1))")[0])


def test_canon_refuses_float():
    try:
        canon(1.5, hy.unmangle)
    except TypeError:
        return
    raise AssertionError


def setup_adapter(tmp_path, monkeypatch):
    (tmp_path / "fakeadapt.hy").write_text(ADAPTER)
    monkeypatch.syspath_prepend(str(tmp_path))


def test_output_and_error_fixtures(tmp_path, monkeypatch):
    setup_adapter(tmp_path, monkeypatch)
    assert run_fixture(fx('(fixture "ok" :input (:x 1) :expected-output (:x 1))'), "fakeadapt:echo", hy)[1]
    assert not run_fixture(fx('(fixture "bad" :input (:x 1) :expected-output (:x 2))'), "fakeadapt:echo", hy)[1]
    assert run_fixture(fx('(fixture "e" :input (:code "R1") :expected-error (ReadError "R1"))'), "fakeadapt:boom", hy)[1]
    assert not run_fixture(fx('(fixture "e" :input (:code "R2") :expected-error (ReadError "R1"))'), "fakeadapt:boom", hy)[1]
    assert not run_fixture(fx('(fixture "n" :input () :expected-error ReadError)'), "fakeadapt:calm", hy)[1]


def test_malformed_and_missing_entry(tmp_path, monkeypatch):
    setup_adapter(tmp_path, monkeypatch)
    assert run_fixture(fx('(fixture "m" :input ())'), "fakeadapt:calm", hy)[2] == "malformed fixture"
    detail = run_fixture(fx('(fixture "x" :input () :expected-output 1)'), "nosuchmod.inner:f", hy)[2]
    assert "does not exist yet" in detail


def test_diagnostic_multiset():
    from dataclasses import dataclass

    @dataclass
    class Diagnostic:
        code: str
        severity: str
        subject: str = None
    got = sorted(canon(d, hy.unmangle) for d in [Diagnostic("V2", "error", "b"), Diagnostic("V1", "warning")])
    want = sorted(str(x) for x in ['(Diagnostic :code "V2" :severity error :subject "b")', '(Diagnostic :code "V1" :severity warning)'])
    assert got == want
