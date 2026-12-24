# taskdagger stub for d-skill signature-hash ea93cb4724402195
def doc_lint(*, path=None, headings=None, budget=None):
    args = {'path': path, 'headings': headings, 'budget': budget}
    for inp, out in [({'path': 'skill/SKILL.md', 'headings': ['Pipeline', 'Phase router', 'Core rules', 'For users', 'References'], 'budget': None}, [])]:
        if args == inp:
            return out
    raise NotImplementedError('d-skill: no fixture matches these arguments')
