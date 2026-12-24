# taskdagger stub for f-write-work-order signature-hash cf6bd5c57d3daca7
def write_work_order_tmp(*, task=None, text=None, root=None):
    args = {'task': task, 'text': text, 'root': root}
    for inp, out in [({'task': 'c-leaf', 'text': '# Work Order: c-leaf\n', 'root': None}, {'path': '.taskdagger/work-orders/c-leaf.md', 'same-text': True}), ({'task': 'c-a', 'text': '# Work Order: c-a\n', 'root': 'tests/data/t5/mini-built'}, {'path': 'records/work-orders/c-a.md', 'same-text': True})]:
        if args == inp:
            return out
    raise NotImplementedError('f-write-work-order: no fixture matches these arguments')
