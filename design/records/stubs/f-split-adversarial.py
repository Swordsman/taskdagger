# taskdagger stub for f-split-adversarial signature-hash 9f30c6f90a368ff9
def split_headings(*, suite=None, task=None):
    args = {'suite': suite, 'task': task}
    for inp, out in [({'suite': 'tests/data/t4/wo-suite', 'task': 'c-leaf'}, [{'implementation': ['Contract Hash', 'Task', 'Acceptance Criteria', 'Mode', 'Contract', 'Dependency Contracts', 'Semantic Conventions', 'How-Nots', 'Composability Requirements', 'Chunk Context', 'Files', 'Spec Citations', 'Completion Protocol']}, {'tests': ['Contract Hash', 'Task', 'Acceptance Criteria', 'Contract', 'Fixtures', 'Semantic Conventions', 'Testing Requirements', 'Spec Citations', 'Completion Protocol']}])]:
        if args == inp:
            return out
    raise NotImplementedError('f-split-adversarial: no fixture matches these arguments')
