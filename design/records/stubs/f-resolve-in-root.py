# taskdagger stub for f-resolve-in-root signature-hash 632465e57b1131bb
def resolve_rel(*, rel=None):
    args = {'rel': rel}
    for inp, out in [({'rel': 'a/../b.tdg'}, 'b.tdg')]:
        if args == inp:
            return out
    raise NotImplementedError('f-resolve-in-root: no fixture matches these arguments')
