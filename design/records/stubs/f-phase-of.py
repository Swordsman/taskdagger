# taskdagger stub for f-phase-of signature-hash c394eb74e082a15f
def phase_of_text(*, id=None, text=None):
    args = {'id': id, 'text': text}
    for inp, out in [({'id': 'f-b', 'text': '(suite s :title "t" :version "1" :status draft) (phase p2 :order 2 :text "a") (contract c-a :level module :maturity provisional :phase p2 :hierarchy (contains f-b)) (contract f-b :level function :maturity provisional)'}, 2), ({'id': 'f-b', 'text': '(suite s :title "t" :version "1" :status draft) (contract f-b :level function :maturity provisional)'}, None)]:
        if args == inp:
            return out
    raise NotImplementedError('f-phase-of: no fixture matches these arguments')
