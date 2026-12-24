# taskdagger stub for f-reflect-plugin signature-hash 2eeccce69dce04cd
def reflect_of(*, skill_dir=None, plugin_dir=None, check=None):
    args = {'skill_dir': skill_dir, 'plugin_dir': plugin_dir, 'check': check}
    for inp, out in [({'skill_dir': None, 'plugin_dir': None, 'check': True}, {'codes': [], 'subjects': []}), ({'skill_dir': None, 'plugin_dir': None, 'check': True}, {'codes': ['PK010'], 'subjects': ['references/a.md']}), ({'skill_dir': None, 'plugin_dir': None, 'check': False}, {'codes': [], 'subjects': []})]:
        if args == inp:
            return out
    raise NotImplementedError('f-reflect-plugin: no fixture matches these arguments')
