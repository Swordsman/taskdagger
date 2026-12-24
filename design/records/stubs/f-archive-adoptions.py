# taskdagger stub for f-archive-adoptions signature-hash 7cc988102a2a6bc8
def archive_adoption_contracts(*, contract_id=None, saved=None):
    args = {'contract_id': contract_id, 'saved': saved}
    for inp, out in [({'contract_id': None, 'saved': None}, ['f-add', 'f-sub']), ({'contract_id': None, 'saved': None}, ['f-sub']), ({'contract_id': None, 'saved': []}, [])]:
        if args == inp:
            return out
    raise NotImplementedError('f-archive-adoptions: no fixture matches these arguments')
