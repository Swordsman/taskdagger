# taskdagger stub for f-k-break signature-hash 4ee39fdede8aa512
def run_cli_codes_in_copy(*, argv=None, suite=None):
    args = {'argv': argv, 'suite': suite}
    for inp, out in [({'argv': ['break-contract', 'c-a', 'fixture wrong'], 'suite': 'tests/data/t5/mini'}, {'exit': 0, 'codes': []}), ({'argv': ['break-contract', 'c-a', ''], 'suite': 'tests/data/t5/mini'}, {'exit': 1, 'codes': ['CC002']}), ({'argv': ['break-contract', 'c-zz', 'r'], 'suite': 'tests/data/t5/mini'}, {'exit': 1, 'codes': ['CC001']})]:
        if args == inp:
            return out
    raise NotImplementedError('f-k-break: no fixture matches these arguments')
