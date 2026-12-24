# taskdagger stub for f-levels signature-hash 620b4e3b5e254d96
def levels(*, nodes=None, edges=None):
    args = {'nodes': nodes, 'edges': edges}
    for inp, out in [({'nodes': ['a', 'b', 'c', 'x', 'p', 'q'], 'edges': [['a', 'b'], ['b', 'c'], ['p', 'q'], ['q', 'p']]}, {'levels': {'a': 0, 'b': 1, 'c': 2, 'x': 0}, 'unplaced': ['p', 'q']})]:
        if args == inp:
            return out
    raise NotImplementedError('f-levels: no fixture matches these arguments')
