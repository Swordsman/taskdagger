# taskdagger stub for f-human-gates signature-hash 98a852bfda6b796b
def manifest_human_gates(*, patterns=None, ids=None):
    args = {'patterns': patterns, 'ids': ids}
    for inp, out in [({'patterns': ['deploy-*'], 'ids': ['build', 'deploy-prod', 'deploy-ci']}, ['deploy-ci', 'deploy-prod']), ({'patterns': [], 'ids': ['a']}, [])]:
        if args == inp:
            return out
    raise NotImplementedError('f-human-gates: no fixture matches these arguments')
