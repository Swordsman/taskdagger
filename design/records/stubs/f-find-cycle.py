# taskdagger stub for f-find-cycle signature-hash bf614689349b4022
def find_cycle(*, nodes=None, edges=None):
    args = {'nodes': nodes, 'edges': edges}
    for inp, out in [({'nodes': ['x', 'y'], 'edges': [['x', 'y'], ['y', 'x']]}, ['x', 'y', 'x']), ({'nodes': ['x', 'y'], 'edges': [['x', 'y']]}, None)]:
        if args == inp:
            return out
    raise NotImplementedError('f-find-cycle: no fixture matches these arguments')
