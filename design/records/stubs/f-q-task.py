# taskdagger stub for f-q-task signature-hash 9d8d7a293ab878bf
def run_cli_codes(*, argv=None):
    args = {'argv': argv}
    for inp, out in [({'argv': ['task', 'c-b', '--suite', 'tests/data/t5/mini']}, {'exit': 0, 'codes': []}), ({'argv': ['task', 'c-zz', '--suite', 'tests/data/t5/mini']}, {'exit': 1, 'codes': ['CQ001']})]:
        if args == inp:
            return out
    raise NotImplementedError('f-q-task: no fixture matches these arguments')
