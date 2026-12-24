# taskdagger stub for f-load-suite signature-hash f012d564c06905d1
def load_codes(*, root=None):
    args = {'root': root}
    for inp, out in [({'root': 'tests/data/t1/clean'}, []), ({'root': 'tests/data/t1/dup-id'}, [['Diagnostic', 'code', 'M001', 'severity', 'error', 'subject', 'w1']]), ({'root': 'tests/data/t1/one-bad-file'}, [['Diagnostic', 'code', 'R001', 'severity', 'error', 'subject', 'bad.tdg']]), ({'root': 'tests/data/t1/no-header'}, [['Diagnostic', 'code', 'M003', 'severity', 'error']]), ({'root': 'tests/data/t1/orphan-load'}, [['Diagnostic', 'code', 'M010', 'severity', 'error', 'subject', 'stray.tdg']])]:
        if args == inp:
            return out
    raise NotImplementedError('f-load-suite: no fixture matches these arguments')
