# taskdagger stub for f-check-file-index signature-hash 32dbe274b04ef553
def manifest_file_index(*, root=None, include=None, entries=None):
    args = {'root': root, 'include': include, 'entries': entries}
    for inp, out in [({'root': 'tests/data/t3/index', 'include': ['src/*.py'], 'entries': ['src/a.py']}, [['Diagnostic', 'code', 'N008', 'severity', 'warning', 'subject', 'src/b.py']]), ({'root': 'tests/data/t3/index', 'include': [], 'entries': ['src/gone.py']}, [['Diagnostic', 'code', 'N010', 'severity', 'error', 'subject', 'src/gone.py']])]:
        if args == inp:
            return out
    raise NotImplementedError('f-check-file-index: no fixture matches these arguments')
