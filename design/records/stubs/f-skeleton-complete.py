# taskdagger stub for f-skeleton-complete signature-hash c887cc5d87bfd1db
def skeleton_complete(*, signature=None, subject=None, touched=None):
    args = {'signature': signature, 'subject': subject, 'touched': touched}
    for inp, out in [({'signature': 'add(a: int, b) -> int', 'subject': 'f-add', 'touched': ['a', 'return']}, []), ({'signature': 'add(a: int, b) -> int', 'subject': 'f-add', 'touched': ['b']}, [['Diagnostic', 'code', 'C120', 'severity', 'error', 'subject', 'f-add b']])]:
        if args == inp:
            return out
    raise NotImplementedError('f-skeleton-complete: no fixture matches these arguments')
