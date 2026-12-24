# taskdagger stub for f-me-legacy-tests signature-hash c21ce81ef49bd2e9
def pytest_file(*, path=None):
    args = {'path': path}
    for inp, out in [({'path': 'tests/t5/test_multiedit_v2.py'}, {'failed': 0})]:
        if args == inp:
            return out
    raise NotImplementedError('f-me-legacy-tests: no fixture matches these arguments')
