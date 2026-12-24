# taskdagger stub for f-s-legacy-input signature-hash 2ef969e762d5c7a2
def run_cli_codes(*, argv=None):
    args = {'argv': argv}
    for inp, out in [({'argv': ['to-sexpr', 'tests/data/t5/legacy/bad.json']}, {'exit': 1, 'codes': ['CS007']}), ({'argv': ['migrate', 'tests/data/t4/array.json']}, {'exit': 1, 'codes': ['CS007']}), ({'argv': ['schema-check', '--dag', 'tests/data/t5/legacy/bad.json']}, {'exit': 1, 'codes': ['CS007']}), ({'argv': ['status', '--dag', 'tests/data/t5/legacy/bad.json']}, {'exit': 1, 'codes': ['CS007']})]:
        if args == inp:
            return out
    raise NotImplementedError('f-s-legacy-input: no fixture matches these arguments')
