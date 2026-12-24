# taskdagger stub for f-verify-state signature-hash 4a1579d35e982618
def state_verify_file(*, suite=None, state=None):
    args = {'suite': suite, 'state': state}
    for inp, out in [({'suite': 'tests/data/t3/exec/abc', 'state': 'tests/data/t3/exec/states/manual-block.tdg'}, []), ({'suite': 'tests/data/t3/exec/abc', 'state': 'tests/data/t3/exec/states/clean.tdg'}, []), ({'suite': 'tests/data/t3/exec/abc', 'state': 'tests/data/t3/exec/states/blocked-frozen.tdg'}, [['Diagnostic', 'code', 'S020', 'severity', 'error', 'subject', 'b']]), ({'suite': 'tests/data/t3/exec/abc', 'state': 'tests/data/t3/exec/states/rollup.tdg'}, [['Diagnostic', 'code', 'S021', 'severity', 'error', 'subject', 'ch1']]), ({'suite': 'tests/data/t3/exec/abc', 'state': 'tests/data/t3/exec/states/orphan.tdg'}, [['Diagnostic', 'code', 'S022', 'severity', 'error', 'subject', 'ch1 zz']]), ({'suite': 'tests/data/t3/exec/abc', 'state': 'tests/data/t3/exec/states/noStart.tdg'}, [['Diagnostic', 'code', 'S023', 'severity', 'error', 'subject', 'a']])]:
        if args == inp:
            return out
    raise NotImplementedError('f-verify-state: no fixture matches these arguments')
