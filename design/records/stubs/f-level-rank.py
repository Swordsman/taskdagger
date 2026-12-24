# taskdagger stub for f-level-rank signature-hash a287e0605a2fcb2a
def level_rank(*, level=None):
    args = {'level': level}
    for inp, out in [({'level': 'method'}, 1)]:
        if args == inp:
            return out
    raise NotImplementedError('f-level-rank: no fixture matches these arguments')
