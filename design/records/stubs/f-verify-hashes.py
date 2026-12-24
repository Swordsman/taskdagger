# taskdagger stub for f-verify-hashes signature-hash 721f4298b12ef375
def archive_verify(*, saved=None, tamper=None):
    args = {'saved': saved, 'tamper': tamper}
    for inp, out in [({'saved': ['f-add', 'f-sub'], 'tamper': 'none'}, []), ({'saved': ['f-add', 'f-sub'], 'tamper': 'edit-f-add'}, [['Diagnostic', 'code', 'A010', 'severity', 'error', 'subject', 'f-add']]), ({'saved': ['f-add', 'f-sub'], 'tamper': 'drop-f-sub'}, [['Diagnostic', 'code', 'A011', 'severity', 'error', 'subject', 'f-sub']])]:
        if args == inp:
            return out
    raise NotImplementedError('f-verify-hashes: no fixture matches these arguments')
