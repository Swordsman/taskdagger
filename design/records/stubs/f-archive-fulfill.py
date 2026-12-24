# taskdagger stub for f-archive-fulfill signature-hash db01f67773dce177
def archive_fulfill_scenario(*, scenario=None):
    args = {'scenario': scenario}
    for inp, out in [({'scenario': 'initial'}, {'status': 'built-tested', 'worker-calls': 1}), ({'scenario': 'adopt'}, {'status': 'reused-tested', 'worker-calls': 0, 'records': 1, 'entry-id': 'c-original'}), ({'scenario': 'adoption-exact'}, {'status': 'reused-exact', 'worker-calls': 0}), ({'scenario': 'strict'}, {'status': 'failed', 'worker-calls': 1, 'entries': 1, 'adoptions': 0, 'verdict': 'warm_start_candidate'}), ({'scenario': 'worker-mutation'}, {'status': 'built-tested', 'worker-calls': 1, 'labels': ['original']})]:
        if args == inp:
            return out
    raise NotImplementedError('f-archive-fulfill: no fixture matches these arguments')
