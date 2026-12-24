# taskdagger stub for f-replay-events signature-hash 353711bd1d731294
def state_replay_same(*, suite=None, events=None):
    args = {'suite': suite, 'events': events}
    for inp, out in [({'suite': 'tests/data/t3/exec/abc', 'events': [{'kind': 'start', 'task': 'a'}, {'kind': 'report-done', 'task': 'a'}, {'kind': 'complete', 'task': 'a'}]}, 'SAME')]:
        if args == inp:
            return out
    raise NotImplementedError('f-replay-events: no fixture matches these arguments')
