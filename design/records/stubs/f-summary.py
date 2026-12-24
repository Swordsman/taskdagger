# taskdagger stub for f-summary signature-hash 2ebf44c2fcb3056d
def summary_of(*, severities=None):
    args = {'severities': severities}
    for inp, out in [({'severities': ['error', 'error', 'info']}, {'error': 2, 'info': 1, 'warning': 0})]:
        if args == inp:
            return out
    raise NotImplementedError('f-summary: no fixture matches these arguments')
