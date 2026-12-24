# taskdagger stub for f-me-session signature-hash 98d52e2a224e8a2b
def me_session(*, touch=None, cmd=None):
    args = {'touch': touch, 'cmd': cmd}
    for inp, out in [({'touch': False, 'cmd': 'stale'}, []), ({'touch': True, 'cmd': 'stale'}, ['a.txt'])]:
        if args == inp:
            return out
    raise NotImplementedError('f-me-session: no fixture matches these arguments')
