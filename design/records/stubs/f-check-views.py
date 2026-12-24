# taskdagger stub for f-check-views signature-hash 7d19cf4eb8b40a44
def check_views_tmp(*, root=None, mutate=None):
    args = {'root': root, 'mutate': mutate}
    for inp, out in [({'root': 'tests/data/t4/views', 'mutate': None}, []), ({'root': 'tests/data/t4/views', 'mutate': ['edit', 'F.md']}, [['Diagnostic', 'code', 'D011', 'severity', 'error', 'subject', 'F.md']]), ({'root': 'tests/data/t4/views', 'mutate': ['delete', 'E.md']}, [['Diagnostic', 'code', 'D010', 'severity', 'error', 'subject', 'E.md']])]:
        if args == inp:
            return out
    raise NotImplementedError('f-check-views: no fixture matches these arguments')
