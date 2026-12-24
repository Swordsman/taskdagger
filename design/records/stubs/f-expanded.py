# taskdagger stub for f-expanded signature-hash 0f09cb0274e82633
def expanded_summary(*, texts=None):
    args = {'texts': texts}
    for inp, out in [({'texts': ['s.tdg', '(suite s :title "t" :version "1" :status draft :contains ("m.tdg"))', 'm.tdg', '(macro leaf (id) :doc "d" `(contract ~id :level function :maturity provisional)) (leaf f-a)']}, {'contracts': ['f-a'], 'expansion': True, 'files': ['m.tdg']}), ({'texts': ['s.tdg', '(suite s :title "t" :version "1" :status draft :contains ("c.tdg"))', 'c.tdg', '(contract f-b :level function :maturity provisional)']}, {'contracts': ['f-b'], 'expansion': False, 'files': ['c.tdg']})]:
        if args == inp:
            return out
    raise NotImplementedError('f-expanded: no fixture matches these arguments')
