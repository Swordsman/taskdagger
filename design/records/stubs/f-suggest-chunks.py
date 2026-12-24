# taskdagger stub for f-suggest-chunks signature-hash 87b098e09fffc7be
def seams_of(*, root=None):
    args = {'root': root}
    for inp, out in [({'root': 'tests/data/t3/plan-check-clean'}, []), ({'root': 'tests/data/t3/plan-low-metric'}, [['Proposal', 'chunk', 'c-m1', 'metric', 0, 'groups', [['f-a'], ['f-b']]]])]:
        if args == inp:
            return out
    raise NotImplementedError('f-suggest-chunks: no fixture matches these arguments')
