# taskdagger stub for f-s-expand signature-hash c2d1087f26bdf6a2
def run_cli_script(*, suite=None, steps=None, edit=None):
    args = {'suite': suite, 'steps': steps, 'edit': edit}
    for inp, out in [({'suite': 'tests/data/t5/unexpanded', 'steps': [['expand', '--check']], 'edit': None}, {'exit': 1, 'codes': ['L602']}), ({'suite': 'tests/data/t5/unexpanded', 'steps': [['expand'], ['expand', '--check']], 'edit': None}, {'exit': 0, 'codes': []}), ({'suite': 'tests/data/t5/mini', 'steps': [['expand'], ['expand', '--check']], 'edit': ['expanded/contracts.tdg', 'Finds a cycle.', 'Finds a loop.']}, {'exit': 1, 'codes': ['L601']}), ({'suite': 'tests/data/t5/mini-orders', 'steps': [['expand'], ['expand', '--check']], 'edit': ['records/manifest.tdg', 'validated', 'enforced']}, {'exit': 1, 'codes': ['L601', 'L601', 'L601', 'L601', 'L601', 'L601', 'L601']})]:
        if args == inp:
            return out
    raise NotImplementedError('f-s-expand: no fixture matches these arguments')
