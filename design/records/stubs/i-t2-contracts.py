# taskdagger stub for i-t2-contracts signature-hash ea93cb4724402195
def integration(*, root=None, mode=None):
    args = {'root': root, 'mode': mode}
    for inp, out in [({'root': 'design', 'mode': 'validated'}, {'structural-errors': []}), ({'root': 'tests/data/t2/freeze-defects', 'mode': 'validated'}, {'blocked': [['c-docstore', 'C221'], ['c-link', 'C251'], ['c-note', 'C230'], ['c-read', 'C211']]})]:
        if args == inp:
            return out
    raise NotImplementedError('i-t2-contracts: no fixture matches these arguments')
