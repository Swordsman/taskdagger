# taskdagger stub for f-base-env signature-hash 6775b9fcbd43afe5
def env_summary():
    args = {}
    for inp, out in [({}, {'has-contract': True, 'has-cite': True, 'has-check': True, 'has-macro': True, 'has-form-of': True})]:
        if args == inp:
            return out
    raise NotImplementedError('f-base-env: no fixture matches these arguments')
