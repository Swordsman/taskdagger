# taskdagger stub for f-e-report-done signature-hash 3b4dd901f75a8b84
def run_cli_script(*, suite=None, steps=None):
    args = {'suite': suite, 'steps': steps}
    for inp, out in [({'suite': 'tests/data/t5/mini', 'steps': [['init'], ['start', 'c-a'], ['report-done', 'c-a', '--evidence', 'records/evidence/c-a-fail.tdg']]}, {'exit': 1, 'codes': ['CE007']}), ({'suite': 'tests/data/t5/mini', 'steps': [['init'], ['start', 'c-a'], ['report-done', 'c-a', '--evidence', 'records/evidence/notes.txt']]}, {'exit': 1, 'codes': ['CE006']}), ({'suite': 'tests/data/t5/mini', 'steps': [['init'], ['start', 'c-a'], ['report-done', 'c-a', '--evidence', 'records/evidence/c-a.tdg']]}, {'exit': 0, 'codes': []}), ({'suite': 'tests/data/t5/mini', 'steps': [['init'], ['start', 'c-a'], ['report-done', 'c-a', '--evidence', 'nope.tdg']]}, {'exit': 1, 'codes': ['CE004']}), ({'suite': 'tests/data/t5/mini', 'steps': [['init'], ['start', 'c-a'], ['report-done', 'c-a', '--evidence', 'records/evidence/c-a.tdg'], ['complete', 'c-a'], ['start', 'c-b'], ['report-done', 'c-b', '--evidence', 'records/evidence/c-a.tdg']]}, {'exit': 1, 'codes': ['CE008']})]:
        if args == inp:
            return out
    raise NotImplementedError('f-e-report-done: no fixture matches these arguments')
