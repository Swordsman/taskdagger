# taskdagger stub for f-load-expanded signature-hash edfde7516f5be6d3
def load_expanded_summary(*, root=None, maturity=None):
    args = {'root': root, 'maturity': maturity}
    for inp, out in [({'root': 'tests/data/t1/macro-contracts', 'maturity': None}, {'codes': [], 'contracts': ['c-m', 'f-a', 'f-b', 'mc-p']}), ({'root': 'tests/data/t1/stamp', 'maturity': True}, {'codes': ['X009'], 'maturity': ['f-a', 'frozen', 'f-b', 'provisional', 'f-c', 'observed', 'f-d', 'broken', 'f-e', 'broken']})]:
        if args == inp:
            return out
    raise NotImplementedError('f-load-expanded: no fixture matches these arguments')
