# taskdagger stub for f-mermaid signature-hash d4d62836ce1074f0
def view_of_text(*, text=None, view=None):
    args = {'text': text, 'view': view}
    for inp, out in [({'text': '(contract c-a :level module :maturity provisional :hierarchy (contains f-b)) (contract f-b :level function :maturity provisional)', 'view': 'contract-hierarchy'}, 'graph TD\n  c_a["c-a"]\n  f_b["f-b"]\n  c_a --> f_b\n')]:
        if args == inp:
            return out
    raise NotImplementedError('f-mermaid: no fixture matches these arguments')
