# taskdagger stub for f-exec-handlers signature-hash 3b535ee7e30effa0
def handler_names(*, module=None):
    args = {'module': module}
    for inp, out in [({'module': 'exec'}, ['chunk-fail', 'chunk-start', 'chunk-verify', 'complete', 'expose-outputs', 'fail', 'fail-chunk', 'force-retry', 'init', 'note', 'plan', 'record-evidence', 'report-done', 'restart-chunk', 'skip', 'start', 'sync', 'verify-chunk', 'verify-state', 'work-order'])]:
        if args == inp:
            return out
    raise NotImplementedError('f-exec-handlers: no fixture matches these arguments')
