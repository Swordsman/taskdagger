# taskdagger stub for f-dot signature-hash 3ba897e925e6fa9f
def view_of_text(*, fmt=None, text=None, view=None):
    args = {'fmt': fmt, 'text': text, 'view': view}
    for inp, out in [({'fmt': 'dot', 'text': '(contract c-a :level module :maturity provisional :hierarchy (contains f-b)) (contract f-b :level function :maturity provisional)', 'view': 'contract-hierarchy'}, 'digraph contract_hierarchy {\n  c_a [label="c-a"];\n  f_b [label="f-b"];\n  c_a -> f_b;\n}\n')]:
        if args == inp:
            return out
    raise NotImplementedError('f-dot: no fixture matches these arguments')
