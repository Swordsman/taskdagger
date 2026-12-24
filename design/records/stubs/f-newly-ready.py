# taskdagger stub for f-newly-ready signature-hash dad279b15978a0b7
def state_newly_ready(*, suite=None, events=None):
    args = {'suite': suite, 'events': events}
    for inp, out in [({'suite': 'tests/data/t3/exec/abc', 'events': [{'kind': 'start', 'task': 'a'}, {'kind': 'report-done', 'task': 'a'}, {'kind': 'complete', 'task': 'a'}]}, ['b'])]:
        if args == inp:
            return out
    raise NotImplementedError('f-newly-ready: no fixture matches these arguments')
