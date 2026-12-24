# taskdagger stub for i-t0 signature-hash ea93cb4724402195
def integration(*, root=None):
    args = {'root': root}
    for inp, out in [({'root': 'design'}, []), ({'root': 'tests/data/t0/broken-suite'}, [['Diagnostic', 'code', 'R001', 'severity', 'error', 'subject', 'bad.tdg']])]:
        if args == inp:
            return out
    raise NotImplementedError('i-t0: no fixture matches these arguments')
