# taskdagger stub for f-scan-base64 signature-hash d9499aa1fef1cb29
def scan_base64_of(*, name=None, run=None, binary=None):
    args = {'name': name, 'run': run, 'binary': binary}
    for inp, out in [({'name': 'a.md', 'run': 199, 'binary': None}, []), ({'name': 'a.md', 'run': 200, 'binary': None}, [['Diagnostic', 'code', 'PK003', 'severity', 'error', 'subject', 'a.md']]), ({'name': 'x.png', 'run': 500, 'binary': True}, [])]:
        if args == inp:
            return out
    raise NotImplementedError('f-scan-base64: no fixture matches these arguments')
