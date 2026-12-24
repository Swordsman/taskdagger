# taskdagger stub for f-find-suite-files signature-hash 2c035d2321374e56
def find_suite_files(*, root=None):
    args = {'root': root}
    for inp, out in [({'root': 'tests/data/t0/suite-tree'}, ['a.tdg', 'sub/b.tdg'])]:
        if args == inp:
            return out
    raise NotImplementedError('f-find-suite-files: no fixture matches these arguments')
