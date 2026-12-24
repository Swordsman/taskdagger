# taskdagger stub for f-contract-digest signature-hash 000745b603decec6
def digest_of(*, texts=None, id=None):
    args = {'texts': texts, 'id': id}
    for inp, out in [({'texts': ['s.tdg', '(suite s :title "t" :version "1" :status draft :contains ("m.tdg"))', 'm.tdg', '(macro leaf (id) :doc "d" `(contract ~id :level function :maturity provisional)) (leaf f-a)'], 'id': 'f-a'}, '(contract f-a :level function :maturity provisional)')]:
        if args == inp:
            return out
    raise NotImplementedError('f-contract-digest: no fixture matches these arguments')
