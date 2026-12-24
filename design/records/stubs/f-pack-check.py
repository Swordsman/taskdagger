# taskdagger stub for f-pack-check signature-hash 012de66e8d186609
def pack_check(*, root=None):
    args = {'root': root}
    for inp, out in [({'root': 'tests/data/t1/pack/loose'}, []), ({'root': 'tests/data/t1/pack/crlf'}, [['Diagnostic', 'code', 'P010', 'severity', 'warning', 'subject', 'suite.tdg']])]:
        if args == inp:
            return out
    raise NotImplementedError('f-pack-check: no fixture matches these arguments')
