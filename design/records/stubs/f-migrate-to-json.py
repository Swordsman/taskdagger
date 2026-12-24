# taskdagger stub for f-migrate-to-json signature-hash 813463f314c5069a
def migrate_report(*, path=None, json=None):
    args = {'path': path, 'json': json}
    for inp, out in [({'path': 'tests/data/t4/tdag-sample.json', 'json': None}, {'chunks': [{'boundary': 1, 'id': 'chunk-q', 'internal': 1, 'warn': False}, {'boundary': 1, 'id': 'chunk-r', 'internal': 0, 'warn': True}], 'contracts': 2, 'fixtures': 4, 'frozen': 1, 'provisional': 1, 'tasks': 3}), ({'path': None, 'json': '{"epic":{"id":"s","title":"S"},"queues":[{"id":"q"}],"tasks":[{"dependencies":["b"],"id":"a","queue_id":"q"},{"dependencies":["a"],"id":"b","queue_id":"q"}]}'}, [['Diagnostic', 'code', 'MG001', 'severity', 'error', 'subject', 'a']]), ({'path': None, 'json': '{"epic":{"id":"s","title":"S"},"queues":[{"id":"q"}],"tasks":[{"dependencies":["z"],"id":"a","queue_id":"q"}]}'}, [['Diagnostic', 'code', 'MG002', 'severity', 'error', 'subject', 'a']])]:
        if args == inp:
            return out
    raise NotImplementedError('f-migrate-to-json: no fixture matches these arguments')
