# taskdagger stub for f-check-conventions signature-hash edc41b40cecde63f
def freeze_check_text(*, check=None, id=None, text=None):
    args = {'check': check, 'id': id, 'text': text}
    for inp, out in [({'check': 'check-conventions', 'id': 'c-a', 'text': '(contract c-a :level function :maturity provisional) (convention cv-u :kind units :rule "metres" :applies-to (c-a c-ghost))'}, [['Diagnostic', 'code', 'C290', 'severity', 'error', 'subject', 'c-a cv-u'], ['Diagnostic', 'code', 'C291', 'severity', 'info', 'subject', 'c-a cv-u']]), ({'check': 'check-conventions', 'id': 'c-a', 'text': '(contract c-a :level function :maturity provisional)'}, [])]:
        if args == inp:
            return out
    raise NotImplementedError('f-check-conventions: no fixture matches these arguments')
