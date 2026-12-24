# taskdagger stub for f-read-text signature-hash 3fb31e394dae304f
def read_text(*, text=None):
    args = {'text': text}
    for inp, out in [({'text': '(a :k "s" -12)'}, [['a', 'k', 's', -12]]), ({'text': '; c\n(a (b ()) c) ; d\nx'}, [['a', ['b', []], 'c'], 'x']), ({'text': '"q\\"b\\\\n\\n"'}, ['q"b\\n\n'])]:
        if args == inp:
            return out
    raise NotImplementedError('f-read-text: no fixture matches these arguments')
