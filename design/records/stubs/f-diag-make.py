# taskdagger stub for f-diag-make signature-hash f727cf89aa2e4747
def Diagnostic(*, code=None, severity=None, message=None, subject=None):
    args = {'code': code, 'severity': severity, 'message': message, 'subject': subject}
    for inp, out in [({'code': 'L001', 'severity': 'error', 'message': 'm', 'subject': 'x'}, ['Diagnostic', 'code', 'L001', 'severity', 'error', 'subject', 'x'])]:
        if args == inp:
            return out
    raise NotImplementedError('f-diag-make: no fixture matches these arguments')
