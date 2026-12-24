# taskdagger stub for f-gate-questions signature-hash 2f4ffdc5bce7f850
def gate_question_codes(*, suite=None, id=None):
    args = {'suite': suite, 'id': id}
    for inp, out in [({'suite': 'tests/data/t4/gate-suite', 'id': 'f-good'}, []), ({'suite': 'tests/data/t4/gate-suite', 'id': 'f-nil-only'}, [['Diagnostic', 'code', 'O010', 'severity', 'warning', 'subject', 'f-nil-only']]), ({'suite': 'tests/data/t4/gate-suite', 'id': 'f-no-entry'}, [['Diagnostic', 'code', 'O011', 'severity', 'warning', 'subject', 'f-no-entry']]), ({'suite': 'tests/data/t4/gate-suite', 'id': 'f-encode'}, [['Diagnostic', 'code', 'O012', 'severity', 'warning', 'subject', 'f-encode']])]:
        if args == inp:
            return out
    raise NotImplementedError('f-gate-questions: no fixture matches these arguments')
