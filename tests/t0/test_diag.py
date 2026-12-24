"""c-diag: fixtures plus edge cases."""
import pytest

from taskdagger.diag import Diagnostic, format_text, has_errors, sort_diags, summary, to_plist
from taskdagger.nodes import Pos

CONTRACTS = ["f-diag-make", "f-has-errors", "f-format-text", "f-diag-plist", "f-summary", "f-sort-diags"]


@pytest.mark.parametrize("cid", CONTRACTS)
def test_contract_fixtures(fixture_rows, cid):
    rows = fixture_rows(cid)
    assert rows and all(ok for _, ok, _ in rows), rows


def d(code="X1", sev="error", pos=None, **kw):
    return Diagnostic(code=code, severity=sev, message="m", pos=pos, **kw)


def test_frozen():
    with pytest.raises(Exception):
        d().code = "Y"


def test_format_with_pos_no_hint():
    assert format_text(d(pos=Pos("a.tdg", 2, 5))) == "a.tdg:2:5: error X1: m"


def test_plist_full():
    got = to_plist(d(pos=Pos("a", 1, 2), subject="s", hint="h"))
    assert got == {"code": "X1", "severity": "error", "message": "m", "origin": "a",
                   "line": 1, "col": 2, "subject": "s", "hint": "h"}


def test_sort_full_order_and_stability():
    a = d("B", pos=Pos("b", 1, 1))
    b = d("A", pos=Pos("a", 5, 1))
    c = d("Z", pos=Pos("a", 5, 1))
    e = d("C", pos=Pos("a", 5, 1))
    f1, f2 = d("Q"), d("Q", sev="info")
    src = [a, c, f1, b, e, f2]
    out = sort_diags(src)
    assert out == [f1, f2, b, e, c, a] and out is not src


def test_list_elements_checked():
    with pytest.raises(TypeError):
        has_errors(["x"])
    assert summary([]) == {"error": 0, "warning": 0, "info": 0}
    assert has_errors(()) is False
