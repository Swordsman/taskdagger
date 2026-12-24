# taskdagger stub for f-wash-allowed signature-hash 019e6033a65a274c
def allowed_with_slot(*, phase=None, boundary=None, task_override=None, slot=None):
    args = {'phase': phase, 'boundary': boundary, 'task_override': task_override, 'slot': slot}
    for inp, out in [({'phase': 'design', 'boundary': 'phase-end', 'task_override': None, 'slot': None}, True), ({'phase': 'worker', 'boundary': 'phase-end', 'task_override': None, 'slot': None}, False), ({'phase': 'worker', 'boundary': 'stuck-report', 'task_override': None, 'slot': None}, True), ({'phase': 'design', 'boundary': 'phase-end', 'task_override': None, 'slot': 'none'}, False)]:
        if args == inp:
            return out
    raise NotImplementedError('f-wash-allowed: no fixture matches these arguments')
