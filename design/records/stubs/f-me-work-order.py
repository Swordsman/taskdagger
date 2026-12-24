# taskdagger stub for f-me-work-order signature-hash e915d072d66aef69
def me_work_order(*, hash=None, file=None, no_order=None):
    args = {'hash': hash, 'file': file, 'no_order': no_order}
    for inp, out in [({'hash': 'actual', 'file': 'a.txt', 'no_order': None}, {'exit': 0, 'code': None}), ({'hash': 'other', 'file': 'a.txt', 'no_order': None}, {'exit': 1, 'code': 'ME004'}), ({'hash': 'actual', 'file': 'b.txt', 'no_order': None}, {'exit': 1, 'code': 'ME005'}), ({'hash': 'actual', 'file': 'a.txt', 'no_order': None}, {'exit': 1, 'code': 'ME009'})]:
        if args == inp:
            return out
    raise NotImplementedError('f-me-work-order: no fixture matches these arguments')
