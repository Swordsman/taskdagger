# taskdagger stub for d-workers signature-hash ea93cb4724402195
def doc_lint(*, path=None, headings=None, budget=None):
    args = {'path': path, 'headings': headings, 'budget': budget}
    for inp, out in [({'path': 'skill/references/workers.md', 'headings': ['Roles', 'Dispatch rules', 'Autonomy ladder', 'Build briefing'], 'budget': None}, [])]:
        if args == inp:
            return out
    raise NotImplementedError('d-workers: no fixture matches these arguments')
