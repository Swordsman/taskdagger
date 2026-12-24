# taskdagger stub for f-archive-save signature-hash fbbab7f9ab33c452
def archive_save_files(*, id=None, evidence=None, force=None):
    args = {'id': id, 'evidence': evidence, 'force': force}
    for inp, out in [({'id': 'f-add', 'evidence': [True], 'force': None}, {'files': ['contract.tdg', 'entry.tdg', 'evidence.tdg', 'implementation_ref', 'work_order.md'], 'indexed': True}), ({'id': 'f-add', 'evidence': [], 'force': True}, {'files': ['contract.tdg', 'entry.tdg', 'evidence.tdg', 'implementation_ref', 'work_order.md'], 'indexed': True})]:
        if args == inp:
            return out
    raise NotImplementedError('f-archive-save: no fixture matches these arguments')
