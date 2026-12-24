# taskdagger stub for f-children signature-hash 5c0c3677aee68b4e
def children_ids(*, suite=None, id=None):
    args = {'suite': suite, 'id': id}
    for inp, out in [({'suite': 'tests/data/t1/contains', 'id': 'c-root'}, ['c-a', 'c-b'])]:
        if args == inp:
            return out
    raise NotImplementedError('f-children: no fixture matches these arguments')
