# taskdagger stub for f-q-completion-report signature-hash e14da132966b9b82
def run_cli_codes(*, argv=None):
    args = {'argv': argv}
    for inp, out in [({'argv': ['completion-report', '--suite', 'tests/data/t5/mini-unverified']}, {'exit': 1, 'codes': []}), ({'argv': ['completion-report', '--suite', 'tests/data/t5/mini-done']}, {'exit': 0, 'codes': []}), ({'argv': ['completion-report', '--suite', 'tests/data/t5/mini']}, {'exit': 1, 'codes': []})]:
        if args == inp:
            return out
    raise NotImplementedError('f-q-completion-report: no fixture matches these arguments')
