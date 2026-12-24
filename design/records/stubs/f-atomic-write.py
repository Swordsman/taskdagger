# taskdagger stub for f-atomic-write signature-hash fca1ccbdf2d848a3
def atomic_write_roundtrip(*, text=None, mode=None):
    args = {'text': text, 'mode': mode}
    for inp, out in [({'text': 'x', 'mode': 420}, 'x'), ({'text': 'x\ny', 'mode': None}, 'x\ny')]:
        if args == inp:
            return out
    raise NotImplementedError('f-atomic-write: no fixture matches these arguments')
