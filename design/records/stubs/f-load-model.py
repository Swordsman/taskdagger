# taskdagger stub for f-load-model signature-hash 606c23d2f656b53c
def model_contracts(*, root=None):
    args = {'root': root}
    for inp, out in [({'root': 'tests/data/t1/macro-contracts'}, {'codes': [], 'contracts': ['c-m', 'f-a', 'f-b', 'mc-p']})]:
        if args == inp:
            return out
    raise NotImplementedError('f-load-model: no fixture matches these arguments')
