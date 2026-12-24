# taskdagger stub for f-reserved-hits signature-hash 4d9bcb5b1120398f
def reserved_hits(*, text=None, reserved=None):
    args = {'text': text, 'reserved': reserved}
    for inp, out in [({'text': 'Uses CHL here', 'reserved': ['chl']}, ['chl']), ({'text': 'chlorine', 'reserved': ['chl']}, [])]:
        if args == inp:
            return out
    raise NotImplementedError('f-reserved-hits: no fixture matches these arguments')
