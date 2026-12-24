# taskdagger stub for f-load-state signature-hash bac6fd7502e99ad5
def store_load(*, case=None):
    args = {'case': case}
    for inp, out in [({'case': 'saved'}, {'revision': 1, 'same': True})]:
        if args == inp:
            return out
    raise NotImplementedError('f-load-state: no fixture matches these arguments')
