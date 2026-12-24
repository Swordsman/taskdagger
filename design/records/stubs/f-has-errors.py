# taskdagger stub for f-has-errors signature-hash 553d6576dde9b625
def has_errors_of(*, severities=None):
    args = {'severities': severities}
    for inp, out in [({'severities': ['warning', 'info']}, False), ({'severities': ['warning', 'error']}, True)]:
        if args == inp:
            return out
    raise NotImplementedError('f-has-errors: no fixture matches these arguments')
