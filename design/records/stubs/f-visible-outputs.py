# taskdagger stub for f-visible-outputs signature-hash 4c77a6cc9fed99e7
def state_visible_outputs(*, suite=None, events=None):
    args = {'suite': suite, 'events': events}
    for inp, out in [({'suite': 'tests/data/t3/exec/abc', 'events': [{'kind': 'start', 'task': 'a'}, {'kind': 'report-done', 'task': 'a'}, {'kind': 'complete', 'task': 'a'}]}, [])]:
        if args == inp:
            return out
    raise NotImplementedError('f-visible-outputs: no fixture matches these arguments')
