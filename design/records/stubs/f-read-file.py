# taskdagger stub for f-read-file signature-hash 7e839ea7c6aff1e6
def read_file(*, path=None):
    args = {'path': path}
    for inp, out in [({'path': 'tests/data/t0/two-forms.tdg'}, [['a', 1], ['b', 'x']])]:
        if args == inp:
            return out
    raise NotImplementedError('f-read-file: no fixture matches these arguments')
