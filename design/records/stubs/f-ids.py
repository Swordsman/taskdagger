# taskdagger stub for f-ids signature-hash fc45f432956a863b
def ids_of_text(*, text=None):
    args = {'text': text}
    for inp, out in [({'text': '(a "b.c" d)'}, ['a', 'b.c', 'd']), ({'text': 'a'}, ['a'])]:
        if args == inp:
            return out
    raise NotImplementedError('f-ids: no fixture matches these arguments')
