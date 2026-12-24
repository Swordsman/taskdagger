# taskdagger stub for f-defaults signature-hash 6e5ccd1044e0c4e3
def manifest_defaults_pick():
    args = {}
    for inp, out in [({}, {'chunk-gate': 'contract', 'mode': 'validated', 'retry-max': 3, 'threshold': 50, 'worker-wash': False})]:
        if args == inp:
            return out
    raise NotImplementedError('f-defaults: no fixture matches these arguments')
