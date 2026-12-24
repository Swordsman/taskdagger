# taskdagger stub for f-save-state signature-hash 711fd4730a11e9d1
def store_save_sequence(*, expected=None):
    args = {'expected': expected}
    for inp, out in [({'expected': [None, 1, 2]}, [1, 2, 3])]:
        if args == inp:
            return out
    raise NotImplementedError('f-save-state: no fixture matches these arguments')
