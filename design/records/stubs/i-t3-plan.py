# taskdagger stub for i-t3-plan signature-hash ea93cb4724402195
def integration(*, root=None):
    args = {'root': root}
    for inp, out in [({'root': 'design'}, []), ({'root': 'tests/data/t3/broken-plan'}, [['Diagnostic', 'code', 'P201', 'severity', 'error', 'subject', 'f-a -> f-b -> f-a'], ['Diagnostic', 'code', 'P202', 'severity', 'error', 'subject', 'f-c f-ghost'], ['Diagnostic', 'code', 'P205', 'severity', 'error', 'subject', 'src/x.hy'], ['Diagnostic', 'code', 'P206', 'severity', 'error', 'subject', 'c-m2']])]:
        if args == inp:
            return out
    raise NotImplementedError('i-t3-plan: no fixture matches these arguments')
