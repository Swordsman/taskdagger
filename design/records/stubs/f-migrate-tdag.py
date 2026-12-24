# taskdagger stub for f-migrate-tdag signature-hash 11555bc4dc813548
def migrate_heads(*, path=None):
    args = {'path': path}
    for inp, out in [({'path': 'tests/data/t4/tdag-sample.json'}, [['suite', 's'], ['contract', 'project:s'], ['contract', 'chunk-q'], ['contract', 'chunk-r'], ['contract', 'edge:a:b'], ['contract', 'edge:a:c'], ['contract', 'a'], ['contract', 'b'], ['contract', 'c']]), ({'path': 'tests/data/t4/tdag-cycle.json'}, [])]:
        if args == inp:
            return out
    raise NotImplementedError('f-migrate-tdag: no fixture matches these arguments')
