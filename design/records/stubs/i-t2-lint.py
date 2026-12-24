# taskdagger stub for i-t2-lint signature-hash ea93cb4724402195
def integration(*, root=None, only=None, check=None, cases=None):
    args = {'root': root, 'only': only, 'check': check, 'cases': cases}
    for inp, out in [({'root': 'design', 'only': None, 'check': None, 'cases': None}, []), ({'root': 'tests/data/t2/broken-suite', 'only': ['L101', 'L206', 'L405'], 'check': None, 'cases': None}, [['Diagnostic', 'code', 'L101', 'severity', 'error', 'subject', 'what t-bad :for'], ['Diagnostic', 'code', 'L206', 'severity', 'warning', 'subject', 'w-alone'], ['Diagnostic', 'code', 'L405', 'severity', 'error', 'subject', 'f-bad']]), ({'root': 'design', 'only': None, 'check': 'bootstrap-agreement', 'cases': 'tools/test_check_tdg.py'}, True)]:
        if args == inp:
            return out
    raise NotImplementedError('i-t2-lint: no fixture matches these arguments')
