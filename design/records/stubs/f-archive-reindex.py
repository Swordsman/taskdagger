# taskdagger stub for f-archive-reindex signature-hash 3b67ab0992288aec
def archive_reindex_check(*, saved=None):
    args = {'saved': saved}
    for inp, out in [({'saved': ['f-add', 'f-sub']}, {'count': 2, 'verdict': 'hit'})]:
        if args == inp:
            return out
    raise NotImplementedError('f-archive-reindex: no fixture matches these arguments')
