# taskdagger stub for f-worker-counts signature-hash e33afb64a91056e7
def worker_counts(*, root=None):
    args = {'root': root}
    for inp, out in [({'root': 'tests/data/t4/wash-records'}, [['w1', 1, 1200, True], ['w2', 2, 3000, False]])]:
        if args == inp:
            return out
    raise NotImplementedError('f-worker-counts: no fixture matches these arguments')
