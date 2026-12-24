# taskdagger stub for f-ref-edges signature-hash 2dbe25f33597be44
def ref_edges_text(*, text=None):
    args = {'text': text}
    for inp, out in [({'text': '(suite s :title "t" :version "1" :status draft) (why w1 :term a :text "x") (contract c-a :level module :maturity provisional :for (w1) :hierarchy (contains f-b))'}, [['c-a', 'for', 'w1'], ['c-a', 'contains', 'f-b']])]:
        if args == inp:
            return out
    raise NotImplementedError('f-ref-edges: no fixture matches these arguments')
