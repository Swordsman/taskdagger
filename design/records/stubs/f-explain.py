# taskdagger stub for f-explain signature-hash e04f3d4a1a963521
def explain_triples(*, diags=None):
    args = {'diags': diags}
    for inp, out in [({'diags': [['C230', 'error', 'c-note :raw-frontmatter']]}, "c-note :raw-frontmatter: C230 required field not in field set. Fix: add raw-frontmatter to the signature's output bundle or drop the invariant."), ({'diags': [['C271', 'info', 'c-a']]}, '')]:
        if args == inp:
            return out
    raise NotImplementedError('f-explain: no fixture matches these arguments')
