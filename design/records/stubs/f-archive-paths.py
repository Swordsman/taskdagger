# taskdagger stub for f-archive-paths signature-hash 7fd4a9a23a8f6805
def archive_paths(*, root=None, flags=None, env=None):
    args = {'root': root, 'flags': flags, 'env': env}
    for inp, out in [({'root': 'r', 'flags': ['a', 'b'], 'env': {'TASKDAGGER_ARCHIVE': 'b:c'}}, ['a', 'b', 'c', 'r/.taskdagger/contract-archive']), ({'root': 'r', 'flags': [], 'env': []}, ['r/.taskdagger/contract-archive'])]:
        if args == inp:
            return out
    raise NotImplementedError('f-archive-paths: no fixture matches these arguments')
