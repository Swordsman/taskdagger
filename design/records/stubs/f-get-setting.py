# taskdagger stub for f-get-setting signature-hash 789583d5f12cdd91
def manifest_get_setting(*, keys=None):
    args = {'keys': keys}
    for inp, out in [({'keys': ['readiness', 'enforcement.mode', 'enforcement.start-on-observed', 'quality.threshold']}, ['parallel', 'validated', False, 50])]:
        if args == inp:
            return out
    raise NotImplementedError('f-get-setting: no fixture matches these arguments')
