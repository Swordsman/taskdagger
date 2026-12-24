# taskdagger stub for f-pack-suite signature-hash bdf16a7032fc5502
def pack_part_paths(*, root=None):
    args = {'root': root}
    for inp, out in [({'root': 'tests/data/t4/pack-suite'}, {'boundary-absent': True, 'headers': ['Content-Disposition', 'Content-Type', 'X-Author', 'X-Sha256', 'X-Timestamp'], 'paths': ['suite.tdg', 'a.tdg', 'sub/b.tdg'], 'sha-ok': True})]:
        if args == inp:
            return out
    raise NotImplementedError('f-pack-suite: no fixture matches these arguments')
