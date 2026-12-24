# taskdagger stub for f-check-docs signature-hash 818ad59484fdbfda
def check_docs_tmp(*, root=None, mutate=None):
    args = {'root': root, 'mutate': mutate}
    for inp, out in [({'root': 'tests/data/t4/mini-suite', 'mutate': None}, []), ({'root': 'tests/data/t4/mini-suite', 'mutate': ['edit', 'glossary.md']}, [['Diagnostic', 'code', 'D002', 'severity', 'error', 'subject', 'glossary.md']]), ({'root': 'tests/data/t4/mini-suite', 'mutate': ['delete', 'plan.md']}, [['Diagnostic', 'code', 'D001', 'severity', 'error', 'subject', 'plan.md']]), ({'root': 'tests/data/t4/mini-suite', 'mutate': ['add', 'notes.md']}, [['Diagnostic', 'code', 'D003', 'severity', 'error', 'subject', 'notes.md']])]:
        if args == inp:
            return out
    raise NotImplementedError('f-check-docs: no fixture matches these arguments')
