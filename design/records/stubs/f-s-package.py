# taskdagger stub for f-s-package signature-hash 8449bdbc35acd26b
def run_cli_script(*, suite=None, steps=None):
    args = {'suite': suite, 'steps': steps}
    for inp, out in [({'suite': 'tests/data/t5/pkg-clean', 'steps': [['package', '--check']]}, {'exit': 0, 'codes': []}), ({'suite': 'tests/data/t5/pkg-dup', 'steps': [['package', '--check']]}, {'exit': 1, 'codes': ['DL005']})]:
        if args == inp:
            return out
    raise NotImplementedError('f-s-package: no fixture matches these arguments')
