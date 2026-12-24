# taskdagger stub for f-diag-plist signature-hash dbff9463be92ad6a
def plist_of(*, code=None, severity=None, message=None):
    args = {'code': code, 'severity': severity, 'message': message}
    for inp, out in [({'code': 'L001', 'severity': 'info', 'message': 'm'}, {'code': 'L001', 'message': 'm', 'severity': 'info'})]:
        if args == inp:
            return out
    raise NotImplementedError('f-diag-plist: no fixture matches these arguments')
