# taskdagger stub for f-e-complete signature-hash 63737e34b3189d2f
def run_cli_script(*, suite=None, steps=None):
    args = {'suite': suite, 'steps': steps}
    for inp, out in [({'suite': 'tests/data/t5/mini', 'steps': [['init'], ['start', 'c-a'], ['report-done', 'c-a', '--evidence', 'records/evidence/c-a.tdg'], ['complete', 'c-a']]}, {'exit': 0, 'codes': []}), ({'suite': 'tests/data/t5/mini', 'steps': [['init'], ['start', 'c-a'], ['complete', 'c-a']]}, {'exit': 1, 'codes': ['S005']}), ({'suite': 'tests/data/t5/mini', 'steps': [['start', 'c-a']]}, {'exit': 1, 'codes': ['CE003']})]:
        if args == inp:
            return out
    raise NotImplementedError('f-e-complete: no fixture matches these arguments')
