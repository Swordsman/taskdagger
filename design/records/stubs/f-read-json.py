# taskdagger stub for f-read-json signature-hash 2bdb601360613d5b
def read_json_summary(*, path=None):
    args = {'path': path}
    for inp, out in [({'path': 'tests/data/t4/sift-dag.json'}, {'keys': ['chunks', 'contracts', 'edges', 'epic', 'metadata', 'queues', 'tasks'], 'tasks': 41})]:
        if args == inp:
            return out
    raise NotImplementedError('f-read-json: no fixture matches these arguments')
