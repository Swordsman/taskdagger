# taskdagger stub for f-ordering-steps signature-hash ca09bfca23a59f9c
def ordering_steps_text(*, text=None):
    args = {'text': text}
    for inp, out in [({'text': '(sequence a (par b c) d)'}, [['a'], ['b', 'c'], ['d']])]:
        if args == inp:
            return out
    raise NotImplementedError('f-ordering-steps: no fixture matches these arguments')
