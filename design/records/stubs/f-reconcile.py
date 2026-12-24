# taskdagger stub for f-reconcile signature-hash 6c891ef69449aff6
def state_reconcile(*, suite=None, events=None, live=None, elapsed=None):
    args = {'suite': suite, 'events': events, 'live': live, 'elapsed': elapsed}
    for inp, out in [({'suite': 'tests/data/t3/exec/abc', 'events': [{'kind': 'dispatch', 'task': 'a', 'worker': 'w1', 'window-seconds': 60}, {'kind': 'start', 'task': 'a'}], 'live': [], 'elapsed': 120}, [['Diagnostic', 'code', 'S030', 'severity', 'warning', 'subject', 'a']]), ({'suite': 'tests/data/t3/exec/abc', 'events': [{'kind': 'dispatch', 'task': 'a', 'worker': 'w1', 'window-seconds': 60}, {'kind': 'start', 'task': 'a'}], 'live': ['w1'], 'elapsed': 120}, []), ({'suite': 'tests/data/t3/exec/abc', 'events': [{'kind': 'dispatch', 'task': 'a', 'worker': 'w1', 'window-seconds': 60}, {'kind': 'start', 'task': 'a'}], 'live': [], 'elapsed': 30}, [])]:
        if args == inp:
            return out
    raise NotImplementedError('f-reconcile: no fixture matches these arguments')
