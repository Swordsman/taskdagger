# taskdagger stub for f-write-stub signature-hash e7f279444c5c0f91
def write_stub_tmp(*, id=None, twice=None):
    args = {'id': id, 'twice': twice}
    for inp, out in [({'id': 'f-add', 'twice': None}, '.taskdagger/stubs/f-add.py'), ({'id': 'f-add', 'twice': True}, None)]:
        if args == inp:
            return out
    raise NotImplementedError('f-write-stub: no fixture matches these arguments')
