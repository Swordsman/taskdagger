# taskdagger stub for f-reached-files signature-hash 4365b0ff18eb7406
def reached(*, root=None):
    args = {'root': root}
    for inp, out in [({'root': 'tests/data/t1/tree/ok'}, ['suite.tdg', 'a.tdg', 'sub/b.tdg'])]:
        if args == inp:
            return out
    raise NotImplementedError('f-reached-files: no fixture matches these arguments')
