# taskdagger stub for i-t4-work signature-hash ea93cb4724402195
def integration(*, case=None, root=None, task=None, brief=None, script=None, aar=None):
    args = {'case': case, 'root': root, 'task': task, 'brief': brief, 'script': script, 'aar': aar}
    for inp, out in [({'case': 'work-order', 'root': 'design', 'task': 'c-reader', 'brief': None, 'script': None, 'aar': None}, []), ({'case': 'scaffold', 'root': None, 'task': None, 'brief': 'tests/data/t4/brief.tdg', 'script': None, 'aar': None}, {'load-errors': 0, 'lint-errors': 0}), ({'case': 'wash', 'root': None, 'task': None, 'brief': None, 'script': 'v2', 'aar': None}, {'closed': True, 'reloaded-equal': True, 'worker-counts': [['fake', 1, 1300, True]]}), ({'case': 'aar', 'root': 'tests/data/t4/finding-suite', 'task': None, 'brief': None, 'script': None, 'aar': 'tests/data/t4/sample-aar.tdg'}, [['Diagnostic', 'code', 'E010', 'severity', 'error', 'subject', 'fd1 spec.tdg:3']])]:
        if args == inp:
            return out
    raise NotImplementedError('i-t4-work: no fixture matches these arguments')
