# taskdagger stub for f-run-check signature-hash 3c1c8e6e1253064b
def check_text(*, tree=None, check=None):
    args = {'tree': tree, 'check': check}
    for inp, out in [({'tree': '(contract f-a :level function :maturity frozen :fixtures ((fixture "x" :input () :expected-output 1)))', 'check': '(check has-fixtures :of f-a (> (len (get node "fixtures")) 0))'}, {'name': 'has-fixtures', 'of': 'f-a', 'held': True}), ({'tree': '(contract f-a :level function :maturity frozen)', 'check': '(check has-fixtures :of f-a (> (len (or (get node "fixtures") ())) 0))'}, {'name': 'has-fixtures', 'of': 'f-a', 'held': False}), ({'tree': '(contract f-a :level function :maturity frozen)', 'check': '(check bad :of f-a (/ 1 0))'}, [['Diagnostic', 'code', 'X020', 'severity', 'error', 'subject', 'check bad']])]:
        if args == inp:
            return out
    raise NotImplementedError('f-run-check: no fixture matches these arguments')
