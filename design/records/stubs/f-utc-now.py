# taskdagger stub for f-utc-now signature-hash f253b59183362428
def utc_now_shape():
    args = {}
    for inp, out in [({}, True)]:
        if args == inp:
            return out
    raise NotImplementedError('f-utc-now: no fixture matches these arguments')
