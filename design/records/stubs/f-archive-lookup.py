# taskdagger stub for f-archive-lookup signature-hash b8bdbfeec5a50c6e
def archive_lookup_verdict(*, saved=None, probe=None, conventions=None):
    args = {'saved': saved, 'probe': probe, 'conventions': conventions}
    for inp, out in [({'saved': ['f-add'], 'probe': 'f-add', 'conventions': None}, 'hit'), ({'saved': ['f-add'], 'probe': 'f-add', 'conventions': ['cv-b']}, 'hit_convention_mismatch'), ({'saved': ['f-add', 'f-sub'], 'probe': 'm-calc', 'conventions': None}, 'partial_warm_start:2/3'), ({'saved': ['f-add'], 'probe': 'f-add-v2', 'conventions': None}, 'warm_start_candidate'), ({'saved': ['f-add'], 'probe': 'f-other', 'conventions': None}, 'miss')]:
        if args == inp:
            return out
    raise NotImplementedError('f-archive-lookup: no fixture matches these arguments')
