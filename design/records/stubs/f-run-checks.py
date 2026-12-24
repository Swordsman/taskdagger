# taskdagger stub for f-run-checks signature-hash c216e9fbed3e68d6
def run_checks_sample(*, root=None):
    args = {'root': root}
    for inp, out in [({'root': 'tests/data/t4/finding-suite'}, [['Diagnostic', 'code', 'E010', 'severity', 'error', 'subject', 'fd1 spec.tdg:3']])]:
        if args == inp:
            return out
    raise NotImplementedError('f-run-checks: no fixture matches these arguments')
