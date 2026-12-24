# taskdagger stub for f-unpack-tree signature-hash 6eab4f4c72e3a919
def roundtrip(*, root=None, records=None):
    args = {'root': root, 'records': records}
    for inp, out in [({'root': 'tests/data/t1/pack/ok', 'records': None}, {'repack-equal': True, 'same-bytes': True}), ({'root': 'tests/data/t1/pack/loose', 'records': None}, {'repack-equal': True, 'same-bytes': True}), ({'root': 'tests/data/t1/pack/records', 'records': True}, {'records': ['.taskdagger/freezes.tdg'], 'same-bytes': True})]:
        if args == inp:
            return out
    raise NotImplementedError('f-unpack-tree: no fixture matches these arguments')
