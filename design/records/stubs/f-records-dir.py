# taskdagger stub for f-records-dir signature-hash 11454fcf526a11bc
def records_dir(*, root=None):
    args = {'root': root}
    for inp, out in [({'root': 'tests/data/t1/tree/ok'}, 'rec'), ({'root': 'tests/data/t1/tree/no-root'}, '.taskdagger')]:
        if args == inp:
            return out
    raise NotImplementedError('f-records-dir: no fixture matches these arguments')
