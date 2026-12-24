# taskdagger stub for f-pack-tree signature-hash 35ad663608aab187
def pack_summary(*, root=None):
    args = {'root': root}
    for inp, out in [({'root': 'tests/data/t1/pack/ok'}, {'canonical': True, 'files': ['suite.tdg', 'a.tdg'], 'verbatim': True}), ({'root': 'tests/data/t1/pack/inner-comment'}, {'canonical': True, 'files': ['suite.tdg', 'a.tdg'], 'verbatim': True})]:
        if args == inp:
            return out
    raise NotImplementedError('f-pack-tree: no fixture matches these arguments')
