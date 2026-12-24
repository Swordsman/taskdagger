# taskdagger stub for f-write-views signature-hash d830f863f3bcc7f9
def write_views_tmp(*, root=None):
    args = {'root': root}
    for inp, out in [({'root': 'tests/data/t4/views'}, ['E.md', 'F.md'])]:
        if args == inp:
            return out
    raise NotImplementedError('f-write-views: no fixture matches these arguments')
