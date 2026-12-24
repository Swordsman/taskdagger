# taskdagger stub for f-bundle-fields signature-hash a75c1f6e462814fc
def bundle_fields_text(*, text=None, side=None):
    args = {'text': text, 'side': side}
    for inp, out in [({'text': '(-> (bundle :a Int :b Str | r) (bundle :c Int))', 'side': 'in'}, ['a', 'b']), ({'text': '"f(x) -> y"', 'side': 'out'}, None)]:
        if args == inp:
            return out
    raise NotImplementedError('f-bundle-fields: no fixture matches these arguments')
