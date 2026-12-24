# taskdagger stub for d-handoff signature-hash ea93cb4724402195
def doc_lint(*, path=None, headings=None, budget=None):
    args = {'path': path, 'headings': headings, 'budget': budget}
    for inp, out in [({'path': 'skill/references/handoff.md', 'headings': ['Session handoff', 'Distributed execution'], 'budget': None}, [])]:
        if args == inp:
            return out
    raise NotImplementedError('d-handoff: no fixture matches these arguments')
