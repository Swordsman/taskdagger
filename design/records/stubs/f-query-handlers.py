# taskdagger stub for f-query-handlers signature-hash 442bafb8ae74a2e1
def handler_names(*, module=None):
    args = {'module': module}
    for inp, out in [({'module': 'query'}, ['artifacts', 'blocked', 'broken', 'chunk', 'chunk-ready', 'chunks', 'completion-report', 'contract', 'contract-libs', 'contract-status', 'contracts', 'crit-path', 'critical-path', 'critpath', 'dependents', 'deps', 'dry-run', 'frozen-boundary', 'hints', 'index', 'libs', 'parallel-ready', 'queues', 'ready', 'stalled', 'status', 'structure', 'task', 'task-contracts', 'task-stubs', 'tasks', 'view'])]:
        if args == inp:
            return out
    raise NotImplementedError('f-query-handlers: no fixture matches these arguments')
