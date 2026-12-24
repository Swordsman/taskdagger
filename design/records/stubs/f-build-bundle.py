# taskdagger stub for f-build-bundle signature-hash 1261a516e3dbe546
def bundle_of(*, skill_dir=None, manifest=None, check=None):
    args = {'skill_dir': skill_dir, 'manifest': manifest, 'check': check}
    for inp, out in [({'skill_dir': None, 'manifest': None, 'check': None}, {'codes': [], 'written': True}), ({'skill_dir': None, 'manifest': True, 'check': None}, '(skill-manifest :name "mini" :description "A minimal skill used by the package tests." :files ("SKILL.md" "logo.png" "references/a.md" "references/tool.py") :tools ("references/tool.py"))'), ({'skill_dir': None, 'manifest': None, 'check': True}, {'codes': [], 'written': False}), ({'skill_dir': None, 'manifest': None, 'check': None}, {'codes': ['PK001'], 'written': False}), ({'skill_dir': None, 'manifest': None, 'check': None}, {'codes': ['PK006'], 'written': False})]:
        if args == inp:
            return out
    raise NotImplementedError('f-build-bundle: no fixture matches these arguments')
