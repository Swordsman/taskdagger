# taskdagger stub for d-wash signature-hash ea93cb4724402195
def doc_lint(*, path=None, headings=None, budget=None):
    args = {'path': path, 'headings': headings, 'budget': budget}
    for inp, out in [({'path': 'skill/references/wash.md', 'headings': ['The wash slot', 'Slots', 'Where a wash runs', 'Scope', 'Escalating and results'], 'budget': None}, [])]:
        if args == inp:
            return out
    raise NotImplementedError('d-wash: no fixture matches these arguments')
