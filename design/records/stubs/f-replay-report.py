# taskdagger stub for f-replay-report signature-hash 16d036452464712e
def archive_replay_report(*, saved=None):
    args = {'saved': saved}
    for inp, out in [({'saved': ['a']}, [{'task': 'a', 'verdict': 'hit', 'verify-chunk': True}, {'task': 'b', 'verdict': 'miss', 'verify-chunk': True}, {'task': 'c', 'verdict': 'miss', 'verify-chunk': True}])]:
        if args == inp:
            return out
    raise NotImplementedError('f-replay-report: no fixture matches these arguments')
