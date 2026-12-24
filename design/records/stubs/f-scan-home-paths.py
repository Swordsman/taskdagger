# taskdagger stub for f-scan-home-paths signature-hash 4ef3eaea457517d4
def scan_home_paths(*, name=None, text=None):
    args = {'name': name, 'text': text}
    for inp, out in [({'name': 'a.md', 'text': 'run references/tool.py'}, []), ({'name': 'a.md', 'text': 'see /home/joe/x'}, [['Diagnostic', 'code', 'PK004', 'severity', 'error', 'subject', 'a.md']]), ({'name': 'a.md', 'text': 'C:/Users/j/x'}, [['Diagnostic', 'code', 'PK004', 'severity', 'error', 'subject', 'a.md']])]:
        if args == inp:
            return out
    raise NotImplementedError('f-scan-home-paths: no fixture matches these arguments')
