# taskdagger stub for f-archive-list signature-hash 757437b6d685be2c
def archive_list_ids(*, saved=None):
    args = {'saved': saved}
    for inp, out in [({'saved': ['f-sub', 'f-add']}, ['f-add', 'f-sub'])]:
        if args == inp:
            return out
    raise NotImplementedError('f-archive-list: no fixture matches these arguments')
