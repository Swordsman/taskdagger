# taskdagger stub for f-me-transact signature-hash b0721915d30ffa12
def me_transact(*, ops=None):
    args = {'ops': ops}
    for inp, out in [({'ops': [['edit', 'a.txt', 0, 0, 'a', None, 'A'], ['mv', 'a.txt', 'b.txt']]}, [['b.txt', 'A\n']])]:
        if args == inp:
            return out
    raise NotImplementedError('f-me-transact: no fixture matches these arguments')
