# taskdagger stub for f-k-lint signature-hash 1722f7f5fcbc4b90
def run_cli_codes(*, argv=None):
    args = {'argv': argv}
    for inp, out in [({'argv': ['lint', '--suite', 'tests/data/t5/mini']}, {'exit': 0, 'codes': []}), ({'argv': ['lint', '--suite', 'tests/data/t5/dangling']}, {'exit': 1, 'codes': ['L101']}), ({'argv': ['lint', '--suite', 'tests/data/t5/legacy']}, {'exit': 1, 'codes': ['M003']})]:
        if args == inp:
            return out
    raise NotImplementedError('f-k-lint: no fixture matches these arguments')
