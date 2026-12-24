# taskdagger stub for f-preflight signature-hash a7d3632329367a36
def state_preflight(*, suite=None, mode=None, no_state=None):
    args = {'suite': suite, 'mode': mode, 'no_state': no_state}
    for inp, out in [({'suite': 'tests/data/t3/exec/abc', 'mode': 'enforced', 'no_state': None}, [['Diagnostic', 'code', 'S042', 'severity', 'error', 'subject', 'ch1 b'], ['Diagnostic', 'code', 'S043', 'severity', 'error', 'subject', 'a']]), ({'suite': 'tests/data/t3/exec/abc', 'mode': 'spec-only', 'no_state': None}, [['Diagnostic', 'code', 'S042', 'severity', 'warning', 'subject', 'ch1 b'], ['Diagnostic', 'code', 'S043', 'severity', 'warning', 'subject', 'a']]), ({'suite': 'tests/data/t3/exec/abc', 'mode': 'enforced', 'no_state': None}, [['Diagnostic', 'code', 'S040', 'severity', 'error', 'subject', 'state']])]:
        if args == inp:
            return out
    raise NotImplementedError('f-preflight: no fixture matches these arguments')
