# taskdagger stub for f-task-settings signature-hash 4c6ab75b352910a8
def manifest_task_settings(*, overrides=None, task=None):
    args = {'overrides': overrides, 'task': task}
    for inp, out in [({'overrides': [{'pattern': 't-ui-*', 'settings': {'drone': True, 'retry-max': 1}}], 'task': 't-ui-login'}, {'drone': True, 'retry-max': 1, 'wash': False}), ({'overrides': [{'pattern': 't-ui-*', 'settings': {'drone': True}}], 'task': 't-core'}, {'drone': False, 'retry-max': 3, 'wash': False})]:
        if args == inp:
            return out
    raise NotImplementedError('f-task-settings: no fixture matches these arguments')
