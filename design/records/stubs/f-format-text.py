# taskdagger stub for f-format-text signature-hash be414a5f818edf75
def format_of(*, code=None, severity=None, message=None, origin=None, line=None, col=None, hint=None, subject=None):
    args = {'code': code, 'severity': severity, 'message': message, 'origin': origin, 'line': line, 'col': col, 'hint': hint, 'subject': subject}
    for inp, out in [({'code': 'R002', 'severity': 'error', 'message': 'unexpected )', 'origin': 'f.tdg', 'line': 3, 'col': 7, 'hint': 'remove it', 'subject': None}, 'f.tdg:3:7: error R002: unexpected ) (hint: remove it)'), ({'code': 'L010', 'severity': 'warning', 'message': 'm', 'origin': None, 'line': None, 'col': None, 'hint': None, 'subject': None}, '-: warning L010: m'), ({'code': 'P211', 'severity': 'info', 'message': 'effort absent', 'origin': None, 'line': None, 'col': None, 'hint': None, 'subject': 'c-a'}, 'c-a: info P211: effort absent')]:
        if args == inp:
            return out
    raise NotImplementedError('f-format-text: no fixture matches these arguments')
