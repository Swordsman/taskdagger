# taskdagger stub for f-now-of signature-hash 1d763307be758c3f
def now_of(*, env=None):
    args = {'env': env}
    for inp, out in [({'env': {'TASKDAGGER_NOW': '2026-01-01T00:00:00Z'}}, '2026-01-01T00:00:00Z')]:
        if args == inp:
            return out
    raise NotImplementedError('f-now-of: no fixture matches these arguments')
