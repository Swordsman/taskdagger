# taskdagger stub for f-run-contract signature-hash 62226a491fb423bc
def run_contract_oks(*, suite=None, id=None):
    args = {'suite': suite, 'id': id}
    for inp, out in [({'suite': 'tests/data/t1/fixture-suite', 'id': 'f-add'}, [True, True])]:
        if args == inp:
            return out
    raise NotImplementedError('f-run-contract: no fixture matches these arguments')
