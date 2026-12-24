# taskdagger stub for d-aar signature-hash ea93cb4724402195
def doc_lint(*, path=None, headings=None, budget=None):
    args = {'path': path, 'headings': headings, 'budget': budget}
    for inp, out in [({'path': 'skill/references/aar.md', 'headings': ['When', 'Format', 'Worked example'], 'budget': None}, [])]:
        if args == inp:
            return out
    raise NotImplementedError('d-aar: no fixture matches these arguments')
