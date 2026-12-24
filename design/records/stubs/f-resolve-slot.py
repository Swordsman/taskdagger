# taskdagger stub for f-resolve-slot signature-hash 97609ca0440e21c0
def slot_summary(*, slot=None):
    args = {'slot': slot}
    for inp, out in [({'slot': None}, {'kind': 'preset', 'target': 'v2-wash'}), ({'slot': 'none'}, {'kind': 'none', 'target': None}), ({'slot': ['program', 'mypkg.wash:run']}, {'kind': 'program', 'target': 'mypkg.wash:run'}), ({'slot': ['skill', 'context-window-washing']}, {'kind': 'skill', 'target': 'context-window-washing'})]:
        if args == inp:
            return out
    raise NotImplementedError('f-resolve-slot: no fixture matches these arguments')
