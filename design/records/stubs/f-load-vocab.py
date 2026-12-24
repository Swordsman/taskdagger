# taskdagger stub for f-load-vocab signature-hash feffd781ff370618
def vocab_summary():
    args = {}
    for inp, out in [({}, {'has-contract': True, 'has-why': True, 'verbs-include-checks': True})]:
        if args == inp:
            return out
    raise NotImplementedError('f-load-vocab: no fixture matches these arguments')
