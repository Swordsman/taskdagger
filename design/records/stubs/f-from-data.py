# taskdagger stub for f-from-data signature-hash 859faa7f70693bcf
def from_data_repr(*, text=None):
    args = {'text': text}
    for inp, out in [({'text': '(:a-b 1 :c (true nil))'}, "{'a-b': 1, 'c': [True, None]}"), ({'text': '(:a 1 :b)'}, "[Kw('a'), 1, Kw('b')]")]:
        if args == inp:
            return out
    raise NotImplementedError('f-from-data: no fixture matches these arguments')
