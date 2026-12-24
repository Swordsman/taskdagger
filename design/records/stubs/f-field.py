# taskdagger stub for f-field signature-hash 5da4fffc04c209e9
def field_of(*, text=None, id=None, name=None):
    args = {'text': text, 'id': id, 'name': name}
    for inp, out in [({'text': '(why w1 :term t :text "x")', 'id': 'w1', 'name': 'term'}, 't'), ({'text': '(contract c-m :level module :maturity provisional :hierarchy (contains f-a f-b) :ordering (sequence f-a f-b) :references (refs (bind (from f-a :port x) (to f-b :port y)) (bind (from f-a :port z) (to f-b :port w)))) (contract f-a :level function :maturity provisional) (contract f-b :level function :maturity provisional)', 'id': 'f-a', 'name': 'level'}, 'function'), ({'text': '(why w1 :term t :text "x")', 'id': 'w1', 'name': 'phase'}, None)]:
        if args == inp:
            return out
    raise NotImplementedError('f-field: no fixture matches these arguments')
