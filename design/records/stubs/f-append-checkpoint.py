# taskdagger stub for f-append-checkpoint signature-hash 05c90f69021c5276
def store_checkpoints(*, events=None):
    args = {'events': events}
    for inp, out in [({'events': [{'kind': 'start', 'task': 'a'}, {'kind': 'note', 'text': 'n'}]}, [1, 2])]:
        if args == inp:
            return out
    raise NotImplementedError('f-append-checkpoint: no fixture matches these arguments')
