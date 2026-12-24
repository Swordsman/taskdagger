# taskdagger stub for f-read-root signature-hash 97de60df8d99d15f
def root_summary(*, root=None):
    args = {'root': root}
    for inp, out in [({'root': 'tests/data/t1/tree/ok'}, {'codes': [], 'contains': ['a.tdg', 'sub/b.tdg'], 'records': 'rec'}), ({'root': 'tests/data/t1/tree/missing'}, {'codes': ['M008'], 'contains': [], 'records': '.taskdagger'}), ({'root': 'tests/data/t1/tree/escape'}, {'codes': ['M009', 'M009'], 'contains': ['a.tdg'], 'records': '.taskdagger'}), ({'root': 'tests/data/t1/tree/views'}, {'codes': ['M009'], 'contains': ['a.tdg'], 'records': '.taskdagger'}), ({'root': 'tests/data/t1/tree/two-roots'}, {'codes': ['M004'], 'contains': [], 'records': '.taskdagger'}), ({'root': 'tests/data/t1/tree/bad-dirs'}, {'codes': ['M012', 'M012'], 'contains': ['a.tdg', 'sub/b.tdg'], 'records': '.taskdagger'}), ({'root': 'tests/data/t1/tree/no-root'}, {'codes': ['M003'], 'contains': None, 'records': None})]:
        if args == inp:
            return out
    raise NotImplementedError('f-read-root: no fixture matches these arguments')
