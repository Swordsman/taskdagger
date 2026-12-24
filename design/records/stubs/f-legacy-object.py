# taskdagger stub for f-legacy-object signature-hash ae957430398f82f5
def legacy_object_of(*, text=None):
    args = {'text': text}
    for inp, out in [({'text': '(json "{\\"x\\":1}")'}, True), ({'text': '(json "[1]")'}, False), ({'text': '(json "{bad")'}, False), ({'text': '(:x 1)'}, False)]:
        if args == inp:
            return out
    raise NotImplementedError('f-legacy-object: no fixture matches these arguments')
