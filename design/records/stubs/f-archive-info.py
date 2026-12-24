# taskdagger stub for f-archive-info signature-hash 74083bfd3daa8aa2
def archive_info_id(*, saved=None):
    args = {'saved': saved}
    for inp, out in [({'saved': ['f-add']}, {'executor-authored': False, 'hash-recipe-version': 2, 'id': 'f-add'})]:
        if args == inp:
            return out
    raise NotImplementedError('f-archive-info: no fixture matches these arguments')
