# taskdagger stub for f-contract-handlers signature-hash 0c8b07694eb9b7b1
def handler_names(*, module=None):
    args = {'module': module}
    for inp, out in [({'module': 'contract'}, ['archive-info', 'archive-list', 'archive-lookup', 'archive-reindex', 'archive-save', 'break-contract', 'contract-hash', 'contract-validate', 'freeze-check', 'freeze-contract', 'lint', 'promote-contract', 'replay-report', 'stub', 'verify-hashes'])]:
        if args == inp:
            return out
    raise NotImplementedError('f-contract-handlers: no fixture matches these arguments')
