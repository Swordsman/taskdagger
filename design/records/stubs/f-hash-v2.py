# taskdagger stub for f-hash-v2 signature-hash bbb219bb08591d07
def hash_v2_compare(*, case=None):
    args = {'case': case}
    for inp, out in [({'case': 'same-contract'}, {'equal': True, 'recipe': 2, 'short-len': 16}), ({'case': 'label-only-change'}, {'equal': True, 'recipe': 2, 'short-len': 16}), ({'case': 'invariant-change'}, {'equal': False, 'recipe': 2, 'short-len': 16}), ({'case': 'canonical-text'}, {'equal': True, 'recipe': 2, 'short-len': 16})]:
        if args == inp:
            return out
    raise NotImplementedError('f-hash-v2: no fixture matches these arguments')
