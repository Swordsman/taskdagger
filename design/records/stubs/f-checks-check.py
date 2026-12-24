# taskdagger stub for f-checks-check signature-hash 67622e0d506e82f8
def check_codes(*, texts=None):
    args = {'texts': texts}
    for inp, out in [({'texts': ['s.tdg', '(suite s :title "t" :version "1" :status draft) (contract c-a :level function :interface (interface :checks ((check always :of c-a true))))']}, []), ({'texts': ['s.tdg', '(suite s :title "t" :version "1" :status draft) (contract c-a :level function :interface (interface :checks ((check never :of c-a false))))']}, [['Diagnostic', 'code', 'L541', 'severity', 'error', 'subject', 'check never']]), ({'texts': ['s.tdg', '(suite s :title "t" :version "1" :status draft) (contract c-a :level function :interface (interface :checks ((check bad :of c-a (/ 1 0)))))']}, [['Diagnostic', 'code', 'L540', 'severity', 'error', 'subject', 'check bad']])]:
        if args == inp:
            return out
    raise NotImplementedError('f-checks-check: no fixture matches these arguments')
