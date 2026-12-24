# taskdagger stub for f-wash-start signature-hash 4db0faeba405f857
def wash_start_summary(*, phase=None, about=None, washer=None, existing=None):
    args = {'phase': phase, 'about': about, 'washer': washer, 'existing': existing}
    for inp, out in [({'phase': 'worker', 'about': 'parser module', 'washer': 'w7', 'existing': None}, {'id': 'w7-worker-1', 'closed': False, 'tokens': 0}), ({'phase': 'worker', 'about': 'x', 'washer': 'w7', 'existing': ['w7-worker-1', 'w8-worker-1']}, {'id': 'w7-worker-2', 'closed': False, 'tokens': 0})]:
        if args == inp:
            return out
    raise NotImplementedError('f-wash-start: no fixture matches these arguments')
