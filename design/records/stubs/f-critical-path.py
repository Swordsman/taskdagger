# taskdagger stub for f-critical-path signature-hash 6ba30e315a859c6d
def critical_path(*, nodes=None, edges=None, weights=None):
    args = {'nodes': nodes, 'edges': edges, 'weights': weights}
    for inp, out in [({'nodes': ['a', 'b', 'c', 'd'], 'edges': [['a', 'b'], ['a', 'c'], ['b', 'd'], ['c', 'd']], 'weights': {'a': 1, 'b': 5, 'c': 2, 'd': 1}}, {'length': 7, 'path': ['a', 'b', 'd']}), ({'nodes': ['a', 'b', 'c', 'd'], 'edges': [['a', 'b'], ['a', 'c'], ['b', 'd'], ['c', 'd']], 'weights': None}, {'length': 3, 'path': ['a', 'b', 'd']})]:
        if args == inp:
            return out
    raise NotImplementedError('f-critical-path: no fixture matches these arguments')
