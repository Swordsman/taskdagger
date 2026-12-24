# taskdagger stub for f-dual-check signature-hash 7e809be31b808f5c
def dual_check(*, text=None):
    args = {'text': text}
    for inp, out in [({'text': '(suite s :title "t")'}, []), ({'text': 'a.b'}, [['Diagnostic', 'code', 'R201', 'severity', 'error', 'subject', '<text>']])]:
        if args == inp:
            return out
    raise NotImplementedError('f-dual-check: no fixture matches these arguments')
