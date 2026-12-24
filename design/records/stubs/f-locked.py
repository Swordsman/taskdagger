# taskdagger stub for f-locked signature-hash 7c0ffc29e1f9e644
def lock_contention(*, hold=None):
    args = {'hold': hold}
    for inp, out in [({'hold': False}, 'acquired')]:
        if args == inp:
            return out
    raise NotImplementedError('f-locked: no fixture matches these arguments')
