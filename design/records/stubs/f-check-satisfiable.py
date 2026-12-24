# taskdagger stub for f-check-satisfiable signature-hash ca74d194a98cc877
def freeze_check_text(*, check=None, id=None, text=None, evidence_oks=None):
    args = {'check': check, 'id': id, 'text': text, 'evidence_oks': evidence_oks}
    for inp, out in [({'check': 'check-satisfiable', 'id': 'c-a', 'text': '(contract c-a :level function :maturity provisional)', 'evidence_oks': None}, [['Diagnostic', 'code', 'C271', 'severity', 'info', 'subject', 'c-a']]), ({'check': 'check-satisfiable', 'id': 'c-a', 'text': '(contract c-a :level function :maturity provisional)', 'evidence_oks': None}, [['Diagnostic', 'code', 'C270', 'severity', 'error', 'subject', 'c-a fixture tsc-stderr']]), ({'check': 'check-satisfiable', 'id': 'c-a', 'text': '(contract c-a :level function :maturity provisional)', 'evidence_oks': None}, [])]:
        if args == inp:
            return out
    raise NotImplementedError('f-check-satisfiable: no fixture matches these arguments')
