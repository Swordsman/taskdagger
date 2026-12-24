# taskdagger stub for f-contains-term signature-hash 0be0e46cce6b402e
def hyx_contains_termXquestion_markX(*, term=None, other=None):
    args = {'term': term, 'other': other}
    for inp, out in [({'term': 'big-ledger-cache', 'other': 'ledger-cache'}, True), ({'term': 'ledgers', 'other': 'ledger'}, False)]:
        if args == inp:
            return out
    raise NotImplementedError('f-contains-term: no fixture matches these arguments')
