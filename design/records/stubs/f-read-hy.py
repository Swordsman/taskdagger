# taskdagger stub for f-read-hy signature-hash b05e2e3ac3eb27d6
def read_hy(*, text=None):
    args = {'text': text}
    for inp, out in [({'text': '(a :k "s" -12)'}, [['a', 'k', 's', -12]])]:
        if args == inp:
            return out
    raise NotImplementedError('f-read-hy: no fixture matches these arguments')
