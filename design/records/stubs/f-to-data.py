# taskdagger stub for f-to-data signature-hash ab9f3908151ed737
def to_data_canonical(*, py=None):
    args = {'py': py}
    for inp, out in [({'py': "{'b': None, 'a': [True, 2]}"}, '(:a (true 2) :b nil)'), ({'py': "{'test_path': 1, 'b-c': 2}"}, '(:b-c 2 :test_path 1)')]:
        if args == inp:
            return out
    raise NotImplementedError('f-to-data: no fixture matches these arguments')
