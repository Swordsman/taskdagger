# taskdagger stub for f-records-path signature-hash e3f920a6e49c6e5f
def records_path(*, root=None, value=None):
    args = {'root': root, 'value': value}
    for inp, out in [({'root': 'tests/data/t5/mini-built', 'value': '.taskdagger/wash'}, 'records/wash'), ({'root': 'tests/data/t5/mini-built', 'value': '.taskdagger'}, 'records'), ({'root': 'tests/data/t4/wo-suite', 'value': '.taskdagger/stubs/'}, '.taskdagger/stubs'), ({'root': 'tests/data/t5/mini-built', 'value': 'notes/wash'}, 'notes/wash')]:
        if args == inp:
            return out
    raise NotImplementedError('f-records-path: no fixture matches these arguments')
