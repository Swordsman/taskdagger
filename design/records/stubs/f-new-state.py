# taskdagger stub for f-new-state signature-hash 1a9a98918f1f8d1e
def state_new_summary(*, suite=None):
    args = {'suite': suite}
    for inp, out in [({'suite': 'tests/data/t3/exec/abc'}, {'chunks': {'ch1': 'pending', 'ch2': 'pending'}, 'contracts': {'a': 'frozen', 'b': 'provisional', 'c': 'provisional'}, 'revision': 0, 'schema': 3, 'tasks': {'a': 'ready', 'b': 'pending', 'c': 'pending'}})]:
        if args == inp:
            return out
    raise NotImplementedError('f-new-state: no fixture matches these arguments')
