# taskdagger stub for d-readme signature-hash ea93cb4724402195
def doc_lint(*, path=None, headings=None, budget=None):
    args = {'path': path, 'headings': headings, 'budget': budget}
    for inp, out in [({'path': 'README.md', 'headings': ['Layout', 'Run the checker', 'Regenerate the aimpack', 'Decisions'], 'budget': None}, [])]:
        if args == inp:
            return out
    raise NotImplementedError('d-readme: no fixture matches these arguments')
