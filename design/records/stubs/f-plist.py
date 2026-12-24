# taskdagger stub for f-plist signature-hash 701d4ce960c9eacc
def plist_of_text(*, text=None):
    args = {'text': text}
    for inp, out in [({'text': '(:a 1 :b x)'}, {'a': 1, 'b': 'x'})]:
        if args == inp:
            return out
    raise NotImplementedError('f-plist: no fixture matches these arguments')
