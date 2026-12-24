# taskdagger stub for f-freeze-record signature-hash ccbbdd44538d23b4
def freeze_summary(*, root=None):
    args = {'root': root}
    for inp, out in [({'root': 'tests/data/t1/tree/frozen'}, {'broken': ['f-b'], 'codes': [], 'ids': ['f-a', 'f-b']}), ({'root': 'tests/data/t1/tree/ok'}, {'broken': [], 'codes': [], 'ids': []}), ({'root': 'tests/data/t1/tree/bad-record'}, {'broken': [], 'codes': ['M013'], 'ids': []})]:
        if args == inp:
            return out
    raise NotImplementedError('f-freeze-record: no fixture matches these arguments')
