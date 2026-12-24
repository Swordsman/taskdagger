# taskdagger stub for f-save-record signature-hash 80e3b61921bed3dd
def wash_save(*, env=None, setting=None, root=None):
    args = {'env': env, 'setting': setting, 'root': root}
    for inp, out in [({'env': [], 'setting': None, 'root': None}, {'path': '.taskdagger/wash/w1-design-1.tdg', 'exists': True}), ({'env': [], 'setting': 'notes/wash', 'root': None}, {'path': 'notes/wash/w1-design-1.tdg', 'exists': True}), ({'env': [], 'setting': None, 'root': 'tests/data/t5/mini-built'}, {'path': 'records/wash/w1-design-1.tdg', 'exists': True}), ({'env': ['TASKDAGGER_WASH_DIR', 'alt'], 'setting': 'notes/wash', 'root': None}, {'path': 'alt/w1-design-1.tdg', 'exists': True})]:
        if args == inp:
            return out
    raise NotImplementedError('f-save-record: no fixture matches these arguments')
