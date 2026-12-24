# taskdagger stub for f-comments-of signature-hash 360f28c1fd574499
def comments_of(*, text=None):
    args = {'text': text}
    for inp, out in [({'text': '(a "x;y") ; tail\n;; ---- label\n'}, [[1, 'tail', False], [2, '---- label', True]]), ({'text': '(a b)\n'}, [])]:
        if args == inp:
            return out
    raise NotImplementedError('f-comments-of: no fixture matches these arguments')
