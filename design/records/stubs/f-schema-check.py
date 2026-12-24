# taskdagger stub for f-schema-check signature-hash c31352b6ac231885
def schema_check_summary(*, path=None, json=None):
    args = {'path': path, 'json': json}
    for inp, out in [({'path': 'tests/data/t4/sift-dag.json', 'json': None}, {'conflicts': 0, 'contract-ready': [0, 32], 'tasks': 41, 'with-contract-ids': [0, 41]}), ({'path': None, 'json': '{"tasks":[{"id":"t","metadata":{"chunk_id":"k"}}]}'}, {'conflicts': 0, 'contract-ready': [0, 0], 'mapped': ['task/chunk_id', 1], 'tasks': 1, 'with-contract-ids': [0, 0]})]:
        if args == inp:
            return out
    raise NotImplementedError('f-schema-check: no fixture matches these arguments')
