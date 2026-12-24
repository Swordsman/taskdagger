# taskdagger stub for m-contracts-to-source signature-hash ea93cb4724402195
def check(*, root=None):
    args = {'root': root}
    for inp, out in [({'root': 'design'}, {'changed': []}), ({'root': 'tests/data/t5/half-migrated'}, [['Diagnostic', 'code', 'M012', 'severity', 'error', 'subject', 'contracts']])]:
        if args == inp:
            return out
    raise NotImplementedError('m-contracts-to-source: no fixture matches these arguments')
