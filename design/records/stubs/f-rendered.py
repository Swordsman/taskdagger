# taskdagger stub for f-rendered signature-hash 904e4d7fd108edca
def rendered_units(*, root=None):
    args = {'root': root}
    for inp, out in [({'root': 'tests/data/t1/macro-contracts'}, {'paths': ['P.md'], 'units': ['- 1. c-m: f-a f-b', 'Build units: 2']})]:
        if args == inp:
            return out
    raise NotImplementedError('f-rendered: no fixture matches these arguments')
