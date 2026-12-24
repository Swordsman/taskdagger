# taskdagger stub for f-reachable signature-hash 9319eab9d75866fa
def reachable(*, nodes=None, edges=None, start=None):
    args = {'nodes': nodes, 'edges': edges, 'start': start}
    for inp, out in [({'nodes': ['a', 'b', 'c', 'd'], 'edges': [['a', 'b'], ['b', 'c'], ['d', 'a']], 'start': 'a'}, ['b', 'c'])]:
        if args == inp:
            return out
    raise NotImplementedError('f-reachable: no fixture matches these arguments')
