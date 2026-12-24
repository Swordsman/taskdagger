# taskdagger stub for f-work-orders signature-hash 79b65122cc8997f0
def work_order_paths(*, suite=None, task=None, section=None):
    args = {'suite': suite, 'task': task, 'section': section}
    for inp, out in [({'suite': 'tests/data/t1/macro-contracts', 'task': None, 'section': None}, {'index-rows': 2, 'paths': ['c-m/f-a.md', 'c-m/f-b.md', 'index.md'], 'stamped': True}), ({'suite': 'tests/data/t4/wo-suite', 'task': 'c-leaf', 'section': 'Files'}, ['This order is generated from the tree alone, so it lists no file: read each artifact before you change it.'])]:
        if args == inp:
            return out
    raise NotImplementedError('f-work-orders: no fixture matches these arguments')
