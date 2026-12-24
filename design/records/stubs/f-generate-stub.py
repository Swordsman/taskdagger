# taskdagger stub for f-generate-stub signature-hash 2e78642d643d367f
def stub_behaviour(*, suite=None, id=None, call=None, language=None):
    args = {'suite': suite, 'id': id, 'call': call, 'language': language}
    for inp, out in [({'suite': 'tests/data/t4/stub-suite', 'id': 'f-add', 'call': {'a': 1, 'b': 2}, 'language': None}, 3), ({'suite': 'tests/data/t4/stub-suite', 'id': 'f-add', 'call': {'a': 1, 'b': 2}, 'language': 'hy'}, 3), ({'suite': 'tests/data/t1/macro-contracts', 'id': 'f-a', 'call': {'a': 1, 'b': 2}, 'language': None}, 3)]:
        if args == inp:
            return out
    raise NotImplementedError('f-generate-stub: no fixture matches these arguments')
