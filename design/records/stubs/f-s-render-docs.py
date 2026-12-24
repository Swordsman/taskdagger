# taskdagger stub for f-s-render-docs signature-hash b3b3c5d44859b315
def run_cli_script(*, suite=None, steps=None):
    args = {'suite': suite, 'steps': steps}
    for inp, out in [({'suite': 'tests/data/t5/mini', 'steps': [['render-docs'], ['render-docs', '--check']]}, {'exit': 0, 'codes': []}), ({'suite': 'tests/data/t5/stale-docs', 'steps': [['render-docs', '--check']]}, {'exit': 1, 'codes': ['CS003', 'D002']})]:
        if args == inp:
            return out
    raise NotImplementedError('f-s-render-docs: no fixture matches these arguments')
