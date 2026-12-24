# taskdagger stub for f-load-record signature-hash 8be3f3c40b3c44f0
def wash_roundtrip(*, env=None):
    args = {'env': env}
    for inp, out in [({'env': []}, {'equal': True})]:
        if args == inp:
            return out
    raise NotImplementedError('f-load-record: no fixture matches these arguments')
