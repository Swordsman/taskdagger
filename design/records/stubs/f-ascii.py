# taskdagger stub for f-ascii signature-hash b33ee4f5299a2016
def view_of_text(*, fmt=None, text=None, view=None):
    args = {'fmt': fmt, 'text': text, 'view': view}
    for inp, out in [({'fmt': 'ascii', 'text': '(contract c-a :level module :maturity provisional :hierarchy (contains f-b)) (contract f-b :level function :maturity provisional)', 'view': 'contract-hierarchy'}, 'c-a\n  f-b\n')]:
        if args == inp:
            return out
    raise NotImplementedError('f-ascii: no fixture matches these arguments')
