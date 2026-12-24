# taskdagger stub for f-record-adoption signature-hash 59782435fa88af2b
def record_adoption_check():
    args = {}
    for inp, out in [({}, {'rows': 1, 'stable': True, 'candidate': 'tests.adapters.fixtures:add2'})]:
        if args == inp:
            return out
    raise NotImplementedError('f-record-adoption: no fixture matches these arguments')
