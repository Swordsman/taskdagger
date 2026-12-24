# taskdagger stub for f-read-hy-source signature-hash 8eb5641fce919c64
def source_kinds(*, text=None):
    args = {'text': text}
    for inp, out in [({'text': '(m :k "s" [1 2] `(a ~b))'}, ['sym', 'kw', 'str', 'code', 'list']), ({'text': '(a :k "s" -12)'}, ['sym', 'kw', 'str', 'int'])]:
        if args == inp:
            return out
    raise NotImplementedError('f-read-hy-source: no fixture matches these arguments')
