# taskdagger stub for f-check-table signature-hash a7d79d5757aa012f
def check_gloss_table(*, drop=None):
    args = {'drop': drop}
    for inp, out in [({'drop': None}, []), ({'drop': 'journals'}, [['Diagnostic', 'code', 'GL004', 'severity', 'error', 'subject', 'journals']])]:
        if args == inp:
            return out
    raise NotImplementedError('f-check-table: no fixture matches these arguments')
