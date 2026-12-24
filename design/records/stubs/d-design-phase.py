# taskdagger stub for d-design-phase signature-hash ea93cb4724402195
def doc_lint(*, path=None, headings=None, budget=None):
    args = {'path': path, 'headings': headings, 'budget': budget}
    for inp, out in [({'path': 'skill/references/design-phase.md', 'headings': ['Suite contents', 'Elicitation', 'Mission', 'Decisions', 'Exit gate', 'Validating a suite'], 'budget': None}, [])]:
        if args == inp:
            return out
    raise NotImplementedError('d-design-phase: no fixture matches these arguments')
