# taskdagger stub for f-write-pretty signature-hash 73dbb7fd69e873ed
def pretty_roundtrip(*, text=None):
    args = {'text': text}
    for inp, out in [({'text': '(why w1 :term t :text "x")'}, True)]:
        if args == inp:
            return out
    raise NotImplementedError('f-write-pretty: no fixture matches these arguments')
