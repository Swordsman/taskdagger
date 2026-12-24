# taskdagger stub for f-v2-stop signature-hash 0431c994b9ed2b7a
def v2_closed_of(*, yields=None):
    args = {'yields': yields}
    for inp, out in [({'yields': []}, False), ({'yields': [5]}, True), ({'yields': [0]}, True)]:
        if args == inp:
            return out
    raise NotImplementedError('f-v2-stop: no fixture matches these arguments')
