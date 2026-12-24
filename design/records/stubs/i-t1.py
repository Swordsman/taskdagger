# taskdagger stub for i-t1 signature-hash ea93cb4724402195
def integration(*, root=None, tiers=None, pack=None):
    args = {'root': root, 'tiers': tiers, 'pack': pack}
    for inp, out in [({'root': 'design', 'tiers': None, 'pack': None}, []), ({'root': 'design', 'tiers': ['c-t0', 'c-t1'], 'pack': None}, []), ({'root': 'design', 'tiers': None, 'pack': True}, []), ({'root': 'tests/data/t1/dup-id', 'tiers': None, 'pack': None}, [['Diagnostic', 'code', 'M001', 'severity', 'error', 'subject', 'w1']])]:
        if args == inp:
            return out
    raise NotImplementedError('i-t1: no fixture matches these arguments')
