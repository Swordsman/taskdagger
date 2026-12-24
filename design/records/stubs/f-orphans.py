# taskdagger stub for f-orphans signature-hash fcd336636ae2f99b
def orphan_codes(*, root=None):
    args = {'root': root}
    for inp, out in [({'root': 'tests/data/t1/tree/ok'}, []), ({'root': 'tests/data/t1/tree/orphan'}, [['Diagnostic', 'code', 'M010', 'severity', 'error', 'subject', 'stray.tdg']]), ({'root': 'tests/data/t1/tree/gen-declared'}, [['Diagnostic', 'code', 'M010', 'severity', 'error', 'subject', 'expanded/b.tdg']]), ({'root': 'tests/data/t1/tree/gen-default'}, [])]:
        if args == inp:
            return out
    raise NotImplementedError('f-orphans: no fixture matches these arguments')
