# taskdagger stub for f-of-head signature-hash 2b23613e3ce83d58
def of_head_ids(*, suite=None, head=None):
    args = {'suite': suite, 'head': head}
    for inp, out in [({'suite': 'tests/data/t1/contains', 'head': 'why'}, ['w1', 'w2'])]:
        if args == inp:
            return out
    raise NotImplementedError('f-of-head: no fixture matches these arguments')
