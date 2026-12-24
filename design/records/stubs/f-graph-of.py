# taskdagger stub for f-graph-of signature-hash f84db0e0c7d5712e
def graph_of_text(*, text=None, view=None):
    args = {'text': text, 'view': view}
    for inp, out in [({'text': '(why w :term a :text "x") (what t :term b :for (w) :text "y")', 'view': 'why-chain'}, ['Graph', 'nodes', ['t', 'w'], 'edges', [['t', 'w']], 'groups', []])]:
        if args == inp:
            return out
    raise NotImplementedError('f-graph-of: no fixture matches these arguments')
