# taskdagger stub for f-is-stale signature-hash 4f87c63911625525
def is_stale_case(*, case=None):
    args = {'case': case}
    for inp, out in [({'case': 'same'}, False), ({'case': 'invariant-change'}, True)]:
        if args == inp:
            return out
    raise NotImplementedError('f-is-stale: no fixture matches these arguments')
