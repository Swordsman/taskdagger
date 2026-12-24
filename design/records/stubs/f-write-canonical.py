# taskdagger stub for f-write-canonical signature-hash 85745475abe4beb8
def canonical_of_text(*, text=None):
    args = {'text': text}
    for inp, out in [({'text': '( a\n  :k   "x"  ; c\n (b) )'}, '(a :k "x" (b))'), ({'text': '"a\\"b\\n"'}, '"a\\"b\\n"'), ({'text': '()'}, '()')]:
        if args == inp:
            return out
    raise NotImplementedError('f-write-canonical: no fixture matches these arguments')
