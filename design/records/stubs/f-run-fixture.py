# taskdagger stub for f-run-fixture signature-hash eb271d3066546ca9
def run_sample_fixture(*, sample=None):
    args = {'sample': sample}
    for inp, out in [({'sample': 'pass'}, {'ok': True}), ({'sample': 'wrong'}, {'ok': False}), ({'sample': 'error-code'}, {'ok': True}), ({'sample': 'no-entry'}, {'ok': False}), ({'sample': 'both-expectations'}, {'ok': False}), ({'sample': 'unordered'}, {'ok': True}), ({'sample': 'kwargs'}, {'ok': True})]:
        if args == inp:
            return out
    raise NotImplementedError('f-run-fixture: no fixture matches these arguments')
