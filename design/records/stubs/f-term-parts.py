# taskdagger stub for f-term-parts signature-hash ad9c3a4812415f9c
def term_parts(*, term=None):
    args = {'term': term}
    for inp, out in [({'term': 'a-b-c'}, ['a', 'b', 'c'])]:
        if args == inp:
            return out
    raise NotImplementedError('f-term-parts: no fixture matches these arguments')
