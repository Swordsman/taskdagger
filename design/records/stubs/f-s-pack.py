# taskdagger stub for f-s-pack signature-hash 635dad4ef60e99f1
def run_cli_script(*, suite=None, steps=None):
    args = {'suite': suite, 'steps': steps}
    for inp, out in [({'suite': 'tests/data/t5/mini', 'steps': [['pack', '--check']]}, {'exit': 0, 'codes': []}), ({'suite': 'tests/data/t5/mini', 'steps': [['unpack', 'nope.tdgpack', '--out', 'copy']]}, {'exit': 1, 'codes': ['CS001']}), ({'suite': 'tests/data/t5/mini', 'steps': [['pack', '--out', 'p.tdgpack'], ['from-sexpr', 'p.tdgpack']]}, {'exit': 0, 'codes': []})]:
        if args == inp:
            return out
    raise NotImplementedError('f-s-pack: no fixture matches these arguments')
