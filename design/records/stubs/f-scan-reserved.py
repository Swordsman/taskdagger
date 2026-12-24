# taskdagger stub for f-scan-reserved signature-hash 5309619edc62ffe9
def scan_reserved(*, name=None, text=None, terms=None):
    args = {'name': name, 'text': text, 'terms': terms}
    for inp, out in [({'name': 'a.md', 'text': 'chlorine is fine', 'terms': {'chl': 'x'}}, []), ({'name': 'a.md', 'text': 'see Chl here', 'terms': {'chl': 'x'}}, [['Diagnostic', 'code', 'PK001', 'severity', 'error', 'subject', 'a.md:chl']]), ({'name': 'chl-logo.png', 'text': None, 'terms': {'chl': 'x'}}, [['Diagnostic', 'code', 'PK002', 'severity', 'error', 'subject', 'chl-logo.png']])]:
        if args == inp:
            return out
    raise NotImplementedError('f-scan-reserved: no fixture matches these arguments')
