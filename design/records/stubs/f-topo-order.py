# taskdagger stub for f-topo-order signature-hash 56100106a61003be
def topo_order(*, nodes=None, edges=None):
    args = {'nodes': nodes, 'edges': edges}
    for inp, out in [({'nodes': ['c', 'a', 'b'], 'edges': [['a', 'b'], ['a', 'c']]}, {'cycle': None, 'order': ['a', 'b', 'c']}), ({'nodes': ['a', 'b', 'c'], 'edges': [['a', 'b'], ['b', 'c'], ['c', 'b']]}, {'cycle': ['b', 'c', 'b'], 'order': ['a']})]:
        if args == inp:
            return out
    raise NotImplementedError('f-topo-order: no fixture matches these arguments')
