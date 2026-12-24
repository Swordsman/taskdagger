# taskdagger stub for f-export-schema signature-hash 112014d3800f6476
def schema_of_vocab(*, paths=None, head=None):
    args = {'paths': paths, 'head': head}
    for inp, out in [({'paths': ['tests/data/t4/mini-vocab.tdg'], 'head': None}, ['option']), ({'paths': ['tests/data/t4/mini-vocab.tdg'], 'head': 'option'}, '(form-schema option :args (sym) :rest nil :fields ((field reason :type str :required true)))')]:
        if args == inp:
            return out
    raise NotImplementedError('f-export-schema: no fixture matches these arguments')
