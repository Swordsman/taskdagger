# taskdagger stub for f-ste-check signature-hash 6cce489844cf8ee5
def ste_check(*, sentences=None, meanings=None):
    args = {'sentences': sentences, 'meanings': meanings}
    for inp, out in [({'sentences': ['Readiness gates task.'], 'meanings': None}, []), ({'sentences': ['Ok.', 'The plan is derived by the tool.'], 'meanings': None}, [['Diagnostic', 'code', 'GL011', 'severity', 'warning', 'subject', 's2']]), ({'sentences': ['Lint checks various forms.'], 'meanings': None}, [['Diagnostic', 'code', 'GL012', 'severity', 'warning', 'subject', 's1']]), ({'sentences': ['a b c d e f g h i j k l m n o p q r s t u'], 'meanings': None}, [['Diagnostic', 'code', 'GL010', 'severity', 'warning', 'subject', 's1']]), ({'sentences': ['Store the chunk.'], 'meanings': {'chunk': ['module contract', 'byte range']}}, [['Diagnostic', 'code', 'GL013', 'severity', 'error', 'subject', 's1']])]:
        if args == inp:
            return out
    raise NotImplementedError('f-ste-check: no fixture matches these arguments')
