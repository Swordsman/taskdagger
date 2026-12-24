# taskdagger stub for f-communities signature-hash 87d6b24ad7dee97b
def communities(*, nodes=None, edges=None):
    args = {'nodes': nodes, 'edges': edges}
    for inp, out in [({'nodes': ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h'], 'edges': [['a', 'b'], ['a', 'c'], ['a', 'd'], ['b', 'c'], ['b', 'd'], ['c', 'd'], ['e', 'f'], ['e', 'g'], ['e', 'h'], ['f', 'g'], ['f', 'h'], ['g', 'h'], ['d', 'e']]}, [['a', 'b', 'c', 'd'], ['e', 'f', 'g', 'h']]), ({'nodes': ['a', 'b', 'c'], 'edges': []}, [['a'], ['b'], ['c']]), ({'nodes': ['a', 'b'], 'edges': [['a', 'b']]}, [['a', 'b']])]:
        if args == inp:
            return out
    raise NotImplementedError('f-communities: no fixture matches these arguments')
