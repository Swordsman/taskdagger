# taskdagger stub for f-load-preset signature-hash c68ca41aa881d172
def preset_summary(*, name=None):
    args = {'name': name}
    for inp, out in [({'name': 'v2-wash'}, {'name': 'v2-wash', 'has-prompt': True}), ({'name': 'none'}, {'name': 'none', 'has-prompt': False})]:
        if args == inp:
            return out
    raise NotImplementedError('f-load-preset: no fixture matches these arguments')
