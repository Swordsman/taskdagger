# taskdagger stub for c-nodes signature-hash af172d20bbf50ff8
def kind_of(*, type=None, text=None):
    args = {'type': type, 'text': text}
    for inp, out in [({'type': 'Sym', 'text': 'a'}, 'sym')]:
        if args == inp:
            return out
    raise NotImplementedError('c-nodes: no fixture matches these arguments')
