# taskdagger stub for f-check-libraries signature-hash 601eca12e2b24346
def freeze_check_text(*, check=None, id=None, text=None):
    args = {'check': check, 'id': id, 'text': text}
    for inp, out in [({'check': 'check-libraries', 'id': 'c-mcp', 'text': '(contract c-mcp :level module :maturity provisional :interface (interface :invariants ("external mcp")))'}, [['Diagnostic', 'code', 'C260', 'severity', 'warning', 'subject', 'c-mcp mcp']]), ({'check': 'check-libraries', 'id': 'c-mcp', 'text': '(contract c-mcp :level module :maturity provisional :interface (interface :invariants ("external mcp")) :libraries ((library "mcp" :version "2.0.0" :verified-at "2026-08-25")))'}, [])]:
        if args == inp:
            return out
    raise NotImplementedError('f-check-libraries: no fixture matches these arguments')
