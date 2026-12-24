# taskdagger stub for f-s-render-views signature-hash 94c6b139984c4860
def run_cli_script(*, suite=None, steps=None):
    args = {'suite': suite, 'steps': steps}
    for inp, out in [({'suite': 'tests/data/t5/views', 'steps': [['render-views'], ['render-views', '--check']]}, {'exit': 0, 'codes': []}), ({'suite': 'tests/data/t5/stale-views', 'steps': [['render-views', '--check']]}, {'exit': 1, 'codes': ['CS005', 'D011']})]:
        if args == inp:
            return out
    raise NotImplementedError('f-s-render-views: no fixture matches these arguments')
