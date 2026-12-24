# taskdagger stub for v-t5-docs-design signature-hash ea93cb4724402195
def verify(*, root=None):
    args = {'root': root}
    for inp, out in [({'root': 'skill'}, []), ({'root': 'tests/data/t5/docs-design-broken'}, [['d-skill', 'DL006', 'tests/data/t5/docs-design-broken/SKILL.md']])]:
        if args == inp:
            return out
    raise NotImplementedError('v-t5-docs-design: no fixture matches these arguments')
