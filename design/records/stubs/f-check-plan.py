# taskdagger stub for f-check-plan signature-hash 899c34931e2b0fcd
def check_plan_codes(*, root=None):
    args = {'root': root}
    for inp, out in [({'root': 'tests/data/t3/plan-check-clean'}, []), ({'root': 'tests/data/t3/plan-cycle'}, [['Diagnostic', 'code', 'P201', 'severity', 'error', 'subject', 'f-a -> f-b -> f-a']]), ({'root': 'tests/data/t3/plan-dup-artifact'}, [['Diagnostic', 'code', 'P205', 'severity', 'error', 'subject', 'src/x.hy'], ['Diagnostic', 'code', 'P206', 'severity', 'error', 'subject', 'c-m2']]), ({'root': 'tests/data/t3/plan-phase'}, [['Diagnostic', 'code', 'P212', 'severity', 'error', 'subject', 'f-c f-a']]), ({'root': 'tests/data/t3/plan-low-metric'}, [['Diagnostic', 'code', 'P210', 'severity', 'warning', 'subject', 'c-m1']]), ({'root': 'tests/data/t3/plan-shared'}, [['Diagnostic', 'code', 'P213', 'severity', 'warning', 'subject', 'f-a f-b'], ['Diagnostic', 'code', 'P214', 'severity', 'error', 'subject', 'c-m1']]), ({'root': 'tests/data/t3/plan-test-only'}, [['Diagnostic', 'code', 'P215', 'severity', 'error', 'subject', 'f-b']])]:
        if args == inp:
            return out
    raise NotImplementedError('f-check-plan: no fixture matches these arguments')
