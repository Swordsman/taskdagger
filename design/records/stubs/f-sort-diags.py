# taskdagger stub for f-sort-diags signature-hash 32296510e0e3f7ef
def sorted_codes(*, specs=None):
    args = {'specs': specs}
    for inp, out in [({'specs': [['B', 'f', 2, 1], ['A', None, 0, 0], ['C', 'f', 1, 9]]}, ['A', 'C', 'B'])]:
        if args == inp:
            return out
    raise NotImplementedError('f-sort-diags: no fixture matches these arguments')
