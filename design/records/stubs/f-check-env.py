# taskdagger stub for f-check-env signature-hash c5ea2342aab5a95e
def env_keys(*, env=None):
    args = {'env': env}
    for inp, out in [({'env': {'A': '1'}}, {'keys': ['A']}), ({'env': []}, {'keys': []})]:
        if args == inp:
            return out
    raise NotImplementedError('f-check-env: no fixture matches these arguments')
