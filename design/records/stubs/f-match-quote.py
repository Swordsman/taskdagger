# taskdagger stub for f-match-quote signature-hash 566688671df8376d
def match_quote(*, quote=None, text=None):
    args = {'quote': quote, 'text': text}
    for inp, out in [({'quote': 'one tree,  many', 'text': 'x one tree,\n many y'}, True), ({'quote': 'One', 'text': 'one'}, False)]:
        if args == inp:
            return out
    raise NotImplementedError('f-match-quote: no fixture matches these arguments')
