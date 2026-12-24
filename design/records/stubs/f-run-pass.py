# taskdagger stub for f-run-pass signature-hash e995a7c7b88bfe74
def run_fake(*, slot=None, script=None, passes=None):
    args = {'slot': slot, 'script': script, 'passes': passes}
    for inp, out in [({'slot': ['prompt', 'tests/data/t4/wash/user-prompt.md'], 'script': 'empty', 'passes': 5}, {'closed': True, 'passes': 1, 'items': 0, 'prompt-facts': {'scope-first': True, 'names-stop': False}}), ({'slot': ['prompt', 'tests/data/t4/wash/user-prompt.md', 'stop', 'tests.adapters.wash:never-stop'], 'script': 'empty', 'passes': 5}, {'closed': False, 'passes': 5, 'items': 0, 'prompt-facts': {'scope-first': True, 'names-stop': False}}), ({'slot': ['program', 'tests.adapters.wash:close-after-two'], 'script': 'three-items', 'passes': 9}, {'closed': True, 'passes': 2, 'items': 6, 'prompt-facts': {'scope-first': True, 'names-stop': False}}), ({'slot': ['prompt', 'tests/data/t4/wash/user-prompt.md', 'stop', 'tests.adapters.wash:never-stop'], 'script': 'monotone', 'passes': 4}, {'closed': False, 'passes': 4, 'items': 8, 'prompt-facts': {'scope-first': True, 'names-stop': False}})]:
        if args == inp:
            return out
    raise NotImplementedError('f-run-pass: no fixture matches these arguments')
