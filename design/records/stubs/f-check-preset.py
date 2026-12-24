# taskdagger stub for f-check-preset signature-hash db4f51ff5d91dabc
def check_of(*, name=None, text=None):
    args = {'name': name, 'text': text}
    for inp, out in [({'name': 'v2-wash', 'text': None}, []), ({'name': None, 'text': 'Wash until two passes come back empty.'}, [['Diagnostic', 'code', 'Y008', 'severity', 'error', 'subject', 'prompt']])]:
        if args == inp:
            return out
    raise NotImplementedError('f-check-preset: no fixture matches these arguments')
