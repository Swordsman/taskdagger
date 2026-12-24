# taskdagger stub for f-signature-hash signature-hash 79b789435a3b708e
def signature_hash_json(*, case=None, recipe=None):
    args = {'case': case, 'recipe': recipe}
    for inp, out in [({'case': 'v2-invariants-only', 'recipe': 2}, {'equal': True})]:
        if args == inp:
            return out
    raise NotImplementedError('f-signature-hash: no fixture matches these arguments')
