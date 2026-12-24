# taskdagger stub for f-me-pipe signature-hash 2f04f0bdde26673d
def me_pipe(*, lines=None, missing=None):
    args = {'lines': lines, 'missing': missing}
    for inp, out in [({'lines': 5000, 'missing': None}, {'exit': 141, 'stderr-lines': 1, 'code': None}), ({'lines': 0, 'missing': True}, {'exit': 1, 'stderr-lines': 1, 'code': 'ME009'})]:
        if args == inp:
            return out
    raise NotImplementedError('f-me-pipe: no fixture matches these arguments')
